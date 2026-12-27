-- target: world
-- migration: 20261227050000_world
-- generated: 2026-12-27T05:00:00Z
-- files: rise_obsidion_requirement.sql
-- ==============================================
-- FILE: rise_obsidion_requirement.sql
-- ==============================================
-- Rise, Obsidion! (3566) is offered only with a living Obsidion (8400) within 166 yd of the player, in every world, as
-- in Tortoise. The C++ of npc_dying_archaeologist hides the quest from the gossip menu, but not the quest giver mark.
-- Idempotent; restart the world server after it.
REPLACE INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `value3`, `value4`, `flags`) VALUES
(5100002, 20, 8400, 166, 0, 0, 0);
UPDATE `quest_template` SET `RequiredCondition` = 5100002 WHERE `entry` = 3566 AND `RequiredCondition` IN (0, 5100002);
