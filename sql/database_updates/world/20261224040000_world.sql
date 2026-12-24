-- target: world
-- migration: 20261224040000_world
-- generated: 2026-12-24T04:00:00Z
-- files: tortoise_loot_condition_ids.sql
-- ==============================================
-- FILE: tortoise_loot_condition_ids.sql
-- ==============================================
-- Loot rows still named the Tortoise condition id; in this world that id is a different condition.
-- Fishing by time of day works again, and a few creature and skinning drops get their Tortoise condition.

UPDATE `fishing_loot_template` SET `condition_id` = 11000081 WHERE `condition_id` = 81;
UPDATE `fishing_loot_template` SET `condition_id` = 11000153 WHERE `condition_id` = 153;
UPDATE `creature_loot_template` SET `condition_id` = 11000072 WHERE `condition_id` = 72;
UPDATE `creature_loot_template` SET `condition_id` = 11000002 WHERE `condition_id` = 4215;
UPDATE `skinning_loot_template` SET `condition_id` = 11000072 WHERE `condition_id` = 72;
