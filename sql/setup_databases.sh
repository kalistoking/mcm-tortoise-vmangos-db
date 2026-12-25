#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail

# mcm-tortoise-vmangos-db: create the databases, load sql/base (complete world, other databases: vmangos base), then apply missing
# database_updates/{world,character,auth,logs} migrations in order.
#
# Usage:
#   setup_databases.sh [--host H] [--port P] [--user U] [--password PW]
#                      [--prefix PREFIX] [--mysql PATH]
# Defaults: prefix=vmangos; connection defaults come from the mysql client
# (or MYSQL_HOST/MYSQL_PORT/MYSQL_USER/MYSQL_PASSWORD env). Password is passed
# only through MYSQL_PWD, never argv.
#
# Databases: <prefix> (world), <prefix>_characters, <prefix>_logon, <prefix>_logs.
# Re-run: if <prefix>.migrations already has rows, the base is not reloaded;
# only migrations whose timestamp is not in the target DB's migrations table
# are applied and then recorded.
# Updates follow the rules of mangosd's own updater: lock "mcm_update:<database>"
# on each target, record in mcm_update_log, stop on an unfinished record.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREATE_SQL="$SCRIPT_DIR/create_databases.sql"
BASE_DIR="$SCRIPT_DIR/base"
UPDATES_DIR="$SCRIPT_DIR/database_updates"
LOCK_TIMEOUT=600

HOST="${MYSQL_HOST:-}"
PORT="${MYSQL_PORT:-}"
USER="${MYSQL_USER:-}"
PASSWORD="${MYSQL_PASSWORD:-}"
PREFIX="${DB_PREFIX:-vmangos}"
MYSQL_BIN="${MYSQL_BIN:-}"

usage() {
  sed -n '4,15p' "$0" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) HOST="${2:-}"; shift 2 ;;
    --port) PORT="${2:-}"; shift 2 ;;
    --user) USER="${2:-}"; shift 2 ;;
    --password) PASSWORD="${2:-}"; shift 2 ;;
    --prefix) PREFIX="${2:-}"; shift 2 ;;
    --mysql) MYSQL_BIN="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Error: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ ! "$PREFIX" =~ ^[A-Za-z0-9_]+$ ]]; then
  echo "Error: --prefix must match [A-Za-z0-9_]+ (got '$PREFIX')" >&2
  exit 2
fi
WORLD_DB="$PREFIX"
CHAR_DB="${PREFIX}_characters"
LOGON_DB="${PREFIX}_logon"
LOGS_DB="${PREFIX}_logs"

if [[ -z "$MYSQL_BIN" ]]; then
  if command -v mariadb >/dev/null 2>&1; then
    MYSQL_BIN="mariadb"
  elif command -v mysql >/dev/null 2>&1; then
    MYSQL_BIN="mysql"
  else
    echo "Error: neither mariadb nor mysql client was found in PATH (set --mysql or MYSQL_BIN)." >&2
    exit 1
  fi
fi

MYSQL_ARGS=()
[[ -n "$HOST" ]] && MYSQL_ARGS+=("-h$HOST")
[[ -n "$PORT" ]] && MYSQL_ARGS+=("-P$PORT")
[[ -n "$USER" ]] && MYSQL_ARGS+=("-u$USER")
if [[ -n "$PASSWORD" ]]; then
  export MYSQL_PWD="$PASSWORD"
fi

run_mysql_file() {
  local db="$1" file="$2" label="$3"
  echo "Importing ${label:-$(basename "$file")}${db:+ into $db}..."
  local err rc=0
  if [[ -n "$db" ]]; then
    err=$("$MYSQL_BIN" "${MYSQL_ARGS[@]}" "$db" < "$file" 2>&1) || rc=$?
  else
    err=$("$MYSQL_BIN" "${MYSQL_ARGS[@]}" < "$file" 2>&1) || rc=$?
  fi
  if [[ $rc -ne 0 ]]; then
    echo "Error: failed to apply $label (${file}) to database ${db:-$WORLD_DB} (exit $rc)." >&2
    [[ -n "$err" ]] && printf '%s\n' "$err" >&2
    exit 1
  fi
}

mysql_scalar() {
  "$MYSQL_BIN" "${MYSQL_ARGS[@]}" -N -B -e "$1" 2>/dev/null | tr -d '\r\n' || true
}

