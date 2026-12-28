-- target: world
-- migration: 20261228180000_world
-- generated: 2026-12-28T18:00:00Z
-- files: rows the loader already drops or overrides at every start
-- ==============================================
-- Inherited rows that only make the server report them. Each statement stores what the loader does in memory,
-- so nothing changes in game.
-- pet spell list that does not exist
UPDATE `creature_template` SET `pet_spell_list_id`=0 WHERE (`entry`,`pet_spell_list_id`) IN ((730,9503),(831,9509),(854,9503),(855,9502),(858,9494),(949,9494),(1017,9502),(1019,9502),(1020,9501),(1021,9502),(1022,9502),(1082,9498),(1084,9498),(1140,9502),(1150,9498),(1151,9498),(1400,9496),(1417,9496),(1815,9506),(2172,9507),(2234,9509),(2235,9509),(2236,9509),(2322,9507),(2476,9497),(2544,9511),(2560,9502),(2561,9503),(3122,9500),(3123,9500),(3227,9500),(3228,9509),(3231,9495),(3254,9501),(3256,9501),(3257,9501),(3634,9501),(3811,9506),(3814,9509),(3819,9494),(4040,9494),(4264,9494),(4352,9503),(4356,9503),(4379,9494),(4548,9508),(4689,9508),(4690,9508),(5048,9486),(5224,9487),(5225,9487),(5755,9486),(5762,9486),(5842,9501),(5856,9494),(6250,9509),(6505,9504),(6507,9504),(6581,9504),(7268,9487),(8956,9506),(9684,9504),(10806,9506),(11370,9494),(11371,9490),(11372,9490),(11373,9490),(11739,9494),(12347,9510),(13596,9513),(14232,9503),(14233,9498),(14821,9505),(15043,9499),(60605,9511),(61075,9512),(61090,9489),(61091,9488),(61232,9494),(61859,9494),(62074,9494),(62123,9506),(62124,9506),(62190,9506),(62223,9502),(62225,9503),(62247,9494),(62258,9498),(62259,9498),(62760,627600),(62817,9517),(62818,9518),(62821,9516),(62823,9515),(62824,9515),(63041,9515),(63187,503),(80255,9491),(80259,9492),(80815,9493),(91791,9494)) AND `pet_spell_list_id` NOT IN (SELECT `entry` FROM `pet_spell_data`);
-- spell list that does not exist (the loader sets 0)
UPDATE `creature_template` SET `spell_list_id`=0 WHERE (`entry`,`spell_list_id`) IN ((61244,180115),(62051,62051),(62177,62177),(62210,622100),(62226,62226),(62227,62227),(62263,62263),(62321,62321),(62335,62335),(62341,62341),(62361,62361),(63065,63065),(63066,63066)) AND `spell_list_id` NOT IN (SELECT `entry` FROM `creature_spells`);
-- equipment that does not exist (the loader sets 0)
UPDATE `creature_template` SET `equipment_id`=0 WHERE (`entry`,`equipment_id`) IN ((352,352),(523,523),(931,931),(1571,1571),(1572,1572),(2409,2409),(3838,3838),(4267,4267),(8609,8609),(10583,10583),(11859,20764),(12596,12596),(15177,15177),(15178,15178),(16227,16227),(49012,49012),(49013,49013),(49014,49014),(49015,49015),(50142,50142),(51233,51233),(52153,52153),(60686,60686),(61132,61132),(61340,12991),(61341,13050),(61532,61532),(61549,61549),(61623,61623),(61978,20576),(62101,62101),(62111,20641),(62413,20703),(62453,20726),(62504,20740),(62507,20741),(62508,20742),(62523,20743),(62604,62604),(62605,62605),(62638,62638),(62639,62639),(62643,62643),(62644,62644),(62700,62700),(62708,62708),(62724,62724),(62726,62726),(62746,62746),(62756,62756),(62834,62834),(62929,62929),(62960,62960),(62961,62961),(62965,62965),(62967,62967),(63015,63015),(63026,63026),(63027,63027),(63068,63068),(63100,63100),(63101,63101),(63161,63161),(63162,63162),(63165,63165),(63186,63186),(63187,63187),(63196,63196),(63197,63197),(63199,63199),(63205,63205),(63207,63207),(63208,63208),(92943,92943),(93100,93100),(93101,93101),(93102,93102)) AND `equipment_id` NOT IN (SELECT `entry` FROM `creature_equip_template`);
-- links of spawns that do not exist (skipped by the loader)
DELETE FROM `creature_linking` WHERE (`guid`,`master_guid`) IN ((99967,2574092),(99968,2574092),(190215,190214),(190216,190214),(190217,190214),(190219,190218),(190220,190218),(190221,190218),(190223,190222),(190224,190222),(190226,190225),(190227,190225),(190229,190242),(190231,190230),(2570745,2570749),(2570747,2570749),(2570748,2570749),(2570750,2570749),(2570752,2570756),(2570753,2570756),(2570754,2570756),(2570755,2570756),(2570757,2570756),(2570758,2570761),(2570759,2570761),(2570760,2570761),(2570762,2570761),(2570766,2570761),(2570769,2570761),(2570803,2570820),(2570817,2570820),(2570818,2570820),(2570826,2570835),(2570830,2570835),(2570831,2570835),(2570832,2570835),(2570833,2570835),(2570834,2570835),(2570837,2570835),(2577558,2570820),(2577560,2570835)) AND (`guid` NOT IN (SELECT `guid` FROM `creature`) OR `master_guid` NOT IN (SELECT `guid` FROM `creature`));
-- addons of spawns that do not exist
DELETE FROM `creature_addon` WHERE `guid` IN (9874,21173,21174,42993,43036,43041,2563413,2578192,2578193,2597976,2599181,2622126) AND `guid` NOT IN (SELECT `guid` FROM `creature`);
-- gossip of spawns that do not exist (ignored by the loader)
DELETE FROM `npc_gossip` WHERE `npc_guid` IN (36,41,40591) AND `npc_guid` NOT IN (SELECT `guid` FROM `creature`);
-- locales of creatures that do not exist (skipped by the loader)
DELETE FROM `locales_creature` WHERE `entry` IN (25000,160014,160015) AND `entry` NOT IN (SELECT `entry` FROM `creature_template`);
-- idle spawns with a wander distance (the loader sets 0)
UPDATE `creature` SET `wander_distance`=0 WHERE `guid` IN (16595,16598,42340,53866,54574,54575,68543,80730,80732,2568023,2572945,2575438,2575439,2575440,2575441,2575442,2575443,2575444,2575445,2575446,2575447,2575448,2575449,2575450,2575451,2575452,2575453,2575454,2575455,2575456,2575457,2575458,2575459,2575460,2575634,2575635,2575650,2575651,2575652,2575661,2575724,2577353,2577354,2577355,2577961,2578194) AND `movement_type`=0 AND `wander_distance`<>0;
-- random movement without a wander distance (the loader makes them idle)
UPDATE `creature` SET `movement_type`=0 WHERE `guid` IN (2565624,2578856,2578857,2578858,2578859,2578860,2588245) AND `movement_type`=1 AND `wander_distance`=0;
-- buy count 0 (the loader sets 1)
UPDATE `item_template` SET `buy_count`=1 WHERE `entry` IN (70050,70051,70052,70053,70054,70059,70060,70062,70063,70064,81218,81219,81220,81221,81222,81223) AND `buy_count`=0;
-- required level equal to the spell level (0 means the same)
UPDATE `npc_trainer` SET `reqlevel`=0 WHERE (`entry`,`spell`) IN ((543,1853),(543,14922),(2878,1853),(2878,14922),(2879,1853),(2879,14922),(3306,1853),(3306,14922),(3545,1853),(3545,14922),(3620,1853),(3620,14922),(3622,1853),(3622,14922),(3624,1853),(3624,14922),(3688,1853),(3688,14922),(3698,1853),(3698,14922),(4320,1853),(4320,14922),(10086,1853),(10086,14922),(10088,1853),(10088,14922),(10089,1853),(10089,14922),(10090,1853),(10090,14922),(60488,1853),(60488,14922),(61629,1853),(61629,14922),(62949,1853),(62949,14922));
-- vendor 4082: items its template 1500035 already sells (ignored by the loader)
DELETE FROM `npc_vendor` WHERE `entry`=4082 AND `item` IN (159,1179,1205,2512,2515,2516,2519,2946,2947,3107,3111,3131,3135,4471,4496,4498,5048,6183) AND `item` IN (SELECT `item` FROM `npc_vendor_template` WHERE `entry`=1500035);
-- vendor 5870: items its template 1500070 already sells (ignored by the loader)
DELETE FROM `npc_vendor` WHERE `entry`=5870 AND `item` IN (117,2287,3770,3771,4599,8952) AND `item` IN (SELECT `item` FROM `npc_vendor_template` WHERE `entry`=1500070);
-- vendor 62835: items its template 1500023 already sells (ignored by the loader)
DELETE FROM `npc_vendor` WHERE `entry`=62835 AND `item` IN (2320,2321,2325,2604,2605,4289,4291,4340,4341,4342,6260,6261,7005,8343,10290,14341,50231) AND `item` IN (SELECT `item` FROM `npc_vendor_template` WHERE `entry`=1500023);
-- equipped items that do not exist (the loader sets 0)
UPDATE `creature_equip_template` SET `item1`=0 WHERE (`entry`,`item1`) IN ((20183,23505),(20464,1682));
-- equipped items that do not exist (the loader sets 0)
UPDATE `creature_equip_template` SET `item2`=0 WHERE (`entry`,`item2`) IN ((20162,27754));
-- equipped items no hand can hold (the loader sets 0)
UPDATE `creature_equip_template` SET `item1`=0 WHERE (`entry`,`item1`) IN ((20195,7873),(20196,5085),(20445,4294));
-- equipped items no hand can hold (the loader sets 0)
UPDATE `creature_equip_template` SET `item2`=0 WHERE (`entry`,`item2`) IN ((20153,4130),(20184,4130),(20185,4130),(20186,4130),(20189,18661));
-- inhabit type out of range (the loader sets 7)
UPDATE `creature_template` SET `inhabit_type`=7 WHERE `entry` IN (33042,50542,50543,62478,62479,62480) AND (`inhabit_type`=0 OR `inhabit_type`>7);
-- spell probability 0 (the loader sets 100)
UPDATE `creature_spells` SET `probability_2`=100 WHERE `entry` IN (180133) AND `probability_2`=0;
-- spell probability 0 (the loader sets 100)
UPDATE `creature_spells` SET `probability_3`=100 WHERE `entry` IN (180211,201100) AND `probability_3`=0;
-- spell probability 0 (the loader sets 100)
UPDATE `creature_spells` SET `probability_4`=100 WHERE `entry` IN (180319,201100) AND `probability_4`=0;
