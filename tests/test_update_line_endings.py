# SPDX-License-Identifier: GPL-2.0-or-later
"""setup_databases.ps1 and .sh: a checkout with CRLF and one with LF line endings are the same update file, whichever
of the two was recorded; an edited file is still reported. The scripts' own functions run against a stubbed database."""
import hashlib
import os
import re
import shutil
import subprocess
import sys

import pytest

SQL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sql")
NAME = "20260101000000_world.sql"
LF = b"-- update\nSELECT 'a\xc3\xa9\xff';\n\nSELECT 2;"      # no newline at the end, bytes which are not UTF-8
CRLF = LF.replace(b"\n", b"\r\n")
MIXED = b"-- update\r\nSELECT 'a\xc3\xa9\xff';\n\r\nSELECT 2;"
EDITED = LF.replace(b"SELECT 2", b"SELECT 3")


def sha(data):
    return hashlib.sha256(data).hexdigest()


# (content of the checkout, recorded hash, is it a change)
CASES = [(text, sha(recorded), False) for text in (LF, CRLF, MIXED) for recorded in (LF, CRLF)]
CASES += [(MIXED, sha(MIXED), False)]                           # recorded by an earlier version, checkout unchanged
CASES += [(text, sha(recorded), True) for text in (EDITED, EDITED.replace(b"\n", b"\r\n")) for recorded in (LF, CRLF)]
CASES += [(LF.replace(b"SELECT 2", b"SELECT\r2"), sha(LF), True)]   # a CR which does not end a line counts


def script(name):
    with open(os.path.join(SQL, name), encoding="utf-8-sig") as handle:
        return handle.read()


def write_cases(tmp_path):
    for number, (content, _, _) in enumerate(CASES):
        folder = tmp_path / str(number) / "world"
        folder.mkdir(parents=True)
        (folder / NAME).write_bytes(content)


def check(output):
    reported = {int(n) for n in re.findall(r"case (\d+) changed", output)}
    assert reported == {n for n, case in enumerate(CASES) if case[2]}, output
    assert re.findall(r"first (\w+)", output) == [sha(c.replace(b"\r\n", b"\n")) for c, _, _ in CASES], output


def find_bash():
    git = shutil.which("git")
    if os.name == "nt":                                         # Git's bash, not the WSL one of System32
        folder = os.path.dirname(git or "")
        for _ in range(3):
            path = os.path.join(folder, "usr", "bin", "bash.exe")
            if os.path.isfile(path):
                return path
            folder = os.path.dirname(folder)
        return None
    return shutil.which("bash")


BASH = find_bash()


@pytest.mark.skipif(not BASH, reason="needs bash")
def test_shell_script(tmp_path):
    text = script("setup_databases.sh")
    body = "".join(re.search(r"^%s\(\) \{.*?^}\n" % name, text, re.S | re.M).group(0)
                   for name in ("update_hashes", "list_updates", "find_pending"))
    body += "".join(line + "\n" for line in text.splitlines() if line.startswith("declare -A "))
    body += """sql() {
  case "$1" in
    'SELECT `id`, `file_name`'*) printf '%%s\\t%%s\\t%%s\\t1\\t\\n' 20260101000000 %s "$RECORDED" ;;
    'SELECT `id` FROM'*) echo 20260101000000 ;;
  esac
}
""" % NAME
    for number, (_, recorded, _) in enumerate(CASES):
        body += ("UPDATES_DIR=%d; RECORDED=%s; list_updates world; find_pending world db 2>warnings\n"
                 "if grep -q 'has changed since' warnings; then echo 'case %d changed'; fi\n"
                 "file=\"${FILES[world]%%$'\\n'}\"; echo \"first ${HASHES[$file]}\"\n") % (number, recorded, number)
    write_cases(tmp_path)
    (tmp_path / "t.sh").write_bytes(("set -euo pipefail\n" + body).encode("utf-8"))
    env = dict(os.environ, PATH=os.path.dirname(BASH) + os.pathsep + os.environ.get("PATH", ""))
    done = subprocess.run([BASH, "t.sh"], cwd=str(tmp_path), env=env, capture_output=True, text=True, timeout=300)
    assert done.returncode == 0, done.stdout + done.stderr
    check(done.stdout)


@pytest.mark.skipif(os.name != "nt" or not shutil.which("powershell"), reason="needs Windows PowerShell")
def test_powershell_script(tmp_path):
    text = script("setup_databases.ps1")
    body = "$ErrorActionPreference = 'Stop'\n"
    body += "".join(re.search(r"^function %s\b.*?^}\n" % name, text, re.S | re.M).group(0)
                    for name in ("Read-SharedText", "Get-UpdateHashes", "Get-UpdateFiles", "Get-PendingUpdates"))
    body += """function Invoke-Sql([string]$sql) {
    if ($sql.StartsWith('SELECT `id`, `file_name`')) { "20260101000000`t%s`t$recorded`t1`t" }
    elseif ($sql.StartsWith('SELECT `id` FROM')) { '20260101000000' }
}
""" % NAME
    for number, (_, recorded, _) in enumerate(CASES):
        body += ("$updatesDir = Join-Path $PSScriptRoot '%d'; $recorded = '%s'\n"
                 "$files = @(Get-UpdateFiles 'world')\n"
                 "$pending = Get-PendingUpdates 'db' $files 3>&1\n"
                 "if ([string]$pending -like '*has changed since*') { Write-Output 'case %d changed' }\n"
                 "Write-Output ('first ' + $files[0].Hash)\n") % (number, recorded, number)
    write_cases(tmp_path)
    (tmp_path / "t.ps1").write_text(body, encoding="utf-8-sig")
    done = subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(tmp_path / "t.ps1")],
                          capture_output=True, text=True, timeout=300)
    assert done.returncode == 0, done.stdout + done.stderr
    check(done.stdout)


if __name__ == "__main__":
    sys.exit(pytest.main([__file__, "-v"]))
