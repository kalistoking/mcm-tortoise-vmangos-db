# SPDX-License-Identifier: GPL-2.0-or-later
# mcm-tortoise-vmangos-db: create the databases, load sql/base (complete world, other databases: vmangos base), then apply missing
# database_updates/{world,character,auth,logs} migrations in order.
# Databases: <prefix> (world), <prefix>_characters, <prefix>_logon, <prefix>_logs.
# Re-run skips base load when <prefix>.migrations is non-empty and applies only
# migrations whose timestamp is not yet in the target DB's migrations table.
# Updates follow the rules of mangosd's own updater: lock "mcm_update:<database>"
# on each target, record in mcm_update_log, stop on an unfinished record.
$DbHost = ''
$Port = 0
$User = ''
$Password = ''
$Prefix = 'vmangos'
$MySQL = ''
$Help = $false
for ($i = 0; $i -lt $args.Count; $i++) {
    $a = [string]$args[$i]
    if ($a -in @('--host', '-DbHost', '-Host')) { $i++; $DbHost = [string]$args[$i] }
    elseif ($a -in @('--port', '-Port')) { $i++; $Port = [int]$args[$i] }
    elseif ($a -in @('--user', '-User')) { $i++; $User = [string]$args[$i] }
    elseif ($a -in @('--password', '-Password')) { $i++; $Password = [string]$args[$i] }
    elseif ($a -in @('--prefix', '-Prefix')) { $i++; $Prefix = [string]$args[$i] }
    elseif ($a -in @('--mysql', '-MySQL')) { $i++; $MySQL = [string]$args[$i] }
    elseif ($a -in @('--help', '-Help')) { $Help = $true }
    else { Write-Error "Error: unknown argument: $a"; exit 2 }
}
$ErrorActionPreference = 'Stop'
if ($Help) {
    Write-Host 'Usage: setup_databases.ps1 --host H --port P --user U --password PW --prefix PREFIX --mysql PATH'
    exit 0
}
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$createSql = Join-Path $scriptDir 'create_databases.sql'
$baseDir = Join-Path $scriptDir 'base'
$updatesDir = Join-Path $scriptDir 'database_updates'
$lockTimeout = 600

if (-not $DbHost) { $DbHost = [Environment]::GetEnvironmentVariable('MYSQL_HOST') }
if ($Port -eq 0 -and [Environment]::GetEnvironmentVariable('MYSQL_PORT')) { $Port = [int][Environment]::GetEnvironmentVariable('MYSQL_PORT') }
if (-not $User) { $User = [Environment]::GetEnvironmentVariable('MYSQL_USER') }
if (-not $Password) { $Password = [Environment]::GetEnvironmentVariable('MYSQL_PASSWORD') }
if ($Prefix -eq 'vmangos' -and [Environment]::GetEnvironmentVariable('DB_PREFIX')) { $Prefix = [Environment]::GetEnvironmentVariable('DB_PREFIX') }
if (-not $MySQL) { $MySQL = [Environment]::GetEnvironmentVariable('MYSQL_BIN') }

if ($Prefix -notmatch '^[A-Za-z0-9_]+$') {
    Write-Error "Error: -Prefix must match [A-Za-z0-9_]+ (got '$Prefix')"
    exit 2
}
if (-not $MySQL) {
    $cmd = Get-Command mariadb -ErrorAction SilentlyContinue
    if (-not $cmd) { $cmd = Get-Command mysql -ErrorAction SilentlyContinue }
    if (-not $cmd) { Write-Error 'Error: neither mariadb nor mysql client was found in PATH (set -MySQL or MYSQL_BIN).'; exit 1 }
    $MySQL = $cmd.Source
}
if (-not (Test-Path -LiteralPath $createSql)) { Write-Error "Error: missing $createSql"; exit 1 }
$worldDb = $Prefix
$charDb = "${Prefix}_characters"
$logonDb = "${Prefix}_logon"
$logsDb = "${Prefix}_logs"

$mysqlArgs = @()
if ($DbHost) { $mysqlArgs += @('-h', $DbHost) }
if ($Port -gt 0) { $mysqlArgs += @('-P', [string]$Port) }
if ($User) { $mysqlArgs += @('-u', $User) }
if ($Password) { $env:MYSQL_PWD = $Password }
else { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }

