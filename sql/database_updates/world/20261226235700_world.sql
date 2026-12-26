-- target: world
-- migration: 20261226235700_world
-- generated: 2026-12-26T23:57:00Z
-- files: the test copy of Mr. Smite goes
-- ==============================================
-- Creature 990646 was a copy of Mr. Smite (646) made to try his rows; nothing spawns it. Only rows worlds had it, from the
-- SQL of mod-deadmines, which no longer writes it. The weapon change scripts (generic_scripts) are the real one's and stay.
DELETE FROM `creature_ai_events` WHERE `creature_id`=990646;
DELETE FROM `creature_ai_scripts` WHERE `id` BETWEEN 16777201 AND 16777206 AND `comments` LIKE 'Mr. Smite (D6 rows)%';
DELETE FROM `creature_template` WHERE `entry`=990646;
