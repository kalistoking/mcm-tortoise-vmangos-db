-- target: world
-- migration: 20261225040000_world
-- generated: 2026-12-25T04:00:00Z
-- files: skill_line_ability rows get the client build the server loads
-- ==============================================
-- The loader reads skill_line_ability WHERE build = 5875. The converted world wrote 0 in every row, so the server loaded
-- no skill line abilities at all: no spells learned with a skill, no racial or class skill lists, no skill-up spells.
UPDATE IGNORE `skill_line_ability` SET `build`=5875 WHERE `build`=0;
