#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""lab_rows.py - refuse rows of a test world's overlay in the SQL this repository ships.

A test world can carry an overlay of probe rows (dummies, scripts and conditions that only a test card uses). A dump or a
generator that reads such a world takes them along. This check finds them by their reserved ids and by their comments
(plain text or X'hex'). Only rows that are written count: a DELETE of these ids is how they are removed.

The rows behind `.lab instance done` (comments 'Lab: ...', instance_hook_script event 5) are not probes: mod-lab documents
that command and nothing else runs them.

Usage: python sql/lab_rows.py [FILE_OR_DIR ...]     default: sql/base/world, sql/rows_package, sql/database_updates
Exit 0 = none found, 1 = one line per finding.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT = [os.path.join(HERE, d) for d in ("base/world", "rows_package", "database_updates")]

# table -> (0-based column that holds the id, reserved ranges)
RESERVED = {
    "creature_template": (0, ((990646, 990646), (9400001, 9400014))),
    "creature_ai_events": (0, ((99064601, 99064607), (9400100, 9401499))),
    "creature_ai_scripts": (0, ((9400100, 9401499),)),
    "generic_scripts": (0, ((4710000, 4710199),)),
    "conditions": (0, ((9400001, 9400001),)),
    "aura_event_script": (3, ((4710000, 4710199),)),
}
COMMENTS = ("L1-", "L1 Dummy ", "(D6 rows)")
COMMENT_RE = re.compile("|".join(
    [r"'%s" % re.escape(c) for c in COMMENTS[:2]] + [re.escape(COMMENTS[2])]
    + [r"X'%s" % c.encode().hex() for c in COMMENTS[:2]] + [COMMENTS[2].encode().hex()]), re.I)
WRITE_RE = re.compile(r"^\s*(?:INSERT|REPLACE)\b[^;`(]*?\bINTO\s+`?(\w+)`?", re.I)
OTHER_RE = re.compile(r"^\s*(?:DELETE|UPDATE|ALTER|CREATE|DROP|LOCK|UNLOCK|SET|SELECT)\b", re.I)
ROW_RE = re.compile(r"(?:^\s*|\bVALUES\s*|\)\s*,\s*)\(((?:'?-?\d+'?\s*,\s*){1,4})", re.I)


def check_lines(lines):
    """[(line number, text)] of every written probe row."""
    out = []
    table = None
    for no, line in enumerate(lines, 1):
        m = WRITE_RE.match(line)
        if m:
            table = m.group(1).lower()
        elif OTHER_RE.match(line):
            table = None
        if table is None:
            continue
        why = None
        if table in RESERVED:
            col, ranges = RESERVED[table]
            for row in ROW_RE.finditer(line):
                ids = [int(v.strip().strip("'")) for v in row.group(1).split(",") if v.strip()]
                if len(ids) > col and any(lo <= ids[col] <= hi for lo, hi in ranges):
                    why = "%s id %d is reserved for test overlays" % (table, ids[col])
                    break
        if why is None and COMMENT_RE.search(line):
            why = "%s: the comment or name of a test overlay row" % table
        if why:
            out.append((no, why))
    return out


def check_file(path):
    with open(path, encoding="utf-8", errors="replace") as fh:
        return ["%s:%d: %s" % (path, no, why) for no, why in check_lines(fh)]


def collect(paths):
    for p in paths:
        if os.path.isdir(p):
            for dp, _, names in os.walk(p):
                for n in sorted(names):
                    if n.endswith(".sql"):
                        yield os.path.join(dp, n)
        else:
            yield p


def main(argv):
    bad = [f for p in collect(argv or DEFAULT) for f in check_file(p)]
    for f in bad:
        print("FAIL " + f)
    if not bad:
        print("PASS no test overlay rows")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
