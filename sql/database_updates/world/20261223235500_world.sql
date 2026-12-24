-- target: world
-- migration: 20261223235500_world
-- generated: 2026-12-23T23:55:00Z
-- files: easter_egg_scripts.sql
-- ==============================================
-- FILE: easter_egg_scripts.sql
-- ==============================================
-- The easter egg item and the egg hunter use the scripts of the core.
UPDATE `item_template` SET `script_name` = 'item_easter_egg' WHERE `entry` = 92010;
UPDATE `creature_template` SET `script_name` = 'npc_egg_hunter' WHERE `entry` = 60150;

