#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Dead rows: rows (and references) the converted world carries that the core's loaders skip with an ERROR line.

The Tortoise source world holds them too (its own core logs the same lines or skips them quietly, see docs/boot-error-classes.md), so
the conversion copies them. A row whose parent does not exist, or a reference to a menu / trap / condition that does not exist, is
read by nothing: the core skips it, and the boot log counts an ERROR. This stage takes them out of the live tables after the last
writer of those tables and before carry_src. Nothing is lost:

  * undo is by hand from the ledger: INSERT the rows back / copy the saved column back by the table's key;
  * a removed row goes to `mcm_dead_<table>` (first column `mcm_rule`, then the table's own columns, no keys);
  * a zeroed reference keeps the whole old row there too (the row as it was, before the UPDATE);
  * every rule only fires on rows that still offend, so a rerun inserts and changes nothing.

  dead_rows.py check --db WORLD          exit 1 while a rule still finds offending rows (the gate)
  dead_rows.py count --db WORLD          offending rows per rule against the log lines of the 2026-12-20 boot (documentation)
  dead_rows.py apply --db WORLD          ledger + fix, rule by rule in order

Rules are ordered: a rule may leave work for a later one (menu options go before their locale rows, pool members before the empty pools).
"""
import argparse
import subprocess
import sys

LEDGER = "mcm_dead_%s"

# (rule, table, kind, offending-row predicate over alias t, log lines of the 2026-12-20 boot, SET clause for kind 'zero')
# Predicates read parent tables only; none reads the table it fixes except pools and the unused-menu rule (written with a derived table: MariaDB refuses to DELETE from a table it also reads, error 1093).
# upstream (stock vmangos) generic scripts that nothing calls in this world: Tortoise's data replaced their callers and Tortoise itself does not
# have the scripts. The list and the per-id proof are docs/generic-scripts-orphans.tsv (tools/db/generic_orphans.py); a chain moves with its parent.
UPSTREAM_ORPHAN_GENERIC_IDS = (100, 314, 1356, 2521, 2755, 4340, 4341, 5608, 5609, 5610, 5611, 5612, 5613, 5618, 5619, 5620, 5621, 5622, 5623, 6550, 7461, 7462, 7463, 7464, 7465, 7466, 7467, 8446, 9453, 9541, 10581, 10917, 10936, 12120, 12121, 12122, 12123, 12124, 12125, 12126, 12127, 12128, 12129, 12130, 12131, 12132, 12133, 12134, 12135, 12136, 12137, 12138, 12139, 12140, 12141, 12142, 12143, 12144, 12145, 12146, 12147, 12148, 12149, 12150, 12151, 12152, 12153, 12154, 12155, 12156, 12157, 12158, 12159, 12160, 12161, 12162, 12163, 12164, 12165, 12166, 12167, 12168, 12169, 12170, 12171, 12172, 12173, 12174, 12175, 12176, 12177, 12178, 12179, 12180, 12181, 12182, 12183, 12184, 12185, 12186, 12187, 12188, 12189, 12190, 12191, 12192, 12193, 12194, 12195, 12196, 12197, 12198, 12199, 12200, 12201, 12202, 12203, 12204, 12205, 12206, 12207, 12208, 12209, 12210, 12938, 12940, 14435, 14469, 14508, 14509, 15981, 16387, 17950, 17951, 17952, 21901, 21902, 25210, 25211, 25212, 25213, 25214, 25215, 25216, 25217, 25218, 25219, 28870, 28871, 28872, 28873, 42650, 42651, 42652, 42653, 46212, 46213, 46214, 46215, 48841, 48842, 55001, 55002, 57020, 57021, 58301, 58302, 60401, 63101, 63102, 66410, 66411, 66412, 66413, 66414, 70501, 70502, 93801, 93802, 103161, 103162, 103163, 132801, 132802, 132803, 132804, 132805, 132806, 132807, 132808, 136701, 137701, 137702, 137703, 137704, 141301, 141302, 144501, 144502, 147801, 147802, 147803, 147804, 147805, 147806, 147807, 147808, 148201, 149711, 149712, 149721, 149722, 149723, 151910, 151920, 175266, 175267, 175268, 175270, 175705, 180327, 180328, 211201, 211202, 243527, 243528, 292201, 292202, 336700, 336701, 336702, 337900, 337901, 356901, 364011, 364012, 364013, 364014, 367810, 367813, 367814, 367830, 367831, 367832, 367833, 367834, 367835, 367836, 367837, 367871, 367872, 367873, 367874, 367875, 367876, 367878, 367879, 367880, 367881, 367882, 367883, 367884, 367890, 402100, 402101, 402102, 402103, 402104, 402105, 402106, 402107, 402108, 402109, 402110, 407201, 429400, 429401, 429402, 442901, 443001, 482902, 482903, 483202, 504201, 504202, 560801, 561301, 567601, 567602, 567603, 567701, 567702, 567703, 570001, 570002, 570003, 570004, 591701, 591702, 619001, 690902, 716704, 716801, 723301, 723304, 780401, 838301, 838302, 838303, 838304, 838305, 843600, 843601, 843602, 843603, 843604, 843605, 843606, 843607, 843608, 843609, 843610, 843611, 847901, 915701, 968401, 1057802, 1061601, 1127701, 1127702, 1135501, 1135502, 1135503, 1135504, 1135505, 1135506, 1193901, 1193902, 1213801, 1213802, 1248101, 1287601, 1450903, 1451101, 1451102, 1451103, 1451104, 1451105, 1451106, 1451107, 1451108, 1451109, 1451110, 1471502, 1471503, 1471504, 1471803, 1482901, 1482902, 1482903, 1482904, 1486001, 1491001, 1508001, 1508002, 1508003, 1508004, 1569401, 1571901, 1589101, 1589103, 1589201, 1589203, 1590501, 1590601, 1590701, 1590801, 1611501, 1613401, 1763502, 1799502, 2168101, 4429601, 4547701, 4552101, 4552102, 4552103, 4552104, 4552401, 4937601, 4937602, 8124901, 8125001, 8134801, 8134901)

RULES = [
    ("generic_scripts_upstream_orphan", "generic_scripts", "delete",
     "t.`id` IN (" + ", ".join(map(str, UPSTREAM_ORPHAN_GENERIC_IDS)) + ")", 331, None),
    # conditions the core rejects at load (and so never evaluates): a DB-guid condition whose spawn does not exist in this world, a quest condition
    # whose quest does not exist, an AND/OR/fit condition naming a condition that is not there; the third kind is repeated once so a chain of two goes with its
    # first dead link. Moved to the ledger, nothing reads them either way.
    ("conditions_db_guid_missing", "conditions", "delete",
     "t.`type` = 52 AND NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`guid` = t.`value1`) AND "
     "NOT EXISTS (SELECT 1 FROM `gameobject` g WHERE g.`guid` = t.`value1`)", 11, None),
    ("conditions_quest_missing", "conditions", "delete",
     "t.`type` = 8 AND NOT EXISTS (SELECT 1 FROM `quest_template` q WHERE q.`entry` = t.`value1`)", 1, None),
    ("conditions_dangling_link_1", "conditions", "delete",
     "(t.`type` IN (-1, -2) AND ((t.`value1` <> 0 AND t.`value1` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d)) OR "
     "(t.`value2` <> 0 AND t.`value2` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d)))) OR "
     "(t.`type` = 50 AND t.`value2` <> 0 AND t.`value2` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d))", 3, None),
    ("conditions_dangling_link_2", "conditions", "delete",
     "(t.`type` IN (-1, -2) AND ((t.`value1` <> 0 AND t.`value1` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d)) OR "
     "(t.`value2` <> 0 AND t.`value2` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d)))) OR "
     "(t.`type` = 50 AND t.`value2` <> 0 AND t.`value2` NOT IN (SELECT d.`condition_entry` FROM (SELECT `condition_entry` FROM `conditions`) d))", 3, None),
    ("movement_orphan_guid", "creature_movement", "delete",
     "NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`guid` = t.`id`)", 314, None),
    ("trainer_without_flag", "npc_trainer", "delete",
     "t.`entry` IN (SELECT c.`entry` FROM `creature_template` c WHERE (c.`npc_flags` & 16) = 0 AND c.`patch` = "
     "(SELECT MAX(x.`patch`) FROM `creature_template` x WHERE x.`entry` = c.`entry`))", 66, None),
    # a menu whose every row names a missing npc_text and that nothing opens: the core skips it at load and then
    # logs its options as being for a nonexistent menu, so both go (the options by the next rule)
    ("gossip_menu_unused_no_text", "gossip_menu", "delete",
     "t.`entry` NOT IN (SELECT d.`entry` FROM (SELECT m.`entry` FROM `gossip_menu` m JOIN `npc_text` n ON n.`ID` = m.`text_id`) d) AND "
     "NOT EXISTS (SELECT 1 FROM `creature_template` c WHERE c.`gossip_menu_id` = t.`entry`) AND "
     "NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE (g.`type` = 2 AND g.`data3` = t.`entry`) OR (g.`type` = 10 AND g.`data19` = t.`entry`)) AND "
     "NOT EXISTS (SELECT 1 FROM `gossip_menu_option` o WHERE o.`action_menu_id` = t.`entry`)", 1, None),
    # menu 0 is the default menu: it has options and no gossip_menu row
    ("gossip_option_no_menu", "gossip_menu_option", "delete",
     "t.`menu_id` <> 0 AND NOT EXISTS (SELECT 1 FROM `gossip_menu` m WHERE m.`entry` = t.`menu_id`)", 2, None),
    # not dead on a questgiver with quests: the menu id alone makes it show the greeting with its quest list instead of the quest window
    # (Player::SendPreparedGossip), as in Tortoise. A scripted one opens its window itself. Script name '0' means none (cleared further down).
    ("go_questgiver_no_menu", "gameobject_template", "zero",
     "t.`type` = 2 AND t.`data3` > 0 AND NOT EXISTS (SELECT 1 FROM `gossip_menu` m WHERE m.`entry` = t.`data3`) AND NOT (t.`script_name` IN ('', '0') AND "
     "(EXISTS (SELECT 1 FROM `gameobject_questrelation` q WHERE q.`id` = t.`entry`) OR "
     "EXISTS (SELECT 1 FROM `gameobject_involvedrelation` q WHERE q.`id` = t.`entry`)))", 59, "t.`data3` = 0"),
    ("go_goober_no_menu", "gameobject_template", "zero",
     "t.`type` = 10 AND t.`data19` > 0 AND NOT EXISTS (SELECT 1 FROM `gossip_menu` m WHERE m.`entry` = t.`data19`)", 0, "t.`data19` = 0"),
    ("creature_no_menu", "creature_template", "zero",
     "t.`gossip_menu_id` > 0 AND NOT EXISTS (SELECT 1 FROM `gossip_menu` m WHERE m.`entry` = t.`gossip_menu_id`)", 4, "t.`gossip_menu_id` = 0"),
    ("go_button_no_trap", "gameobject_template", "zero",
     "t.`type` = 1 AND t.`data3` > 0 AND NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`data3`)", 0, "t.`data3` = 0"),
    ("go_chest_no_trap", "gameobject_template", "zero",
     "t.`type` = 3 AND t.`data7` > 0 AND NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`data7`)", 0, "t.`data7` = 0"),
    ("go_focus_no_trap", "gameobject_template", "zero",
     "t.`type` = 8 AND t.`data2` > 0 AND NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`data2`)", 0, "t.`data2` = 0"),
    ("go_goober_no_trap", "gameobject_template", "zero",
     "t.`type` = 10 AND t.`data12` > 0 AND NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`data12`)", 0, "t.`data12` = 0"),
    ("go_focus_trap_not_a_trap", "gameobject_template", "zero",
     "t.`type` = 8 AND t.`data2` > 0 AND EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`data2` AND g.`type` <> 6)", 1, "t.`data2` = 0"),
    ("locales_gameobject_orphan", "locales_gameobject", "delete",
     "NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`entry`)", 20, None),
    ("event_creature_data_orphan", "game_event_creature_data", "delete",
     "NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`guid` = t.`guid`)", 14, None),
    ("locales_gossip_option_orphan", "locales_gossip_menu_option", "delete",
     "NOT EXISTS (SELECT 1 FROM `gossip_menu_option` o WHERE o.`menu_id` = t.`menu_id` AND o.`id` = t.`id`)", 14, None),
    ("pool_creature_orphan", "pool_creature", "delete",
     "NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`guid` = t.`guid`)", 9, None),
    ("pool_gameobject_orphan", "pool_gameobject", "delete",
     "NOT EXISTS (SELECT 1 FROM `gameobject` g WHERE g.`guid` = t.`guid`)", 6, None),
    ("event_quest_orphan", "game_event_quest", "delete",
     "NOT EXISTS (SELECT 1 FROM `quest_template` q WHERE q.`entry` = t.`quest`)", 4, None),
    ("go_questrelation_orphan", "gameobject_questrelation", "delete",
     "NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`id`)", 1, None),
    ("go_involvedrelation_orphan", "gameobject_involvedrelation", "delete",
     "NOT EXISTS (SELECT 1 FROM `gameobject_template` g WHERE g.`entry` = t.`id`)", 1, None),
    ("gossip_menu_condition_missing", "gossip_menu", "zero",
     "t.`condition_id` > 0 AND NOT EXISTS (SELECT 1 FROM `conditions` c WHERE c.`condition_entry` = t.`condition_id`)", 2, "t.`condition_id` = 0"),
    ("fishing_loot_condition_missing", "fishing_loot_template", "zero",
     "t.`condition_id` > 0 AND NOT EXISTS (SELECT 1 FROM `conditions` c WHERE c.`condition_entry` = t.`condition_id`)", 2, "t.`condition_id` = 0"),
    # The core moves a transport by the path time it calculates from the client's path data (ShipTransport::SetPeriod(pathTime)); the
    # `period` column is only compared with that value at boot (TransportMgr "Calculated period ... doesn't match db value"). Tortoise's own
    # core never reads the column (its transports table is guid, entry), so the Tortoise values are leftovers: the five within 1 to 554 ms
    # are rounding, the six 13 to 223 s off are placeholders. The column is set to the calculated value, the ledger keeps the old one.
    ("transport_period_calculated", "transports", "zero",
     "t.`entry` IN (176231, 177233, 175080, 176244, 20809, 20808, 181646, 190549, 190550, 190552, 176250) AND t.`period` <> CASE t.`entry` WHEN 176231 THEN 329312 WHEN 177233 THEN 317040 WHEN 175080 THEN 303462 WHEN 176244 THEN 316411 WHEN 20809 THEN 355554 WHEN 20808 THEN 363975 WHEN 181646 THEN 234534 WHEN 190549 THEN 566763 WHEN 190550 THEN 245034 WHEN 190552 THEN 374052 WHEN 176250 THEN 300055 ELSE t.`period` END", 11,
     "t.`period` = CASE t.`entry` WHEN 176231 THEN 329312 WHEN 177233 THEN 317040 WHEN 175080 THEN 303462 WHEN 176244 THEN 316411 WHEN 20809 THEN 355554 WHEN 20808 THEN 363975 WHEN 181646 THEN 234534 WHEN 190549 THEN 566763 WHEN 190550 THEN 245034 WHEN 190552 THEN 374052 WHEN 176250 THEN 300055 ELSE t.`period` END"),
    # script names that name no code anywhere: '0' is an export artefact; the others are named by Tortoise rows whose
    # C++ does not exist in the Tortoise source either (Tortoise logs "Script not found" for them too). Clearing the
    # name changes nothing at run time and the ledger keeps the old name.
    ("script_name_zero_creature", "creature_template", "zero", "t.`script_name` = '0'", 1, "t.`script_name` = ''"),
    ("script_name_zero_gameobject", "gameobject_template", "zero", "t.`script_name` = '0'", 1, "t.`script_name` = ''"),
    ("script_name_no_code_creature", "creature_template", "zero", "t.`script_name` IN ('npc_alexandros_mograine', 'duplicate_tirion_fordring', 'npc_breanna_darrowmont', 'npc_chieftain_icepaw', 'npc_chromie_dialogue', 'npc_distance_trigger', 'npc_frostshiv', 'npc_kitten', 'npc_lady_ripper', 'npc_nasuna', 'npc_surgeon_go', 'npc_teslinah')", 12, "t.`script_name` = ''"),
    ("script_name_no_code_gameobject", "gameobject_template", "zero", "t.`script_name` IN ('custom_dungeon_portal', 'go_airplane', 'go_curious_leaf')", 3, "t.`script_name` = ''"),
    ("script_name_no_code_item", "item_template", "zero", "t.`script_name` IN ('item_radio', 'item_temporal_bronze_disc')", 2, "t.`script_name` = ''"),
    ("script_name_no_code_spell", "spell_template", "zero", "t.`script_name` = 'spell_druid_wrath'", 1, "t.`script_name` = ''"),
]


def run_sql(a, sql):
    r = subprocess.run([a.mysql, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, a.db], input=sql,
                       capture_output=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise SystemExit("sql failed: " + (r.stderr.strip().splitlines() or ["?"])[-1])


def query(a, sql):
    r = subprocess.run([a.mysql, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, "-N", "-B", a.db, "-e", sql],
                       capture_output=True, encoding="utf-8", errors="replace")
    if r.returncode:
        raise SystemExit("query failed: " + (r.stderr.strip().splitlines() or ["?"])[-1])
    return [line.split("\t") for line in r.stdout.splitlines() if line.strip()]


def table_exists(a, table):
    return bool(query(a, "SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = '%s'" % table))


def count_sql(table, pred):
    return "SELECT COUNT(*) FROM `%s` t WHERE %s" % (table, pred)


def rule_sql(rule, columns=None):
    """The SQL of one rule. `columns` names the table's columns: a ledger made before a column was added still takes the row."""
    name, table, kind, pred, _lines, zero = rule
    ledger = LEDGER % table
    into, what = "", "t.*"
    if columns:
        into = " (%s)" % ", ".join("`%s`" % c for c in ["mcm_rule"] + columns)
        what = ", ".join("t.`%s`" % c for c in columns)
    out = ["CREATE TABLE IF NOT EXISTS `%s` AS SELECT CAST('' AS CHAR(48)) AS `mcm_rule`, t.* FROM `%s` t WHERE 0;" % (ledger, table),
           "INSERT INTO `%s`%s SELECT '%s', %s FROM `%s` t WHERE %s;" % (ledger, into, name, what, table, pred)]
    if kind == "delete":
        out.append("DELETE t FROM `%s` t WHERE %s;" % (table, pred))
    else:
        out.append("UPDATE `%s` t SET %s WHERE %s;" % (table, zero, pred))
    return "\n".join(out) + "\n"


# a pool that lost its members to pool_*_orphan: no creature, gameobject or child pool names it any more
EMPTY_POOL_PRED = ("NOT EXISTS (SELECT 1 FROM `pool_creature` x WHERE x.`pool_entry` = t.`entry`) AND "
                   "NOT EXISTS (SELECT 1 FROM `pool_gameobject` x WHERE x.`pool_entry` = t.`entry`) AND "
                   "NOT EXISTS (SELECT 1 FROM `pool_pool` x WHERE x.`mother_pool` = t.`entry`) AND "
                   "t.`entry` IN (SELECT `pool_entry` FROM `mcm_dead_pool_creature` UNION SELECT `pool_entry` FROM `mcm_dead_pool_gameobject`)")


def apply_rule(a, rule):
    """Run one rule. The columns the table gained since its ledger was made are added to the ledger first."""
    table, pred = rule[1], rule[3]
    if not int(query(a, count_sql(table, pred))[0][0]):
        return
    cols = query(a, "SELECT column_name, column_type FROM information_schema.columns WHERE table_schema = DATABASE() "
                    "AND table_name = '%s' ORDER BY ordinal_position" % table)
    ledger = LEDGER % table
    if table_exists(a, ledger):
        have = {r[0] for r in query(a, "SELECT column_name FROM information_schema.columns WHERE table_schema = DATABASE() "
                                       "AND table_name = '%s'" % ledger)}
        for name, kind in cols:
            if name not in have:
                run_sql(a, "ALTER TABLE `%s` ADD COLUMN `%s` %s NULL;" % (ledger, name, kind))
    run_sql(a, rule_sql(rule, [r[0] for r in cols]))


def all_rules(a):
    """RULES, plus the empty-pool rule once its ledgers exist (it is only defined for pools this stage emptied)."""
    rules = list(RULES)
    if table_exists(a, LEDGER % "pool_creature") and table_exists(a, LEDGER % "pool_gameobject"):
        rules.append(("pool_emptied", "pool_template", "delete", EMPTY_POOL_PRED, 1, None))
    return rules


def offending(a):
    result = []
    for rule in all_rules(a):
        name, table, _kind, pred, lines, _zero = rule
        if not table_exists(a, table):
            continue
        n = int(query(a, count_sql(table, pred))[0][0])
        result.append((name, table, n, lines))
    return result


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mode", choices=("check", "count", "apply"))
    ap.add_argument("--db")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3317)
    ap.add_argument("--user", default="mangos")
    ap.add_argument("--password", default="mangos")
    ap.add_argument("--mysql", default="mysql")
    a = ap.parse_args(argv)
    if not a.db:
        raise SystemExit("--db is required")
    if a.mode in ("check", "count"):
        rows = offending(a)
        bad = 0
        for name, table, n, lines in rows:
            print("%-34s %-28s offending %5d   (boot log lines 2026-12-20: %d)" % (name, table, n, lines))
            bad += n
        print("rules: %d, offending rows: %d" % (len(rows), bad))
        return 1 if (bad and a.mode == "check") else 0
    # apply: the static rules first, then the pools those rules emptied
    for rule in RULES:
        if table_exists(a, rule[1]):
            apply_rule(a, rule)
    for rule in all_rules(a)[len(RULES):]:
        apply_rule(a, rule)
    print("dead rows applied to %s" % a.db)
    return 0


if __name__ == "__main__":
    sys.exit(main())
