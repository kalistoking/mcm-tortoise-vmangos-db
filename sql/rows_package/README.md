# Rows package (Turtle minus upstream, in this core's numbering)

The script rows, conditions, hook-table rows and references of the Tortoise WoW world that vmangos upstream lacks, plus the raid creature
rows (Naxxramas, Molten Core, Temple and Ruins of Ahn'Qiraj), as ready-made SQL for the rows engine `mod-tortoise-db-scripts` of the core.
No Turtle database is needed to apply them. The module's own mechanism files (00_schema, 47_drop_legacy_script_table, 55_deal_damage_kill_datalong,
90_state) and `apply.py` stay in the core (`modules/mod-tortoise-db-scripts/sql/import`); the order of all files is the list in its `apply.py`.

- **Pristine base:** official vmangos world dump db-89a0aef plus the six tables of the module's `sql/module_tables.sql` (181 tables).
- **Turtle source:** the Tortoise world as of 2026-12-15 (its generic_scripts repeat rows, 98,170 for 15,124 distinct; the generator keeps each row once, with the multiplicity of the source: `--raw tw_world_src`). Condition ids that collide with upstream are renumbered to 11000000+id (`mcm_condition_map`, 267 rows).
- **Apply** (to a fresh copy of the base, once): `python <core>/modules/mod-tortoise-db-scripts/sql/import/apply.py --db p5fresh --package-dir <this directory> --host 127.0.0.1 --port 3306 --user mangos --password ...`
  It verifies the MD5SUMS of both directories, applies the files in order and compares conditions / generic_scripts / mcm_condition_map with `EXPECTED.txt` (6704 / 16549 / 267). `tw_ids.txt` lists the Turtle-layer script ids (3549) and condition entries (5952) for the audit (`--tw-ids-file`); the clean-base rows outside it are upstream's, not the package's.
- **Content version:** `91_content_version.sql` creates `mcm_content_version(package, version, numbering_version)` with the row ('rows', 1, 1). The module expects version 1 and logs a warning when the table is missing and an error when the version differs. Raise it together with the module constant.
- **Regenerate** after every change of the import (maintainers, needs the Turtle DB): run the generators of the core's `modules/mod-tortoise-db-scripts/tools` with `--out` (or `MCM_ROWS_PACKAGE_DIR`) set to this directory, then rewrite `MD5SUMS.txt` and commit. Files 40-62 other than the generated ones (47 rows, 48, 49-54, 57-59) are written by hand or by tools of this repository (`tools/db/package_fixups.py`).

## 63 and 64: the rows of Tortoise's row packages (converted world only)

`63_tortoise_d6_rows.sql` carries what Tortoise's dungeon and raid row packages add or change and the converted world did not yet hold:
creature AI rows and their scripts, the conditions they name, spawns, gameobject scripts and state, gossip and the creature settings the rows need.
`64_tortoise_d6_rows_cpp_covered.sql` holds the part that belongs to the dungeons, events and zones with a C++ module in
`modules/COMPILES.txt` of the core (Stratholme, both Karazhan Halls, Stormwind Vaults, Zul'Gurub, Silithus, Ironforge, Mirage Raceway, War Effort, The Cleaner).

The installers of the core apply them to the converted world (`sql/base`): selection `rows` applies 63 and 64, selection `both` applies 63 only
(its C++ modules run the content of 64), selection `all` applies neither. They are not part of the stock route (`apply.py`): they need the
converted world. Both are idempotent; 64 applies after 63.

## 65: what the C++ world does not carry (converted world only)

`65_rows_out_of_base.sql` holds the EventAI rows, scripts, creature settings (`ai_name`, detection and leash ranges, auras), Majordomo's
gossip menus and the dropped upstream class that stand in for the C++ raid scripts. `sql/base` does not carry them, so a world with the
raid modules equals Turtle. The installers apply it for selections `rows` and `both`, before 53 and 54.

## 66: absolute statistics of the rows

Applied on selections `rows` and `both` (after 63, or 64). `all` and `cpp` build `mod-stormwind-vaults`, which sets the same mana itself; on `both` the file repeats what the module does. The rows' 50000 mana of Tham'Grarr and Aszosh Grimflame goes into `creature_template_stats`, which replaces the template's mana.

## Source

Turtle (Tortoise WoW) content: the rows of this package are derived from the Tortoise WoW world data. Origin: Tortoise WoW (the game server's world database), copied and renumbered for this core; the instance rows (49-54, 57-59) are written for this core to replace the C++ of the raid modules. The rows are derived, publicly known Tortoise WoW content; see `NOTICE` in the root of this repository.