base_loaded() {
  local n
  n=$(mysql_scalar "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${WORLD_DB}' AND table_name='migrations'")
  [[ "$n" == "1" ]] || return 1
  n=$(mysql_scalar "SELECT COUNT(*) FROM \`${WORLD_DB}\`.migrations")
  [[ "$n" =~ ^[0-9]+$ && "$n" -gt 0 ]]
}

# Like mysql_scalar, but a failing statement stops the script.
sql() {
  "$MYSQL_BIN" "${MYSQL_ARGS[@]}" -N -B -e "$1" | tr -d '\r'
}

# A string as a hexadecimal SQL literal: no quoting problems, whatever it contains.
sql_text() {
  printf "_utf8mb4 X'%s'" "$(printf '%s' "$1" | od -An -v -tx1 | tr -d ' \r\n')"
}

# The hashes a record of an update file may hold, so that a checkout with CRLF and one with LF line endings agree. The first
# one is recorded: the file with CRLF read as LF. The others are only accepted: the file with CRLF throughout and the file
# as it is on disk, which earlier versions recorded. "sed -z" takes the whole file as one record, "-b" keeps the CRs.
update_hashes() {
  local lf crlf raw
  lf=$(LC_ALL=C sed -b -z 's/\r\n/\n/g' < "$1" | sha256sum | cut -d' ' -f1)
  crlf=$(LC_ALL=C sed -b -z 's/\r\n/\n/g; s/\n/\r\n/g' < "$1" | sha256sum | cut -d' ' -f1)
  raw=$(sha256sum < "$1" | cut -d' ' -f1)
  printf '%s %s %s' "$lf" "$crlf" "$raw"
}

# Lists and reads every update file of one folder into FILES[sub] (one path per line); nothing is applied yet.
# HASHES[file] is the hash to record, ACCEPTED[file] every hash an earlier record may hold.
declare -A FILES HASHES ACCEPTED
list_updates() {
  local sub="$1" dir="$UPDATES_DIR/$1" file base id
  local -A seen=()
  FILES[$sub]=""
  [[ -d "$dir" ]] || return 0
  local found
  shopt -s nullglob dotglob nocaseglob
  found=("$dir"/*.sql)
  shopt -u dotglob nocaseglob
  for file in "${found[@]}"; do
    [[ -f "$file" ]] || continue
    base="${file##*/}"
    if [[ ! "$base" =~ ^[0-9]{14}_ ]]; then
      echo "Error: update $file: the name must be YYYYMMDDHHMMSS_<anything>.sql. Nothing was applied." >&2
      exit 1
    fi
    id="${base:0:14}"
    if [[ -n "${seen[$id]:-}" ]]; then
      echo "Error: two files in $dir have the id $id: ${seen[$id]} and $base. Nothing was applied." >&2
      exit 1
    fi
    seen[$id]="$base"
    ACCEPTED[$file]=$(update_hashes "$file")
    HASHES[$file]="${ACCEPTED[$file]%% *}"
    FILES[$sub]+="$file"$'\n'
  done
}

# The named locks belong to a session, so one client stays connected for as long as they are needed.
start_lock_session() {
  coproc LOCKER { "$MYSQL_BIN" "${MYSQL_ARGS[@]}" -N -B -n --force; }
  echo "SET SESSION wait_timeout = 86400;" >&"${LOCKER[1]}"
}

take_lock() {
  local db="$1" line got=""
  echo "Taking the update lock of database $db (waits up to $LOCK_TIMEOUT seconds)..."
  echo "SELECT CONCAT('lock=', IFNULL(GET_LOCK(LEFT('mcm_update:$db', 64), $LOCK_TIMEOUT), 'null'));" >&"${LOCKER[1]}"
  echo "SELECT 'lock=done';" >&"${LOCKER[1]}"
  while true; do
    if ! IFS= read -r line <&"${LOCKER[0]}"; then
      echo "Error: the database client ended while taking the update lock of $db." >&2
      exit 1
    fi
    line="${line%$'\r'}"
    [[ "$line" == "lock=1" ]] && got=1
    [[ "$line" == "lock=done" ]] && break
  done
  if [[ -z "$got" ]]; then
    echo "Error: cannot take the update lock \"mcm_update:$db\": a server or another setup_databases holds it. Run again when it has finished." >&2
    exit 1
  fi
}