function Invoke-SqlFile([string]$db, [string]$file, [string]$label) {
    if (-not (Test-Path -LiteralPath $file)) { throw "Error: missing file $file" }
    if ($db) { Write-Host "Importing ${label} into ${db}..." } else { Write-Host "Importing ${label}..." }
    $argList = @($mysqlArgs)
    if ($db) { $argList += $db }
    $pArgs = @{
        FilePath = $MySQL
        ArgumentList = $argList
        RedirectStandardInput = $file
        NoNewWindow = $true
        PassThru = $true
        Wait = $true
    }
    $p = Start-Process @pArgs
    if ($p.ExitCode -ne 0) { throw "Error: failed to apply $label ($file) to database $(if ($db) { $db } else { 'server' }) (exit $($p.ExitCode))." }
}

function Invoke-Scalar([string]$sql) {
    $out = & $MySQL @mysqlArgs -N -B -e $sql 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    return ([string]$out).Trim()
}

function Test-BaseLoaded {
    $n = Invoke-Scalar "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${worldDb}' AND table_name='migrations'"
    if ($n -ne '1') { return $false }
    $n = Invoke-Scalar "SELECT COUNT(*) FROM ``${worldDb}``.migrations"
    return ($n -match '^[0-9]+$' -and [int]$n -gt 0)
}

# Like Invoke-Scalar, but a failing statement stops the script. The SQL must not contain double quotes.
function Invoke-Sql([string]$sql) {
    $out = & $MySQL @mysqlArgs -N -B -e $sql
    if ($LASTEXITCODE -ne 0) { throw "Error: database statement failed (exit $LASTEXITCODE): $sql" }
    return $out
}

# A string as a hexadecimal SQL literal: no quoting problems, whatever it contains.
function ConvertTo-SqlText([string]$text) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
    return "_utf8mb4 X'" + [System.BitConverter]::ToString($bytes).Replace('-', '') + "'"
}

