-- target: world
-- migration: 20261227003000_world
-- generated: 2026-12-27T00:30:00Z
-- files: four questgiver objects name their gossip menu again, as in Tortoise
-- ==============================================
-- Altar of Suntara, Altar of Hakkar, Malyfous's Catalogue and the Shatterblade Bounty Board. Their menus have no gossip_menu
-- row in Tortoise either, but the link decides which window opens: with a menu id the object shows the greeting with its quest
-- list, without one the quest window opens at once.
UPDATE `gameobject_template` SET `data3` = 1282 WHERE `entry` = 148498 AND `type` = 2;
UPDATE `gameobject_template` SET `data3` = 1288 WHERE `entry` = 148836 AND `type` = 2;
UPDATE `gameobject_template` SET `data3` = 2985 WHERE `entry` = 175927 AND `type` = 2;
UPDATE `gameobject_template` SET `data3` = 41948 WHERE `entry` = 2020168 AND `type` = 2;
-- they are no longer zeroed, so the ledger of zeroed references lets them go
DELETE FROM `mcm_dead_gameobject_template` WHERE `mcm_rule` = 'go_questgiver_no_menu' AND `entry` IN (148498, 148836, 175927, 2020168);
