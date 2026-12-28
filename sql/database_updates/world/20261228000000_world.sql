-- target: world
-- migration: 20261228000000_world
-- Ancient Spirit (4261) is complete only after Arei's escort: the exploration-or-event flag (2).
-- npc_arei starts the escort on accept and gives the credit at its end.

UPDATE `quest_template` SET `SpecialFlags` = `SpecialFlags` | 2 WHERE `entry` = 4261 AND (`SpecialFlags` & 2) = 0;
