#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Writes the update that carries Tortoise's absolute creature statistics into `creature_template_stats`.

The converted `creature_template` keeps statistics as multipliers of `creature_classlevelstats`, which cannot express
Tortoise's health over a level range, attack power, ranged attack power or a ranged damage of its own. The core reads
this table and uses the row's values for that creature; the multipliers stay in `creature_template`.

Usage: creature_template_stats.py SOURCE_DB OUTPUT.sql   (MYSQL_PWD holds the password; mcm_env finds the client)
"""
import datetime
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mcm_env  # noqa: E402

COLUMNS = ["entry", "level_min", "level_max", "health_min", "health_max", "mana_min", "mana_max", "armor",
           "dmg_min", "dmg_max", "dmg_multiplier", "attack_power", "ranged_dmg_min", "ranged_dmg_max",
           "ranged_attack_power"]
FLOATS = {"dmg_min", "dmg_max", "dmg_multiplier", "ranged_dmg_min", "ranged_dmg_max"}
BATCH = 500


def main():
    source, output = sys.argv[1], sys.argv[2]
    query = "SELECT %s FROM `%s`.`creature_template` ORDER BY `entry`" % (", ".join("`%s`" % c for c in COLUMNS), source)
    out = subprocess.run([mcm_env.mysql(), "-h127.0.0.1", "-P" + os.environ.get("MCM_DB_PORT", "3317"),
                          "-u" + os.environ.get("MCM_DB_USER", "mangos"), "--default-character-set=utf8mb4", "-N", "-B", "-e", query],
                         capture_output=True, text=True, check=True).stdout
    rows = ["(%s)" % ",".join(line.split("\t")) for line in out.splitlines()]
    name = os.path.basename(output)[:-len(".sql")]
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    definition = ",\n".join("  `%s` %s NOT NULL DEFAULT 0" % (c, "float" if c in FLOATS else "int unsigned") for c in COLUMNS[1:])
    with open(output, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- target: world\n-- migration: %s\n-- generated: %s\n-- files: tortoise_creature_stats.sql\n" % (name, now))
        f.write("-- ==============================================\n-- FILE: tortoise_creature_stats.sql\n-- ==============================================\n")
        f.write("-- Tortoise's creature statistics as absolute values. A core that reads this table uses them instead of\n")
        f.write("-- class statistics times the template multipliers. Idempotent; restart the world server after it.\n")
        f.write("CREATE TABLE IF NOT EXISTS `creature_template_stats` (\n  `entry` mediumint unsigned NOT NULL,\n%s,\n"
                "  PRIMARY KEY (`entry`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8;\n" % definition)
        head = "REPLACE INTO `creature_template_stats` (%s) VALUES\n" % ", ".join("`%s`" % c for c in COLUMNS)
        for i in range(0, len(rows), BATCH):
            f.write(head + ",\n".join(rows[i:i + BATCH]) + ";\n")
    print("%d rows -> %s" % (len(rows), output))


if __name__ == "__main__":
    main()
