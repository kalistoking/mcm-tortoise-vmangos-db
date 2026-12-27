-- target: world
-- migration: 20261227014000_world
-- generated: 2026-12-27T02:00:00Z
-- files: the Horde-only drops of Wrathtail Sea Witch in a mixed group
-- ==============================================
-- Tortoise names these drops with a NOT of a NOT: every looter is asked for the Horde team on his own. The plain team condition 2
-- also hides them from the whole loot of a group of both factions. Stock condition types, so C++ installs read it too.
INSERT IGNORE INTO `conditions` (`condition_entry`,`type`,`value1`,`value2`,`value3`,`value4`,`flags`) VALUES (11100002,-3,2,0,0,0,1);
UPDATE `creature_loot_template` SET `condition_id` = 11100002 WHERE `entry` = 3715 AND `item` IN (16645,16646,16647,16648,16649,16650,16651,16652,16653,16654,16655,16656) AND `condition_id` = 2;
