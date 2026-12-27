# Clean boot ERROR lines: classes and what was done

Baseline: boot of `<prefix>_world` (installer conversion 2026-12-20), `boot_gate.py --max-errors -1`: **722 ERROR lines**.

Rule: an ERROR line is never harmless. Either the conversion removes its cause (`tools/db/dead_rows.py`, lossless: every removed or
zeroed row is kept in `mcm_dead_<table>` with the rule name), or the line is proven identical in upstream vmangos or in Tortoise's own
core and listed with a reason in `tools/db/boot_allowlist.tsv`. The core is untouched.

| Class | Lines | Origin | Treatment |
|---|---|---|---|
| creature_movement path for a nonexistent creature guid | 314 | raw Tortoise rows (17 guids), vm_world has none | dead_rows `movement_orphan_guid` |
| npc_trainer rows of a creature without the trainer flag | 66 (1547 rows) | raw Tortoise | `trainer_without_flag` |
| gameobject gossip_menu_id for a nonexistent menu | 63 | raw Tortoise | `go_questgiver_no_menu` (data3 = 0) for 59. The other 4 (148498, 148836, 175927, 2020168) have quests and no script: the id makes them show the greeting with the quest list, so it stays. The core logs this line only in strict mode (`LogFilter_DbStrictedCheck = 0`), as Tortoise's does |
| creature gossip_menu_id for a nonexistent menu | 4 | raw | `creature_no_menu` |
| gossip menu option for a nonexistent menu | 2 | raw | `gossip_option_no_menu` |
| trap GO missing / not a trap | 31 + 1 | raw | `go_*_no_trap`, `go_focus_trap_not_a_trap` (link = 0) |
| locales_gameobject / game_event_creature_data / locales_gossip_menu_option orphans | 20 / 14 / 14 | raw | `*_orphan` rules |
| pool_creature / pool_gameobject spawn that does not exist, empty pool 43525 | 9 / 6 / 1 | raw | `pool_*_orphan`, `pool_emptied` |
| game_event_quest, gameobject_questrelation/involvedrelation orphans | 4 / 1 / 1 | raw | `event_quest_orphan`, `go_*relation_orphan` |
| gossip_menu / fishing_loot_template condition_id that does not exist | 2 / 2 | raw | `*_condition_missing` (condition_id = 0, the core ignores it anyway) |
| transport period mismatch | 11 | `transports` identical in vm_world, raw, <prefix>_world | allow-list `transport_period` |
| Script registering but script_name not assigned | 102 | upstream C++ scripts Tortoise never assigns; Tortoise's core logs the same | allow-list |
| No script found for script_name | 28 | Tortoise names with no code yet (module backlog EX05) | allow-list |
| mod-shop skipped items 314, 456 | 2 | Tortoise rows with an unknown item | allow-list |
| gossip_menu with no npc_text and no user (62987; menu line + its option line) | 2 | raw | `gossip_menu_unused_no_text` (+ `gossip_option_no_menu` for its option) |
| pool map mix (pool_pool 5665, pool_gameobject 5004) | 12 | raw, upstream PoolMapChecker skips the foreign members | allow-list |
| GO 210287 type 22 with spell 0 | 1 | raw | allow-list |

Own defects fixed instead of allow-listed (2026-12-20): MCM target types 141/143 (Tortoise 41/43) are registered by `McmTwTargets.cpp` since core
ca9774b09 (17:13), the measured boot ran a DLL built at 15:06 - the 7 lines are gone on a current build; `mod-real` provoked three registry refusals on every
boot, now only with `mod-real.GuardSelfTest = 1` (core 2fb650d28).

## Origin proof of each allow-listed class

