-- target: world
-- migration: 20261226120100_world
-- generated: 2026-12-26T12:01:00Z
-- files: the last rows of two Silithus creatures as Tortoise has them; two conditions leave the base
-- ==============================================
-- The rows of a world without the C++ scripts are in the .rows.sql files of the zone modules. A rows install runs its
-- module SQL again after this update.
INSERT IGNORE INTO `conditions` (`condition_entry`,`type`,`value1`,`value2`,`value3`,`value4`,`flags`) VALUES
(5501951,1041,1,1,1,0,2);
REPLACE INTO `creature_ai_events` (`id`,`creature_id`,`condition_id`,`event_type`,`event_inverse_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action1_script`,`action2_script`,`action3_script`,`comment`) VALUES
(5501493,14862,0,5,0,100,1,0,0,1,0,5501493,0,0,'Emissary Roman\'khan - a player killed: 2 % of his mana back'),
(5501932,15449,5501951,30,0,100,0,0,0,0,0,5501932,0,0,'the abomination - the fight stops');
DELETE FROM `creature_ai_scripts` WHERE `id` IN (5501493);
INSERT IGNORE INTO `creature_ai_scripts` (`id`,`delay`,`priority`,`command`,`datalong`,`datalong2`,`datalong3`,`datalong4`,`target_param1`,`target_param2`,`target_type`,`data_flags`,`dataint`,`dataint2`,`dataint3`,`dataint4`,`x`,`y`,`z`,`o`,`condition_id`,`comments`) VALUES
(5501493,0,0,94,2,3,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,'Emissary Roman\'khan - 2 % of his mana back (silithus.cpp:1257)');
DELETE FROM `generic_scripts` WHERE `id` IN (5501963);
DELETE FROM `conditions` WHERE `condition_entry` IN (5501955,9365,9026802);
