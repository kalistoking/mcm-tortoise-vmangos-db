-- target: world
-- migration: 20261223210200_world
-- generated: 2026-12-23T21:02:00Z
-- files: tortoise_template_values.sql
-- ==============================================
-- FILE: tortoise_template_values.sql
-- ==============================================
-- Idempotent; restart the world server after it.

-- 1. Creatures whose Tortoise events run (ai_name EventAI) and were switched off here.
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` IN (1892, 1893, 1896, 3284, 3285, 3385, 5661, 6047, 11064, 11746, 16390) AND `ai_name` = '';

-- 2. Manascale Ley-Seeker drops its loot, as in Tortoise.
UPDATE `creature_template` SET `loot_id` = 2000291 WHERE `entry` = 59989 AND `loot_id` = 0;
