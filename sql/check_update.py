#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""check_update.py - validate mcm-tortoise-vmangos-db migration files.

Checks a database_updates/{world,character,auth,logs} SQL file:
  - filename is YYYYMMDDHHMMSS_<suffix>.sql with the suffix for its directory
    (world -> _world, character -> _characters, auth -> _logon,
    logs -> _logs);
  - required header lines are present and match: -- target:, -- migration:,
    -- generated:, -- files:;
  - statements are idempotent: no bare INSERT INTO (use INSERT IGNORE / REPLACE
    or ON DUPLICATE KEY UPDATE), no DROP/CREATE TABLE or CREATE INDEX without
    IF [NOT] EXISTS, no ALTER TABLE ADD/DROP COLUMN without IF [NOT] EXISTS,
    no DROP/CREATE DATABASE without IF [NOT] EXISTS, no RENAME TABLE;
  - no row of a test world's overlay is written (see lab_rows.py).

Exit 0 if every file passes; 1 with one line per finding otherwise.
Usage: python check_update.py FILE_OR_DIR [...]
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lab_rows  # noqa: E402

TARGET_SUFFIX = {"world": "world", "character": "characters", "auth": "logon", "logs": "logs"}
SUFFIX_TARGET = {v: k for k, v in TARGET_SUFFIX.items()}
NAME_RE = re.compile(r"^(\d{14})_(world|characters|logon|logs)\.sql$")


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    lines = []
    for line in text.splitlines():
        # remove -- comments outside quotes (rough but sufficient for migrations)
        out = []
        quote = None
        i = 0
        while i < len(line):
            c = line[i]
            if quote:
                out.append(c)
                if c == quote and (i == 0 or line[i - 1] != "\\"):
                    quote = None
                i += 1
                continue
            if c in ("'", '"'):
                quote = c
                out.append(c)
                i += 1
                continue
            if c == "-" and i + 1 < len(line) and line[i + 1] == "-":
                break
            out.append(c)
            i += 1
        lines.append("".join(out))
    return "\n".join(lines)


def check_file(path):
    problems = []
    p = os.path.abspath(path)
    name = os.path.basename(p)
    parent = os.path.basename(os.path.dirname(p))
    m = NAME_RE.match(name)
    if not m:
        return [f"{p}: filename must be YYYYMMDDHHMMSS_<world|characters|logon|logs>.sql"]
    suffix = m.group(2)
    target = SUFFIX_TARGET[suffix]
    if parent not in TARGET_SUFFIX:
        problems.append(f"{p}: parent directory must be database_updates/world|character|auth|logs (got {parent!r})")
    elif TARGET_SUFFIX[parent] != suffix:
        problems.append(f"{p}: filename suffix _{suffix} does not match directory {parent} (expected _{TARGET_SUFFIX[parent]})")
    text = open(p, "r", encoding="utf-8", errors="replace").read()
    head = {k: v.strip() for k, v in re.findall(r"^--\s*(target|migration|generated|files):\s*(.*?)\s*$", text, flags=re.M)[:4]}
    for key in ("target", "migration", "generated", "files"):
        if not head.get(key):
            problems.append(f"{p}: missing required header line '-- {key}: ...'")
    if head.get("target") and head["target"] != target:
        problems.append(f"{p}: header target {head['target']!r} does not match directory {parent} ({target!r})")
    if head.get("migration") and head["migration"] != os.path.splitext(name)[0]:
        problems.append(f"{p}: header migration {head['migration']!r} does not match filename stem {os.path.splitext(name)[0]!r}")
    if head.get("generated") and not re.match(r"^\d{4}-\d{2}-\d{2}T", head["generated"]):
        problems.append(f"{p}: header generated is not an ISO timestamp: {head['generated']!r}")
    body = strip_comments(text)
    statements = [s.strip() for s in body.split(";") if s.strip()]
    if not statements:
        problems.append(f"{p}: no SQL statements")
    for stmt in statements:
        flat = re.sub(r"\s+", " ", stmt).strip()
        up = flat.upper()
        if up.startswith(("SET ", "USE ")):
            continue
        if re.search(r"\bINSERT\s+INTO\b", up) and not re.search(r"\bINSERT\s+IGNORE\s+INTO\b", up):
            if "ON DUPLICATE KEY UPDATE" not in up:
                problems.append(f"{p}: non-idempotent INSERT INTO (use INSERT IGNORE / REPLACE / ON DUPLICATE KEY UPDATE)")
        if re.search(r"\bDROP\s+TABLE\b", up) and not re.search(r"\bDROP\s+TABLE\s+IF\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent DROP TABLE without IF EXISTS")
        if re.search(r"\bCREATE\s+TABLE\b", up) and not re.search(r"\bCREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent CREATE TABLE without IF NOT EXISTS")
        if re.search(r"\bCREATE\s+(?:UNIQUE\s+)?INDEX\b", up) and not re.search(r"\bIF\s+NOT\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent CREATE INDEX without IF NOT EXISTS")
        if re.search(r"\bCREATE\s+DATABASE\b", up) and not re.search(r"\bIF\s+NOT\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent CREATE DATABASE without IF NOT EXISTS")
        if re.search(r"\bDROP\s+DATABASE\b", up) and not re.search(r"\bIF\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent DROP DATABASE without IF EXISTS")
        if re.search(r"\bALTER\s+TABLE\b", up) and re.search(r"\bADD\s+COLUMN\b", up) and not re.search(r"\bIF\s+NOT\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent ALTER TABLE ADD COLUMN without IF NOT EXISTS")
        if re.search(r"\bALTER\s+TABLE\b", up) and re.search(r"\bDROP\s+COLUMN\b", up) and not re.search(r"\bIF\s+EXISTS\b", up):
            problems.append(f"{p}: non-idempotent ALTER TABLE DROP COLUMN without IF EXISTS")
        if re.search(r"\bRENAME\s+TABLE\b", up):
            problems.append(f"{p}: non-idempotent RENAME TABLE")
    problems.extend(lab_rows.check_file(p))
    return problems


def collect(paths):
    out = []
    for p in paths:
        if os.path.isdir(p):
            for dp, _, fns in os.walk(p):
                for fn in sorted(fns):
                    if fn.endswith(".sql"):
                        out.append(os.path.join(dp, fn))
        else:
            out.append(p)
    return out


def main(argv):
    if not argv:
        print("usage: check_update.py FILE_OR_DIR [...]", file=sys.stderr)
        return 2
    bad = 0
    checked = 0
    for p in collect(argv):
        checked += 1
        for msg in check_file(p):
            print(msg)
            bad += 1
    if bad:
        print(f"FAIL: {checked} file(s) checked, {bad} finding(s)")
        return 1
    print(f"PASS: {checked} file(s) checked")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
