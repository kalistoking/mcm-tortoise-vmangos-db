#!/usr/bin/env python3
"""Write creature_charm_spells as Tortoise's charm / possess bar: creature_template.spell_id1..4 by slot.

Reads the Tortoise world and a converted world (read only) and writes the update file for every creature whose bar differs.
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys


def query(args: argparse.Namespace, sql: str) -> list[list[str]]:
    result = subprocess.run([args.mysql, f"-h{args.host}", f"-P{args.port}", f"-u{args.user}", "--default-character-set=utf8mb4", "-N", "-B", "-e", sql],
                            capture_output=True, text=True, encoding="utf-8")
    if result.returncode:
        sys.exit(result.stderr)
    return [line.split("\t") for line in result.stdout.splitlines()]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tortoise", required=True)
    parser.add_argument("--converted", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--stamp", default="20261223210800")
    parser.add_argument("--mysql", default=os.environ.get("MYSQL", "mysql"))
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default="3317")
    parser.add_argument("--user", default="mangos")
    args = parser.parse_args()

    spells = {int(r[0]) for r in query(args, f"SELECT DISTINCT entry FROM {args.converted}.spell_template")}
    wanted: dict[int, set[tuple[int, int]]] = {}
    for row in query(args, f"SELECT s.entry, s.spell_id1, s.spell_id2, s.spell_id3, s.spell_id4 FROM {args.tortoise}.creature_template s "
                           f"JOIN {args.converted}.creature_template c ON c.entry = s.entry"):
        entry = int(row[0])
        wanted[entry] = {(slot, int(spell)) for slot, spell in enumerate(row[1:]) if int(spell) in spells and int(spell)}
    have: dict[int, set[tuple[int, int, float]]] = {}
    for row in query(args, f"SELECT entry, slot, spell_id, availability FROM {args.converted}.creature_charm_spells"):
        have.setdefault(int(row[0]), set()).add((int(row[1]), int(row[2]), float(row[3])))

    changed = sorted(e for e, bar in wanted.items() if {(s, i, 100.0) for s, i in bar} != have.get(e, set()))
    rows = [f"({e},{slot},100,{spell},0,0,0,10)" for e in changed for slot, spell in sorted(wanted[e])]

    out = ["-- target: world", f"-- migration: {args.stamp}_world",
           "-- generated: 2026-12-23T21:08:00Z", "-- files: tortoise_charm_spells.sql",
           "-- ==============================================", "-- FILE: tortoise_charm_spells.sql",
           "-- ==============================================",
           "-- The charm and possess bar of creatures as in Tortoise, where it is creature_template.spell_id1..4.",
           f"-- {len(changed)} creatures, {len(rows)} rows. Written by tools/db/creature_charm_spells.py. Idempotent.", ""]
    for start in range(0, len(changed), 400):
        out.append(f"DELETE FROM `creature_charm_spells` WHERE `entry` IN ({', '.join(map(str, changed[start:start + 400]))});")
    columns = "`entry`, `slot`, `availability`, `spell_id`, `cooldown_min`, `cooldown_max`, `patch_min`, `patch_max`"
    for start in range(0, len(rows), 400):
        out.append(f"INSERT IGNORE INTO `creature_charm_spells` ({columns}) VALUES\n" + ",\n".join(rows[start:start + 400]) + ";")
    with open(args.out, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(out) + "\n")
    print("creatures", len(changed), "rows", len(rows))


if __name__ == "__main__":
    main()
