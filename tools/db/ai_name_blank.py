#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""creature_template.ai_name: entries that run EventAI here but have an empty ai_name in the reference world.

The reference gives these creatures no AI name and no script, so the events written for them never run there. Here the
entries listed in NO_EVENTS may carry ai_name 'EventAI' with no events at all. This blanks them.

  ai_name_blank.py check   --db WORLD [--src SRC]   exit 1 while a listed entry still has ai_name 'EventAI' (with --src: only where SRC has it empty)
  ai_name_blank.py apply   --db WORLD               runs the SQL that `generic` prints; reruns change nothing
  ai_name_blank.py undo    --db WORLD               restores the saved values (table creature_template_ai_name_ref) on rows still blank
  ai_name_blank.py generic                          prints the migration SQL
  ai_name_blank.py undo-sql                         prints the undo SQL

Entries are blanked only while the world has no creature_ai_events row for them (a world that gave them events keeps the name).
The old values stay in creature_template_ai_name_ref (entry, patch, ai_name), first run only.
"""
import argparse
import subprocess
import sys

BACKUP = "creature_template_ai_name_ref"
# Entries the reference runs without an AI name while the converted world has no events for them: blanked only while
# that stays true. A creature the reference runs with EventAI keeps it.
NO_EVENTS = (17055, 14599)
ALL = NO_EVENTS


def _in(entries):
    return ", ".join(str(e) for e in entries)


def where_alias(alias):
    a = alias + "." if alias else ""
    return ("%(a)s`ai_name` = 'EventAI' AND %(a)s`entry` IN (%(n)s) AND NOT EXISTS "
            "(SELECT 1 FROM `creature_ai_events` e WHERE e.`creature_id` = %(a)s`entry`)") % {"a": a, "n": _in(NO_EVENTS)}


def generic_sql():
    return (
        "-- creature_template.ai_name: entries that have no AI name and no script in the reference world run no EventAI there (ai_name_blank.py).\n"
        "-- Their ai_name goes back to ''. Old values stay in %(b)s (first run only); reruns change nothing.\n"
        "CREATE TABLE IF NOT EXISTS `%(b)s` (`entry` int(10) unsigned NOT NULL, `patch` tinyint(3) unsigned NOT NULL DEFAULT 0, `ai_name` char(64) NOT NULL,\n"
        "  PRIMARY KEY (`entry`, `patch`));\n"
        "INSERT IGNORE INTO `%(b)s` (`entry`, `patch`, `ai_name`)\n"
        " SELECT `entry`, `patch`, `ai_name` FROM `creature_template` WHERE %(w)s;\n"
        "UPDATE `creature_template` SET `ai_name` = '' WHERE %(w)s;\n"
    ) % {"b": BACKUP, "w": where_alias("")}


def undo_sql():
    return ("-- undo of the ai_name blanking: restores the saved ai_name of every listed row that is still blank.\n"
            "UPDATE `creature_template` ct JOIN `%s` b ON b.`entry` = ct.`entry` AND b.`patch` = ct.`patch`\n"
            " SET ct.`ai_name` = b.`ai_name` WHERE ct.`ai_name` = '';\n") % BACKUP


def run_sql(a, sql):
    r = subprocess.run([a.mysql, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, a.db], input=sql,
                       capture_output=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise SystemExit("sql failed: " + (r.stderr.strip().splitlines() or ["?"])[-1])


def query(a, db, sql):
    r = subprocess.run([a.mysql, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, "-N", "-B", db, "-e", sql],
                       capture_output=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise SystemExit("query failed: " + (r.stderr.strip().splitlines() or ["?"])[-1])
    return [line.split("\t") for line in r.stdout.splitlines() if line.strip()]


def failing(a):
    sql = "SELECT ct.entry, ct.patch FROM creature_template ct WHERE " + where_alias("ct") + " ORDER BY 1, 2"
    rows = [(int(e), int(p)) for e, p in query(a, a.db, sql)]
    if a.src:
        keep = {int(e) for (e,) in query(a, a.src, "SELECT entry FROM creature_template WHERE ai_name = '' AND entry IN (%s)" % _in(ALL))}
        rows = [r for r in rows if r[0] in keep]
    return rows


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mode", choices=("check", "apply", "undo", "generic", "undo-sql"))
    ap.add_argument("--db")
    ap.add_argument("--src")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3317)
    ap.add_argument("--user", default="mangos")
    ap.add_argument("--password", default="mangos")
    ap.add_argument("--mysql", default="mysql")
    a = ap.parse_args(argv)
    if a.mode == "generic":
        sys.stdout.buffer.write(generic_sql().encode("utf-8"))
        return 0
    if a.mode == "undo-sql":
        sys.stdout.buffer.write(undo_sql().encode("utf-8"))
        return 0
    if not a.db:
        raise SystemExit("--db is required")
    if a.mode == "check":
        bad = failing(a)
        print("listed entries still running EventAI against an empty reference ai_name: %d" % len(bad))
        for e, p in bad:
            print("  entry %d patch %d" % (e, p))
        return 1 if bad else 0
    if a.mode == "apply":
        run_sql(a, generic_sql())
        print("ai_name blanking applied to %s" % a.db)
        return 0
    run_sql(a, undo_sql())
    print("ai_name blanking undone in %s" % a.db)
    return 0


if __name__ == "__main__":
    sys.exit(main())
