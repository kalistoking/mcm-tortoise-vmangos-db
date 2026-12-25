-- target: world
-- migration: 20261225060000_world
-- generated: 2026-12-25T06:00:00Z
-- files: war effort collector pages: the goal-reached text is no longer hidden by the team text
-- ==============================================
-- A gossip menu takes the text whose satisfied condition has the highest id. The team rows of the collector menus
-- used team conditions with higher ids than the goal conditions, so the goal-reached page never showed. Conditions
-- 3 (Alliance) and 2 (Horde) test the same team with ids below the goal conditions.
UPDATE `gossip_menu` SET `condition_id` = 3 WHERE `entry` BETWEEN 31000 AND 31029 AND `condition_id` = 11000003
AND EXISTS (SELECT 1 FROM `conditions` WHERE `condition_entry` = 3 AND `type` = 6 AND `value1` = 469 AND `flags` = 0);
UPDATE `gossip_menu` SET `condition_id` = 2 WHERE `entry` BETWEEN 31000 AND 31029 AND `condition_id` = 11000002
AND EXISTS (SELECT 1 FROM `conditions` WHERE `condition_entry` = 2 AND `type` = 6 AND `value1` = 67 AND `flags` = 0);