clearing_text() {
  local db="$1" id="$2"
  printf '%s' "The database may be PARTLY UPDATED and nothing is retried. Restore the backup or undo what did run, then clear it with: " \
    "DELETE FROM \`$db\`.\`mcm_update_log\` WHERE \`id\` = '$id'; DELETE FROM \`$db\`.\`migrations\` WHERE \`id\` = '$id'; (the file is then applied again from its start). " \
    "If you completed the file by hand instead: UPDATE \`$db\`.\`mcm_update_log\` SET \`finished_at\` = NOW() WHERE \`id\` = '$id'; INSERT IGNORE INTO \`$db\`.\`migrations\` (\`id\`) VALUES ('$id');"
}

# Creates the log table, stops on an unfinished record and sets PENDING[sub].
declare -A PENDING TOTAL
find_pending() {
  local sub="$1" db="$2" rows applied file base id name hash finished error
  local -A logged=() done_ids=()
  sql "CREATE TABLE IF NOT EXISTS \`$db\`.\`mcm_update_log\` (\`id\` varchar(14) NOT NULL, \`file_name\` varchar(255) NOT NULL, \`sha256\` char(64) NOT NULL, \`started_at\` datetime NOT NULL, \`finished_at\` datetime DEFAULT NULL, \`error\` text, PRIMARY KEY (\`id\`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
  rows=$(sql "SELECT \`id\`, \`file_name\`, \`sha256\`, IF(\`finished_at\` IS NULL, 0, 1), IFNULL(\`error\`, '') FROM \`$db\`.\`mcm_update_log\` ORDER BY \`id\`")
  while IFS=$'\t' read -r id name hash finished error; do
    [[ -n "$id" ]] || continue
    if [[ "$finished" != "1" ]]; then
      if [[ -n "$error" ]]; then error="Error: $error"; else error="No error was recorded (the process was stopped while it ran)."; fi
      echo "Error: database $db: update file $name was started and not finished. $error $(clearing_text "$db" "$id")" >&2
      exit 1
    fi
    logged[$id]="$hash"
  done <<< "$rows"
  applied=$(sql "SELECT \`id\` FROM \`$db\`.\`migrations\`")
  while IFS= read -r id; do
    [[ -n "$id" ]] && done_ids[$id]=1
  done <<< "$applied"

  PENDING[$sub]=""
  TOTAL[$sub]=0
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    TOTAL[$sub]=$((TOTAL[$sub] + 1))
    base="${file##*/}"
    id="${base:0:14}"
    if [[ -z "${done_ids[$id]:-}" ]]; then
      # A check by line, not a parser: statements which would leave the target database.
      if grep -qiE '^[[:space:]]*(/\*M?![0-9]*[[:space:]]*)?(use[[:space:]]+`?[A-Za-z0-9_]+`?[[:space:]]*(;|\*/|\r?$)|create[[:space:]]+(or[[:space:]]+replace[[:space:]]+)?(database|schema)([^A-Za-z0-9_]|$))' "$file"; then
        echo "Error: $file: USE and CREATE DATABASE are not allowed in an update file." >&2
        exit 1
      fi
      PENDING[$sub]+="$file"$'\n'
    elif [[ -n "${logged[$id]:-}" && " ${ACCEPTED[$file]} " != *" ${logged[$id]} "* ]]; then
      echo "Warning: $file has changed since it was applied to $db; it is not applied again." >&2
    fi
  done <<< "${FILES[$sub]}"
}