# Text of an update file. Another run over the same checkout may be feeding the file to its client, whose redirected input
# holds it open for writing too: a reader that does not share that (ReadAllText, Get-FileHash) is refused.
function Read-SharedText([string]$path) {
    $stream = New-Object System.IO.FileStream($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try { return (New-Object System.IO.StreamReader($stream)).ReadToEnd() } finally { $stream.Dispose() }
}

# The hashes a record of an update file may hold, so that a checkout with CRLF and one with LF line endings agree. The first
# one is recorded: the file with CRLF read as LF. The others are only accepted: the file with CRLF throughout and the file
# as it is on disk, which earlier versions recorded.
function Get-UpdateHashes([string]$path) {
    $stream = New-Object System.IO.FileStream($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $memory = New-Object System.IO.MemoryStream
        $stream.CopyTo($memory)
    } finally { $stream.Dispose() }
    # ISO 8859-1 maps every byte to one character and back.
    $latin = [System.Text.Encoding]::GetEncoding(28591)
    $raw = $memory.ToArray()
    $lf = $latin.GetString($raw).Replace("`r`n", "`n")
    $sha = [System.Security.Cryptography.SHA256]::Create()
    foreach ($bytes in @($latin.GetBytes($lf), $latin.GetBytes($lf.Replace("`n", "`r`n")), $raw)) {
        [System.BitConverter]::ToString($sha.ComputeHash([byte[]]$bytes)).Replace('-', '').ToLowerInvariant()
    }
}

# Lists and reads every update file of one folder; nothing is applied yet.
function Get-UpdateFiles([string]$sub) {
    $dir = Join-Path $updatesDir $sub
    if (-not (Test-Path -LiteralPath $dir)) { return }
    $seen = @{}
    Get-ChildItem -LiteralPath $dir -File -Force | Where-Object { $_.Extension -eq '.sql' } | Sort-Object Name | ForEach-Object {
        if ($_.Name -notmatch '^[0-9]{14}_') { throw "Error: update $($_.FullName): the name must be YYYYMMDDHHMMSS_<anything>.sql. Nothing was applied." }
        $id = $_.Name.Substring(0, 14)
        if ($seen.ContainsKey($id)) { throw "Error: two files in $dir have the id ${id}: $($seen[$id]) and $($_.Name). Nothing was applied." }
        $seen[$id] = $_.Name
        $hashes = @(Get-UpdateHashes $_.FullName)
        New-Object PSObject -Property @{ Id = $id; Name = $_.Name; Path = $_.FullName; Sub = $sub; Hash = $hashes[0]; Hashes = $hashes }
    }
}

# The named locks belong to a session, so one client stays connected for as long as they are needed.
function Start-LockSession {
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = $MySQL
    $info.Arguments = (@($mysqlArgs + @('-N', '-B', '-n', '--force')) | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $info.UseShellExecute = $false
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    # Keeps a byte order mark out of the client's input.
    try { [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false) } catch {}
    $process = [System.Diagnostics.Process]::Start($info)
    $process.StandardInput.WriteLine('SET SESSION wait_timeout = 86400;')
    return $process
}

function Request-UpdateLock($session, [string]$db) {
    Write-Host "Taking the update lock of database $db (waits up to $lockTimeout seconds)..."
    $session.StandardInput.WriteLine("SELECT CONCAT('lock=', IFNULL(GET_LOCK(LEFT('mcm_update:$db', 64), $lockTimeout), 'null'));")
    $session.StandardInput.WriteLine("SELECT 'lock=done';")
    $got = $false
    while ($true) {
        $line = $session.StandardOutput.ReadLine()
        if ($null -eq $line) { throw "Error: the database client ended while taking the update lock of $db." }
        if ($line.Trim() -eq 'lock=1') { $got = $true }
        if ($line.Trim() -eq 'lock=done') { break }
    }
    if (-not $got) { throw "Error: cannot take the update lock `"mcm_update:$db`": a server or another setup_databases holds it. Run again when it has finished." }
}

function Get-ClearingText([string]$db, [string]$id) {
    return "The database may be PARTLY UPDATED and nothing is retried. Restore the backup or undo what did run, then clear it with: " +
        "DELETE FROM ``$db``.``mcm_update_log`` WHERE ``id`` = '$id'; DELETE FROM ``$db``.``migrations`` WHERE ``id`` = '$id'; (the file is then applied again from its start). " +
        "If you completed the file by hand instead: UPDATE ``$db``.``mcm_update_log`` SET ``finished_at`` = NOW() WHERE ``id`` = '$id'; INSERT IGNORE INTO ``$db``.``migrations`` (``id``) VALUES ('$id');"
}

# Creates the log table, stops on an unfinished record and returns the files still to apply.
function Get-PendingUpdates([string]$db, $files) {
    Invoke-Sql "CREATE TABLE IF NOT EXISTS ``$db``.``mcm_update_log`` (``id`` varchar(14) NOT NULL, ``file_name`` varchar(255) NOT NULL, ``sha256`` char(64) NOT NULL, ``started_at`` datetime NOT NULL, ``finished_at`` datetime DEFAULT NULL, ``error`` text, PRIMARY KEY (``id``)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4" | Out-Null
    $hashes = @{}
    foreach ($line in @(Invoke-Sql "SELECT ``id``, ``file_name``, ``sha256``, IF(``finished_at`` IS NULL, 0, 1), IFNULL(``error``, '') FROM ``$db``.``mcm_update_log`` ORDER BY ``id``")) {
        if (-not $line) { continue }
        $row = ([string]$line).Split("`t")
        if ($row[3] -ne '1') {
            $why = 'No error was recorded (the process was stopped while it ran).'
            if ($row[4]) { $why = "Error: $($row[4])" }
            throw "Error: database ${db}: update file $($row[1]) was started and not finished. $why $(Get-ClearingText $db $row[0])"
        }
        $hashes[$row[0]] = $row[2]
    }
    $applied = @{}
    foreach ($line in @(Invoke-Sql "SELECT ``id`` FROM ``$db``.``migrations``")) {
        if ($line) { $applied[([string]$line).Trim()] = $true }
    }
    foreach ($file in $files) {
        if (-not $applied.ContainsKey($file.Id)) {
            # A check by line, not a parser: statements which would leave the target database.
            if ((Read-SharedText $file.Path) -match '(?im)^\s*(/\*M?!\d*\s*)?(use\s+`?\w+`?\s*(;|\*/|$)|create\s+(or\s+replace\s+)?(database|schema)\b)') {
                throw "Error: $($file.Path): USE and CREATE DATABASE are not allowed in an update file."
            }
            $file
        } else {
            if ($hashes.ContainsKey($file.Id) -and $file.Hashes -notcontains $hashes[$file.Id]) {
                Write-Warning "$($file.Path) has changed since it was applied to $db; it is not applied again."
            }
        }
    }
}

function Invoke-Update([string]$db, $file) {
    $label = "database_updates/$($file.Sub)/$($file.Name)"
    Write-Host "Applying $label to $db..."
    $log = "``$db``.``mcm_update_log``"
    Invoke-Sql "REPLACE INTO $log (``id``, ``file_name``, ``sha256``, ``started_at``) VALUES ('$($file.Id)', $(ConvertTo-SqlText $file.Name), '$($file.Hash)', NOW())" | Out-Null
    $errorFile = [System.IO.Path]::GetTempFileName()
    try {
        $p = Start-Process -FilePath $MySQL -ArgumentList (@($mysqlArgs) + @('--default-character-set=utf8mb4', $db)) -RedirectStandardInput $file.Path -RedirectStandardError $errorFile -NoNewWindow -PassThru -Wait
        $message = "$(Get-Content -LiteralPath $errorFile -Raw)".Trim()
    } finally {
        Remove-Item -LiteralPath $errorFile -Force -ErrorAction SilentlyContinue
    }
    if ($p.ExitCode -ne 0) {
        if (-not $message) { $message = "the database client exited with $($p.ExitCode)" }
        if ($message.Length -gt 2000) { $message = $message.Substring(0, 2000) }
        Invoke-Sql "UPDATE $log SET ``error`` = $(ConvertTo-SqlText $message) WHERE ``id`` = '$($file.Id)'" | Out-Null
        throw "Error: failed to apply $label ($($file.Path)) to database ${db}: $message $(Get-ClearingText $db $file.Id)"
    }
    Invoke-Sql "INSERT IGNORE INTO ``$db``.``migrations`` (``id``) VALUES ('$($file.Id)'); UPDATE $log SET ``finished_at`` = NOW() WHERE ``id`` = '$($file.Id)'" | Out-Null
}

Write-Host "Using database client: $MySQL"
if (-not (Test-Path -LiteralPath $updatesDir)) { throw "Error: missing database_updates directory $updatesDir" }
$targets = @(
    @{ Db = $worldDb; Files = @(Get-UpdateFiles 'world') },
    @{ Db = $charDb; Files = @(Get-UpdateFiles 'character') },
    @{ Db = $logonDb; Files = @(Get-UpdateFiles 'auth') },
    @{ Db = $logsDb; Files = @(Get-UpdateFiles 'logs') }
)

$lockSession = Start-LockSession
try {
    foreach ($target in $targets) { Request-UpdateLock $lockSession $target.Db }

    if (Test-BaseLoaded) {
        Write-Host "Base already present in ${worldDb} (migrations table non-empty); skipping create/base load."
    } else {
        $temp = [System.IO.Path]::GetTempFileName() + '.sql'
        try {
            $sql = [System.IO.File]::ReadAllText($createSql)
            $sql = $sql.Replace('`vmangos_characters`', "``${charDb}``")
            $sql = $sql.Replace('`vmangos_logon`', "``${logonDb}``")
            $sql = $sql.Replace('`vmangos_logs`', "``${logsDb}``")
            $sql = $sql.Replace('`vmangos`', "``${worldDb}``")
            [System.IO.File]::WriteAllText($temp, $sql, (New-Object System.Text.UTF8Encoding($false)))
            Invoke-SqlFile '' $temp "create_databases.sql (prefix ${Prefix})"
        } finally {
            Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue
        }
        # The complete world, one file per table. The migrations table goes last: a run that stops before it is repeated.
        $worldDir = Join-Path $baseDir 'world'
        $lastFile = Join-Path $worldDir 'migrations.sql'
        if (-not (Test-Path -LiteralPath $lastFile)) { throw "Error: no world base files in $worldDir" }
        $worldFiles = Get-ChildItem -Path $worldDir -Filter '*.sql' -File | Where-Object { $_.Name -ne 'migrations.sql' } | Sort-Object Name
        foreach ($f in $worldFiles) { Invoke-SqlFile $worldDb $f.FullName "base/world/$($f.Name)" }
        Invoke-SqlFile $worldDb $lastFile "base/world/migrations.sql"
        foreach ($pair in @(@($charDb, 'vmangos_characters.sql'), @($logonDb, 'vmangos_logon.sql'), @($logsDb, 'vmangos_logs.sql'))) {
            Invoke-SqlFile $pair[0] (Join-Path $baseDir $pair[1]) "base/$($pair[1])"
        }
    }

    foreach ($target in $targets) { $target.Pending = @(Get-PendingUpdates $target.Db $target.Files) }
    foreach ($target in $targets) {
        foreach ($file in $target.Pending) { Invoke-Update $target.Db $file }
        Write-Host "Updates of $($target.Db): $($target.Pending.Count) applied, $($target.Files.Count - $target.Pending.Count) already applied."
    }
} finally {
    $lockSession.StandardInput.Close()
    $lockSession.WaitForExit()
}

Write-Host "All databases ready (${worldDb}, ${charDb}, ${logonDb}, ${logsDb})."
exit 0
