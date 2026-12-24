-- target: world
-- migration: 20261224011000_world
-- generated: 2026-12-23T18:00:00Z
-- files: loot_vendor_conditions.sql
-- ==============================================
-- FILE: loot_vendor_conditions.sql
-- ==============================================
-- Tortoise's loot and vendor rows name these condition ids with Tortoise's meaning; here the ids hold other conditions and Tortoise's are at id + 11000000.
UPDATE `creature_loot_template` SET `condition_id` = 11000072 WHERE `condition_id` = 72;
UPDATE `creature_loot_template` SET `condition_id` = 11000002 WHERE `condition_id` = 4215;
UPDATE `skinning_loot_template` SET `condition_id` = 11000072 WHERE `condition_id` = 72;
UPDATE `fishing_loot_template` SET `condition_id` = 11000081 WHERE `condition_id` = 81;
UPDATE `fishing_loot_template` SET `condition_id` = 11000153 WHERE `condition_id` = 153;
UPDATE `npc_vendor` SET `condition_id` = 11000227 WHERE `condition_id` = 227;