apply_updates() {
  local sub="$1" db="$2" file base id err rc count=0
  local log="\`$db\`.\`mcm_update_log\`"
  while IFS= read -r file; do
    [[ -n "$file" ]] || continue
    base="${file##*/}"
    id="${base:0:14}"
    echo "Applying $sub/$base to $db..."
    sql "REPLACE INTO $log (\`id\`, \`file_name\`, \`sha256\`, \`started_at\`) VALUES ('$id', $(sql_text "$base"), '${HASHES[$file]}', NOW())"
    rc=0
    err=$("$MYSQL_BIN" "${MYSQL_ARGS[@]}" --default-character-set=utf8mb4 "$db" < "$file" 2>&1) || rc=$?
    if [[ $rc -ne 0 ]]; then
      [[ -n "$err" ]] || err="the database client exited with $rc"
      sql "UPDATE $log SET \`error\` = $(sql_text "${err:0:2000}") WHERE \`id\` = '$id'"
      echo "Error: failed to apply database_updates/$sub/$base ($file) to database $db: $err $(clearing_text "$db" "$id")" >&2
      exit 1
    fi
    sql "INSERT IGNORE INTO \`$db\`.\`migrations\` (\`id\`) VALUES ('$id'); UPDATE $log SET \`finished_at\` = NOW() WHERE \`id\` = '$id'"
    count=$((count + 1))
  done <<< "${PENDING[$sub]}"
  echo "Updates of $db: $count applied, $((TOTAL[$sub] - count)) already applied."
}

if [[ ! -f "$CREATE_SQL" ]]; then
  echo "Error: missing $CREATE_SQL" >&2
  exit 1
fi
echo "Using database client: $MYSQL_BIN"
shopt -s nullglob

if [[ ! -d "$UPDATES_DIR" ]]; then
  echo "Error: missing database_updates directory $UPDATES_DIR" >&2
  exit 1
fi
list_updates world
list_updates character
list_updates auth
list_updates logs

start_lock_session
take_lock "$WORLD_DB"
take_lock "$CHAR_DB"
take_lock "$LOGON_DB"
take_lock "$LOGS_DB"

shopt -s nullglob
if base_loaded; then
  echo "Base already present in ${WORLD_DB} (migrations table non-empty); skipping create/base load."
else
  tmp_sql="$(mktemp "${TMPDIR:-/tmp}/mcm_create.XXXXXX.sql")"
  trap 'rm -f "$tmp_sql"' EXIT
  sed -e "s/\`vmangos_characters\`/\`${CHAR_DB}\`/g" \
      -e "s/\`vmangos_logon\`/\`${LOGON_DB}\`/g" \
      -e "s/\`vmangos_logs\`/\`${LOGS_DB}\`/g" \
      -e "s/\`vmangos\`/\`${WORLD_DB}\`/g" \
      "$CREATE_SQL" > "$tmp_sql"
  run_mysql_file "" "$tmp_sql" "create_databases.sql (prefix ${PREFIX})"

  # The complete world, one file per table. The migrations table goes last: a run that stops before it is repeated.
  world_files=("$BASE_DIR"/world/*.sql)
  if [[ ${#world_files[@]} -eq 0 || ! -f "$BASE_DIR/world/migrations.sql" ]]; then
    echo "Error: no world base files in $BASE_DIR/world" >&2
    exit 1
  fi
  for sql_file in "${world_files[@]}"; do
    [[ "$sql_file" == "$BASE_DIR/world/migrations.sql" ]] || run_mysql_file "$WORLD_DB" "$sql_file" "base/world/$(basename "$sql_file")"
  done
  run_mysql_file "$WORLD_DB" "$BASE_DIR/world/migrations.sql" "base/world/migrations.sql"
  for pair in "${CHAR_DB}:vmangos_characters.sql" "${LOGON_DB}:vmangos_logon.sql" "${LOGS_DB}:vmangos_logs.sql"; do
    db="${pair%%:*}"
    file="$BASE_DIR/${pair#*:}"
    if [[ ! -f "$file" ]]; then
      echo "Error: missing base file $file" >&2
      exit 1
    fi
    run_mysql_file "$db" "$file" "base/$(basename "$file")"
  done
  rm -f "$tmp_sql"
  trap - EXIT
fi

find_pending world "$WORLD_DB"
find_pending character "$CHAR_DB"
find_pending auth "$LOGON_DB"
find_pending logs "$LOGS_DB"
apply_updates world "$WORLD_DB"
apply_updates character "$CHAR_DB"
apply_updates auth "$LOGON_DB"
apply_updates logs "$LOGS_DB"

# Ending the session releases the locks.
locker_pid=$LOCKER_PID
eval "exec ${LOCKER[1]}>&-"
wait "$locker_pid" 2>/dev/null || true

echo "All databases ready (${WORLD_DB}, ${CHAR_DB}, ${LOGON_DB}, ${LOGS_DB})."
