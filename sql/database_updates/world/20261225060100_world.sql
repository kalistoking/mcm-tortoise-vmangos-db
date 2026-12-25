-- target: world
-- migration: 20261225060100_world
-- generated: 2026-12-25T06:01:00Z
-- files: war effort, Saurfang: the saved warning state is forgotten when he is spawned
-- ==============================================
-- The state of the warning, the speech and the march is a saved variable (31000). Its own reset runs only while
-- Saurfang is updated after the events ended, and he is despawned then, so a later Cenarion Hold attack never warned
-- and he stayed at his spawn point. A spawn outside event 61 now forgets the state; during the march it is kept.
DELETE FROM `creature_ai_scripts` WHERE `id` = 3100869;
DELETE FROM `creature_ai_events` WHERE `id` = 3100869;
INSERT IGNORE INTO `creature_ai_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `datalong4`, `comments`)
SELECT 3100869, 0, 54, 31000, 0, 1, 'Saurfang - spawned: state 0' FROM DUAL
WHERE EXISTS (SELECT 1 FROM `creature_ai_events` WHERE `id` = 3100832 AND `creature_id` = 987000);
INSERT IGNORE INTO `creature_ai_events` (`id`, `creature_id`, `condition_id`, `event_type`, `event_chance`, `event_flags`, `action1_script`, `comment`)
SELECT 3100869, 987000, 310380, 11, 100, 1, 3100869, 'Saurfang - spawned outside event 61: forgets the warning' FROM DUAL
WHERE EXISTS (SELECT 1 FROM `creature_ai_events` WHERE `id` = 3100832 AND `creature_id` = 987000)
AND EXISTS (SELECT 1 FROM `conditions` WHERE `condition_entry` = 310380 AND `type` = 12 AND `value1` = 61 AND `flags` = 1);