* **transport period (11):** `transports` has the same 13 rows in vm_world (upstream), raw Tortoise `source_world` and <prefix>_world; the period check compares them with the client DBC path, so the line is upstream's and Tortoise's.
* **script registering but not assigned (102 lines, 98 names):** 96 of the 98 names are assigned in the stock vmangos DB (mcm_vmbase) and none are in Tortoise's data: the core registers the upstream C++ scripts (spell_*, at_*, boss_*) that Tortoise data never uses; Tortoise's core logs this message for any unassigned class (ScriptMgr.cpp:4059). 5 names (boss_feugen, boss_magmadar, boss_stalagg, boss_thaddius, mob_masters_eye) are assigned in raw Tortoise but blank in the rows world on purpose: the rows layer replaces the C++ by EventAI rows (checked: creature 11982 and 15928 have script_name '' and ai_name EventAI in <prefix>_world).
* **no script found (28):** 27 of the names are assigned in raw Tortoise data and exist in no vmangos DB; they are Tortoise C++ scripts without a ported module yet (module backlog EX05); Tortoise's own core resolves them from its modules.
* **pool map mix (12):** pool_pool rows 5004/5031/5164 -> mother 5665 are the same in raw Tortoise (the mother mixes map 0 and map 229 children); the core's PoolMapChecker is upstream code and skips the foreign members the same way.
* **mod-shop 314, 456 (2):** both `shop_items` rows are byte-equal in raw Tortoise (item 92041 / 68070 unknown there too); the module skips them by design.
* **gossip_menu 62987 (2 lines):** raw Tortoise has the menu row and no npc_text 62987, and nothing opens it (no creature, gameobject or option names it; Nar'lan uses 6298701). The core skips it and logs its option as nonexistent; the unused menu and its option are moved to `mcm_dead_gossip_menu` / `mcm_dead_gossip_menu_option`.
* **GO 210287 (1):** raw Tortoise has type 22 data0 = 0 for it (checked).

Expected after: 722 - 563 (dead rows) - 7 (stale DLL) - 3 (mod-real) = **149 allow-listed lines, 0 unexplained**; `boot_gate` now reports `error_count`, `explained_error_count`
and `unexplained_error_count`, and `--max-errors` is checked against the unexplained ones. The number counts only after a rerun of the installer.


## The remaining 155 allow-listed lines, class by class

Measured on `<prefix>_world` (a boot-gate run: 155 ERROR lines, all explained). Evidence per name: `docs/boot-error-script-names.tsv` (class A) and `docs/boot-error-no-code-names.tsv` (the 18 names and the '0' rows cleared in class B, with row counts and code searches in Tortoise and in this core).

| class | lines | result |
|---|---|---|
| A. script registered, not assigned | 102 (98 names) | **cannot be fixed in data.** 2 names are unassigned in stock vmangos too; for 96 the stock vmangos DB assigns the C++ class to spells/creatures/objects/areatriggers whose Tortoise rows carry a different script (e.g. spell_warrior_execute_dummy vs spell_warrior_execute) or none, or the entity is not in the Tortoise data. Assigning the stock name would layer the upstream script over Tortoise behaviour; removing the registration is a core change (core stays upstream-pure). Allow-list now names the 98 scripts, so a new unassigned script is a new unexplained line. |
| B. no script found | 27 | **20 fixed:** `'0'` (2 lines; 2 creature_template + 355 gameobject_template rows) and 18 names that have no code in this core nor in Tortoise's development line (Tortoise logs "Script not found" for them as well) are cleared with a ledger row by `script_name_zero_*` / `script_name_no_code_*` (behaviour-neutral). **7 stay, port scheduled** (Tortoise has the C++): AV_commander, AV_dismount, event_rysons_beacon_alliance/destroyed/horde (battleground_alterac.cpp), npc_loothelper, boss_cindarion (mod-onyxias-lair). |
| C. pool map mix | 12 | **fixed:** pool 5004 (map 0 gameobject veins) holds a creature member of map 229 (pool_creature guid 40461); the foreign member is moved to `mcm_dead_pool_creature` by `pool_creature_foreign_map`, so pools 5004 and 5665 load. |
| D. transport period | 11 | **fixed:** the core moves a transport by the path time it calculates (`SetPeriod(pathTime)`); `transports.period` is only compared with it at boot, and Tortoise's own core never reads the column (its table is guid, entry). `transport_period_calculated` sets the 11 periods to the calculated value and keeps the old ones in `mcm_dead_transports`; no player-visible change. Table: `docs/transport-periods.md`. |
| E. shop 314 / 456, GO 210287 | 3 | **fixed:** mod-shop now hides a region-locked item with a detail line instead of an ERROR (both rows are region 2; the items exist in item_template, the earlier note about unknown items was wrong); GO 210287 (type 22, spell 0, no spawn, no reference) is moved to `mcm_dead_gameobject_template` by `go_spellcaster_no_spell_unused`. |

Result: 155 allow-listed lines become **109** (A 102 + B 7; D fixed) after a rerun of the installer on a core built with b8da98def; `dead_rows.py count` offending rows on <prefix>_world: pool_creature 1, gameobject_template 1 + 355 + 3, creature_template 2 + 12, item_template 2, spell_template 1.
