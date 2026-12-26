-- target: world
-- migration: 20261226120000_world
-- generated: 2026-12-26T12:00:00Z
-- files: rows only a world without the C++ scripts reads leave the base; rows nothing reads are removed
-- ==============================================
-- The rows of the first kind are now in the .rows.sql files of the content modules. A rows install runs its module SQL
-- again after this update. The rows of the second kind are shadowed by C++ that both installs run.
DELETE FROM `aura_event_script` WHERE `spell_id`=4962 AND `eff_index`=0 AND `event`=0 AND `script_id`=9100003;
DELETE FROM `aura_event_script` WHERE `spell_id`=4962 AND `eff_index`=0 AND `event`=1 AND `script_id`=9100004;
DELETE FROM `aura_event_script` WHERE `spell_id`=12098 AND `eff_index`=0 AND `event`=0 AND `script_id`=9100005;
DELETE FROM `aura_event_script` WHERE `spell_id`=12098 AND `eff_index`=0 AND `event`=1 AND `script_id`=9100006;
DELETE FROM `aura_event_script` WHERE `spell_id`=16869 AND `eff_index`=0 AND `event`=0 AND `script_id`=9100001;
DELETE FROM `aura_event_script` WHERE `spell_id`=16869 AND `eff_index`=0 AND `event`=1 AND `script_id`=9100002;
DELETE FROM `aura_event_script` WHERE `spell_id`=23397 AND `eff_index`=0 AND `event`=1 AND `script_id`=4698001;
DELETE FROM `aura_event_script` WHERE `spell_id`=23603 AND `eff_index`=1 AND `event`=0 AND `script_id`=4698002;
DELETE FROM `aura_event_script` WHERE `spell_id`=24314 AND `eff_index`=0 AND `event`=0 AND `script_id`=3091101;
DELETE FROM `aura_event_script` WHERE `spell_id`=24314 AND `eff_index`=0 AND `event`=1 AND `script_id`=3091109;
DELETE FROM `aura_event_script` WHERE `spell_id`=28169 AND `eff_index`=0 AND `event`=5 AND `script_id`=9324002;
DELETE FROM `aura_event_script` WHERE `spell_id`=28169 AND `eff_index`=0 AND `event`=6 AND `script_id`=9324003;
DELETE FROM `aura_event_script` WHERE `spell_id`=29153 AND `eff_index`=0 AND `event`=0 AND `script_id`=9018001;
DELETE FROM `aura_event_script` WHERE `spell_id`=29153 AND `eff_index`=0 AND `event`=1 AND `script_id`=9018002;
DELETE FROM `aura_event_script` WHERE `spell_id`=44053 AND `eff_index`=0 AND `event`=2 AND `script_id`=9263001;
DELETE FROM `aura_event_script` WHERE `spell_id`=51087 AND `eff_index`=0 AND `event`=2 AND `script_id`=9263003;
DELETE FROM `aura_event_script` WHERE `spell_id`=51100 AND `eff_index`=0 AND `event`=1 AND `script_id`=9263002;
DELETE FROM `aura_event_script` WHERE `spell_id`=51100 AND `eff_index`=1 AND `event`=1 AND `script_id`=9263002;
DELETE FROM `aura_event_script` WHERE `spell_id`=51100 AND `eff_index`=2 AND `event`=1 AND `script_id`=9263002;
DELETE FROM `aura_event_script` WHERE `spell_id`=51166 AND `eff_index`=0 AND `event`=3 AND `script_id`=9263006;
DELETE FROM `creature_ai_events` WHERE `id` IN (1595704,5500397,5500474,5500772,5501043,5501044,5501045,5501046,5501047,5501048,5501049,5501294,5501934,5501960,5501961,5501962,5504041,5504042,5504043,5504044,5504045,9026107,9026108,9026120,9026121,9026122,9026123,9026124,9026125,9026126,9026127,9026128,9026129,9026130,9026131,9026132,9026133,9026134,9026135,9026136,9026137,9026138,9026139,9026140,9026141,9026142,9026143,9026144,9026145,9026146,9026147);
DELETE FROM `gameobject_use_generic_script` WHERE `entry`=177746 AND `script_id`=5501045;
DELETE FROM `gameobject_spawn_state` WHERE `guid`=21 AND `ord`=0;
DELETE FROM `gameobject_spawn_state` WHERE `guid`=28594 AND `ord`=0;
DELETE FROM `gameobject_spawn_state` WHERE `guid`=533006 AND `ord`=1;
DELETE FROM `quest_relation_condition` WHERE `giver_type`=0 AND `giver_entry`=15612 AND `quest`=8732;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=1761 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504001 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504002 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504002 AND `id`=1;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504002 AND `id`=2;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504002 AND `id`=3;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504003 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504003 AND `id`=1;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504003 AND `id`=2;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504004 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504004 AND `id`=1;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504004 AND `id`=2;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504005 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504005 AND `id`=1;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504005 AND `id`=2;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504006 AND `id`=0;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504006 AND `id`=1;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504006 AND `id`=2;
DELETE FROM `gossip_menu_option` WHERE `menu_id`=5504007 AND `id`=0;
DELETE FROM `gossip_menu` WHERE `entry`=5504001 AND `text_id`=7339;
DELETE FROM `gossip_menu` WHERE `entry`=5504001 AND `text_id`=7393;
DELETE FROM `gossip_menu` WHERE `entry`=5504002 AND `text_id`=7340;
DELETE FROM `gossip_menu` WHERE `entry`=5504003 AND `text_id`=7341;
DELETE FROM `gossip_menu` WHERE `entry`=5504004 AND `text_id`=7361;
DELETE FROM `gossip_menu` WHERE `entry`=5504005 AND `text_id`=7362;
DELETE FROM `gossip_menu` WHERE `entry`=5504006 AND `text_id`=7363;
DELETE FROM `gossip_menu` WHERE `entry`=5504007 AND `text_id`=7364;
DELETE FROM `gossip_menu` WHERE `entry`=5504008 AND `text_id`=7365;
DELETE FROM `creature_ai_scripts` WHERE `id` IN (5500397,5500474,5500772,5501043,5501044,5501045,5501046,5501047,5501048,5501049,5501294,5501934,5501960,5504041,5504042,5504043,5504044,5504045,9026107,9026120);
DELETE FROM `gameobject_scripts` WHERE `id` IN (14032);
DELETE FROM `gossip_scripts` WHERE `id` IN (5504021,5504022,5504023,5504024,5504025,5504026,5504027,5504028,5504029,5504030,5504031,5504032,5504033);
DELETE FROM `spell_scripts` WHERE `id` IN (19250,22539,22972,22975,22976,22977,22978,22979,22980,22981,22982,22983,22984,22985);
DELETE FROM `generic_scripts` WHERE `id` IN (3091101,3091109,4091900,4091901,4091902,4091903,4091904,4091905,4091906,4698001,4698002,4698003,4698004,4698005,5501045,5501046,5501047,5501048,5501049,5501050,5504031,5504032,9018001,9018002,9026802,9026803,9026804,9026805,9026806,9100001,9100002,9100003,9100004,9100005,9100006,9263001,9263002,9263003,9263004,9263005,9324002,9324003);
DELETE FROM `spell_mod` WHERE `Id` IN (10258,28535,28542,29213,42036);
DELETE FROM `conditions` WHERE `condition_entry` IN (309690,309691,309692,309693,309694,309772,309963,310315,469700,531513,531514,818015,5400001,5500046,5500047,5500770,5500771,5500772,5500773,5501026,5501027,5501028,5501194,5501222,5501223,5501224,5501225,5501226,5501229,5501230,5501892,5501893,5501894,5501895,5501896,5501897,5501952,5501953,5501954,5501956,5502331,5502332,5502333,5502334,5502335,5502336,5502337,5502338,5502339,5502340,5502341,5502350,5502351,5502352,5502353,5502354,5502355,5502356,5502357,5502358,5502360,5502361,5502362,5502363,5502364,5502365,5502366,5502650,5502730,5504051,5504052,5504053,5504054,5504056,5504057,5504069,5504070,5504071,5504072,5504074,9026803,9026804,9100001,9100002,9262001,9262002,9262003,9262004,9262005,9262006,9262007,9262008,9262009,9263001,9263002,9263003,9315002,9315005,9315006,9315007,9420001,9420002,9420003,9420004,9420005,9420006,9420007,9420011,9420012,9420013,9420014,9420015,10309653,10309654,10309655,10309656,10309657);
UPDATE `creature_template` SET `gossip_menu_id`=0 WHERE `entry`=14822 AND `gossip_menu_id`=5504001;
UPDATE `creature_template` SET `ai_name`='' WHERE `entry` IN (6190,6193,6194,6195,6196,7885,7886,11560,15328,15368,16121) AND `ai_name`='EventAI';
