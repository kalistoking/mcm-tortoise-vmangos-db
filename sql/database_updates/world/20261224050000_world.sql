-- target: world
-- migration: 20261224050000_world
-- generated: 2026-12-24T05:00:00Z
-- files: tortoise_horde_condition.sql
-- ==============================================
-- The Horde-only condition as the stock condition 2 (team 67): the module-typed copy 11000002 is not known to a C++
-- installation, which then drops none of these items.
UPDATE `creature_loot_template` SET `condition_id` = 2 WHERE `condition_id` = 11000002;
