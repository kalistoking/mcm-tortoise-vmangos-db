-- target: world
-- migration: 20261223210900_world
-- generated: 2026-12-23T21:09:00Z
-- files: tortoise_events_bg_misc.sql
-- ==============================================
-- FILE: tortoise_events_bg_misc.sql
-- ==============================================
-- As in Tortoise: the five AQ war troop days (events 54-58) are disabled, Alterac Valley starts with 15 and Arathi
-- Basin with 5 players per team, two gameobjects spawn without the active flag and extended visibility, quest 8730 has
-- no extra condition and Marshal Windsor's escort (creature 9023, quest 4322) has its row. Idempotent.

UPDATE `game_event` SET `disabled` = 1 WHERE `entry` IN (54, 55, 56, 57, 58);
UPDATE `battleground_template` SET `min_players_per_team` = 15 WHERE `id` = 1;
UPDATE `battleground_template` SET `min_players_per_team` = 5 WHERE `id` = 3;
UPDATE `gameobject` SET `spawn_flags` = 0, `visibility_mod` = 0 WHERE `guid` IN (220101, 220141) AND `id` IN (180780, 180674);
UPDATE `quest_template` SET `RequiredCondition` = 0 WHERE `entry` = 8730 AND `RequiredCondition` = 229240;
INSERT IGNORE INTO `script_escort_data` (`creature_id`, `quest`, `escort_faction`) VALUES (9023, 4322, 11);
