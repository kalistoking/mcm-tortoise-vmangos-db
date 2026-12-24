-- 63: the rows of the Tortoise d6 row packages (sql/d6 of the Tortoise development line, as of 2026-12-23) that the package did not carry.
-- Generated: the Tortoise source world with and without those packages was converted the same way; only the difference is here.
-- Applies to a world that holds files 00-62 of this package. A C++ installation never runs it. The rows of dungeons and zones that have a C++
-- module are in file 64.
-- The rows of each content module are in that module (core modules/<module>/data/sql/world/*.rows.sql).
-- Here stay only the rows no module carries.
REPLACE INTO `creature_ai_events` (`id`,`creature_id`,`condition_id`,`event_type`,`event_inverse_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action1_script`,`action2_script`,`action3_script`,`comment`) VALUES
('47502','475','0','4','0','100','0','0','0','0','0','47502','0','0','Kobold Tunneler - AC1 whole: rooted and not turning, on aggro');
DELETE FROM `creature_ai_scripts` WHERE `id`='47502';
REPLACE INTO `creature_ai_scripts` (`id`,`delay`,`priority`,`command`,`datalong`,`datalong2`,`datalong3`,`datalong4`,`target_param1`,`target_param2`,`target_type`,`data_flags`,`dataint`,`dataint2`,`dataint3`,`dataint4`,`x`,`y`,`z`,`o`,`condition_id`,`comments`) VALUES
('47502','0','0','74','17507','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','Kobold Tunneler - Passive Root on itself'),
('47502','0','1','95','1','536870912','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','Kobold Tunneler - can\'t rotate');
DELETE FROM `gossip_scripts` WHERE `id`='6003702';
REPLACE INTO `gossip_scripts` (`id`,`delay`,`priority`,`command`,`datalong`,`datalong2`,`datalong3`,`datalong4`,`target_param1`,`target_param2`,`target_type`,`data_flags`,`dataint`,`dataint2`,`dataint3`,`dataint4`,`x`,`y`,`z`,`o`,`condition_id`,`comments`) VALUES
('6003702','2','0','1','36','0','0','0','0','0','0','1','0','0','0','0','0','0','0','0','0','Player - Emote Attack 1H'),
('6003702','0','0','0','0','0','0','0','0','0','0','0','91300','0','0','0','0','0','0','0','0','Baxxil - Say Text'),
('6003702','0','0','4','147','1','2','0','0','0','0','0','0','0','0','0','0','0','0','0','0','Baxxil - Remove Gossip Flag'),
('6003702','2','1','8','91296','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','Player - Give Kill Credit'),
('6003702','2','2','48','100','1','0','0','0','0','0','4','0','0','0','0','0','0','0','0','0','Player - Kill Baxxil');
