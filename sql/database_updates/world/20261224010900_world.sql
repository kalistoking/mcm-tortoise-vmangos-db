-- target: world
-- migration: 20261224010900_world
-- generated: 2026-12-23T18:00:00Z
-- files: creature_dummy_spawns.sql
-- ==============================================
-- FILE: creature_dummy_spawns.sql
-- ==============================================
-- Two trigger spawns Tortoise removed (guids 332778, 332779).
DELETE FROM `creature` WHERE `guid` IN (332778, 332779) AND `id` = 60053;
