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

## 63 to 66: only what no module carries (converted world only)

The rows that stand in for a content module's C++ (creature AI rows and their scripts, conditions, spawns, gameobject scripts and
state, gossip, creature settings) are in that module: `modules/<module>/data/sql/world/*.rows.sql` of the core. The installers
apply such a file only where the module's C++ is off. `63` to `66` here keep what belongs to no module; they are not part of the
stock route (`apply.py`). Selection `rows` applies 65, 53, 54, 63, 66 and 64; `both` applies from 65, 63, 64 and 66 what
`tools/db/standin_rows.py --no-module` gives. A row in these files must belong to no content module: the core's
`tools/testlab_pipeline/module_sql_gate.py --db-repo <this repository>` lists what breaks that.

## Source

Turtle (Tortoise WoW) content: the rows of this package are derived from the Tortoise WoW world data. Origin: Tortoise WoW (the game server's world database), copied and renumbered for this core; the instance rows (49-54, 57-59) are written for this core to replace the C++ of the raid modules. The rows are derived, publicly known Tortoise WoW content; see `NOTICE` in the root of this repository.
