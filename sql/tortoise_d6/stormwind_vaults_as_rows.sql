-- Stormwind Vaults (map 35): its C++ as rows -- EPIC10 tier 2.
-- Written by the trt repo's scripts/tier2/stormwind_vaults.py, then Claude outputs/d6-wip/sv-rows/gen.py, from d6_world, and
-- stormwind_vaults_restore.sql puts
-- back what this replaces. R8: a person applies it, into the world database.
--
-- The C++ keeps its script names: mod-stormwind-vaults is the switch (AM1, the port notes).
-- Loaded, the C++ runs as before -- a script found by name comes first. Unloaded
-- (`module unload mod-stormwind-vaults`, which gives every creature standing a new AI at once),
-- the names find no script and the creatures run these rows (their ai_name).
--
-- Map 35 keeps nothing in C++ (B284): the rows beside the C++ -- the door, the guards, the trap -- carry the
-- NOT INSTANCE_SCRIPTED gate; the bosses read their rules only when their script names find no script.
-- Tham'Grarr's lines come from two name-only speakers (93109 Tham, 93110 Grarr); the bosses' spells run on
-- the C++'s event queues (B284 G7), their zone-wide says as chat type 7 (G9).
-- Needs the core of trt/b284-generic-core (G3-G11) and instance_data_slot / gameobject_spawn_state.
-- Open module-on vs module-off differences D1-D9 (A25, none accepted): trt Claude outputs/b284-stormwind-vaults-
-- rows-spec.md section 12 -- the 5 yd reach, the off-map whisper, the guardians, the evade, the wall,
-- the 30/101, Arc'tiras's Frost Nova after an evade, Nazorna. D2, the Gouge gate, is a probe step since sv-rows.
-- SV1 sv-rows (the SV2 module fixes, trt/sv2-module 21ec9f264): the Vault Door opens at the last of the four deaths
-- (slots 2-5) or at Arc'tiras' death, slots 0 and 2-5 are saved and the door spawns open after a reload (5001499),
-- Tham'Grarr says his death lines, and the obstructions stay gone for a week (command 81, 604800 s).
-- The four deaths read slot 2 == 1 as the shared 309310 and slots 3-5 == 1 as the base rows 4623, 298, 9938:
-- `conditions` is UNIQUE on (type, value1, value2, flags, value3, value4), so no second entry may hold them.
-- sv-rows-r1 (SV2 item 15): Damian's Backstab 46320 is armor-blind (spell_template customFlags 32,
-- SPELL_CUSTOM_IGNORE_ARMOR), as the module's copy of it: the whole-health one kills through armor (DA7).

UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` = 80830;
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` = 80850;
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` = 80851;
UPDATE `creature_template` SET `ai_name` = 'EventAI', `mana_min` = 50000, `mana_max` = 50000 WHERE `entry` = 80852;
UPDATE `creature_template` SET `ai_name` = 'EventAI', `mana_min` = 50000, `mana_max` = 50000 WHERE `entry` = 80853;
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` = 80854;
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `entry` = 93107;

DELETE FROM `conditions` WHERE `condition_entry` IN (35001, 35008, 35009, 35010, 35011, 35012, 35013, 35014, 35016, 35017, 35018, 35019, 35020, 35021, 35023, 35024, 35025, 35027, 35028, 35029, 35030, 35031, 35040, 10035003, 10035004, 10035005);
INSERT INTO `conditions`
(`condition_entry`, `type`, `value1`, `value2`, `value3`, `value4`, `flags`)
VALUES
(10035004, -1, 43001, 822002, 0, 0, 0),
(10035003, -1, 309310, 4623, 298, 9938, 0),
(10035005, -1, 43001, 10035003, 0, 0, 0),
(35008, 56, 0, 5, 0, 0, 2),
(35009, 56, 0, 5, 0, 0, 3),
(35010, 20, 93106, 5, 0, 0, 3),
(35011, -2, 35009, 35010, 0, 0, 0),
(35012, -2, 35009, 35010, 0, 0, 1),
(35013, 56, 0, 5, 0, 0, 0),
(35014, 41, 1, 1, 0, 0, 3),
(35016, 64, 0, 0, 0, 0, 0),
(35017, 38, 4, 2, 0, 0, 0),
(35018, 41, 39, 2, 0, 0, 0),
(35019, 41, 39, 2, 0, 0, 1),
(35040, 45, 0, 0, 0, 0, 2),
(35020, 65, 5, 0, 0, 0, 0),
(35001, 20, 10482, 500, 0, 0, 3),
(35021, 41, 79, 2, 0, 0, 2),
(35023, 41, 19, 2, 0, 0, 2),
(35024, 41, 9, 2, 0, 0, 2),
(35025, 41, 69, 2, 0, 0, 2),
(35027, 41, 84, 2, 0, 0, 2),
(35028, 41, 54, 2, 0, 0, 2),
(35029, 41, 34, 2, 0, 0, 2),
(35030, 41, 4, 2, 0, 0, 2),
(35031, 41, 2, 2, 0, 0, 2);

-- Conditions another tier-2 migration writes too, under the same entry: whichever comes first.
INSERT IGNORE INTO `conditions`
(`condition_entry`, `type`, `value1`, `value2`, `value3`, `value4`, `flags`)
VALUES
(43001, 63, 0, 0, 0, 0, 1),
(822002, 34, 0, 1, 0, 0, 0),
(209001, 34, 1, 0, 0, 0, 0),
(129001, 34, 1, 1, 0, 0, 0),
(807013, 41, 39, 2, 0, 0, 2),
(807003, 41, 49, 2, 0, 0, 2),
(309310, 34, 2, 1, 0, 0, 0);

DELETE FROM `broadcast_text` WHERE `entry` IN (6059751, 6059752, 6059753, 8083051, 8083052, 8083053, 8083054, 8083055, 8085051, 8085052, 8085053, 8085054, 8085055, 8085151, 8085152, 8085153, 8085154, 8085155, 8085156, 8085157, 8085260, 8085261, 8085262, 8085263, 8085264, 8085265, 8085266, 8085267, 8085268, 8085269, 8085351, 8085352, 8085360, 8085361, 8085362, 8085363, 8085364, 8085365, 8085451, 8085452, 8085453, 8085454, 8085455, 8085456, 8085457, 8085458, 8085459, 8085460, 9310751, 9310752, 9310753, 9310754);
INSERT INTO `broadcast_text`
(`entry`, `male_text`, `female_text`, `chat_type`, `sound_id`, `language_id`, `emote_id1`, `emote_id2`, `emote_id3`, `emote_delay1`, `emote_delay2`, `emote_delay3`)
VALUES
(9310751, 'They brought me here in greed, and now they have me locked in absolute terror. This prison will be your frozen tomb.', 'They brought me here in greed, and now they have me locked in absolute terror. This prison will be your frozen tomb.', 4, 0, 0, 0, 0, 0, 0, 0, 0),
(9310752, 'Arc''tiras vocalizes a chilling chime.', 'Arc''tiras vocalizes a chilling chime.', 3, 0, 0, 0, 0, 0, 0, 0, 0),
(9310753, 'Arc''tiras is destabilizing!', 'Arc''tiras is destabilizing!', 3, 0, 0, 0, 0, 0, 0, 0, 0),
(9310754, 'You hear something shatter behind you!', 'You hear something shatter behind you!', 3, 0, 0, 0, 0, 0, 0, 0, 0),
(8085051, 'Come and meet your end.', 'Come and meet your end.', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085052, 'D-Damien, my.. my love.', 'D-Damien, my.. my love.', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085053, 'Your touch defiles me, I am only his!', 'Your touch defiles me, I am only his!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085054, 'I would''ve done anything for your love.', 'I would''ve done anything for your love.', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085055, 'Infidels!', 'Infidels!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085351, 'I was amongst the first, and I will claim vengeance for Gul''dan!', 'I was amongst the first, and I will claim vengeance for Gul''dan!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085352, 'Your will is not your... *cough* ...own...', 'Your will is not your... *cough* ...own...', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085360, 'Feel your blood boil.', 'Feel your blood boil.', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085361, 'Your strength becomes my own!', 'Your strength becomes my own!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085362, 'I will take everything you have!', 'I will take everything you have!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085363, 'You will serve me soon!', 'You will serve me soon!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085364, 'Your own mind shall become your enemy.', 'Your own mind shall become your enemy.', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085365, 'Rise bones of misery and serve your new master!', 'Rise bones of misery and serve your new master!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085260, 'Finally, something to amuse me.', 'Finally, something to amuse me.', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085261, 'Kill them, kill them all!', 'Kill them, kill them all!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085262, 'Death comes from above.', 'Death comes from above.', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085263, 'Grarr sees puny people dance! Dance more for Grarr!', 'Grarr sees puny people dance! Dance more for Grarr!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085264, 'You''re making me angry!', 'You''re making me angry!', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085265, 'Back, stay back!', 'Back, stay back!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085266, 'I will not fail!', 'I will not fail!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085267, 'Grarr starting to feel cold...', 'Grarr starting to feel cold...', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085268, 'Defeated by mongrels...', 'Defeated by mongrels...', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085269, 'Tham, Grarr not feel so good...', 'Tham, Grarr not feel so good...', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8083051, 'Bow before the might of the Legion!', 'Bow before the might of the Legion!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8083052, 'Lord Archimonde, forgive m-me.', 'Lord Archimonde, forgive m-me.', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8083053, 'Perish!', 'Perish!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8083054, 'My will burns yours!', 'My will burns yours!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8083055, 'The flames will eat you all alive!', 'The flames will eat you all alive!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085451, 'What''s this, victims fighting their way to me? How thrilling!', 'What''s this, victims fighting their way to me? How thrilling!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085452, 'The shadow''s veil embraces me!', 'The shadow''s veil embraces me!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085453, 'Now you see me, now you don''t!', 'Now you see me, now you don''t!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085454, 'Think fast, where am I now?', 'Think fast, where am I now?', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085455, 'In pain I find salvation, and so shall you!', 'In pain I find salvation, and so shall you!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085456, 'You should stay quiet for a while!', 'You should stay quiet for a while!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085457, 'My blade craves your blood!', 'My blade craves your blood!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085458, 'The Shadow demands justice!', 'The Shadow demands justice!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085459, 'Rip, RIP, I will rip you apart!', 'Rip, RIP, I will rip you apart!', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085460, 'Another one bites the dust.', 'Another one bites the dust.', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085151, 'I will be a prisoner no longer!', 'I will be a prisoner no longer!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085153, 'Feel the heat of the Burning Blade!', 'Feel the heat of the Burning Blade!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085154, 'I will see you fall! Trk''hsk!', 'I will see you fall! Trk''hsk!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085155, 'Lok''tar Ogar!', 'Lok''tar Ogar!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085156, 'Feel the wrath of the Cruelblade!', 'Feel the wrath of the Cruelblade!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(8085157, 'Lok''tar... *whimper* ...O-Ogar...', 'Lok''tar... *whimper* ...O-Ogar...', 12, 0, 0, 0, 0, 0, 0, 0, 0),
(8085152, 'Behind you!', 'Behind you!', 6, 0, 0, 0, 0, 0, 0, 0, 0),
(6059751, 'Do you hear them?! In the walls... They''re always watching!', 'Do you hear them?! In the walls... They''re always watching!', 0, 0, 0, 0, 0, 0, 0, 0, 0),
(6059752, 'What even are you?! The watchers sent you, you''re going to rip us apart!', 'What even are you?! The watchers sent you, you''re going to rip us apart!', 0, 0, 0, 0, 0, 0, 0, 0, 0),
(6059753, 'There is no leaving, not for any of us, they block our escape...', 'There is no leaving, not for any of us, they block our escape...', 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- Ids an earlier version of this migration wrote: gone now.
DELETE FROM `creature_ai_events` WHERE `id` IN (8085308, 8085309, 8085310, 8085311, 8085312, 8085313, 8085314, 8085315, 8085316, 8085317, 8085318, 8085319, 8085320, 8085321, 8085322, 8085323, 8085324, 8085325);
-- Ids an earlier version of this migration wrote: gone now.
DELETE FROM `creature_ai_scripts` WHERE `id` IN (8085308, 8085309, 8085310, 8085311, 8085312, 8085313, 8085314, 8085315, 8085316, 8085317, 8085318, 8085319, 8085320, 8085321, 8085322, 8085323, 8085324, 8085325);
-- Ids an earlier version of this migration wrote: gone now.
DELETE FROM `generic_scripts` WHERE `id` IN (8085230, 8085231, 8085232, 8085233);
DELETE FROM `creature_ai_events` WHERE `id` IN (6059701, 8083001, 8083002, 8083003, 8083004, 8083005, 8083006, 8083007, 8083008, 8083009, 8083010, 8083011, 8083012, 8083013, 8085001, 8085002, 8085003, 8085004, 8085005, 8085101, 8085102, 8085103, 8085104, 8085105, 8085106, 8085107, 8085108, 8085109, 8085201, 8085202, 8085203, 8085204, 8085205, 8085206, 8085270, 8085271, 8085272, 8085273, 8085274, 8085275, 8085276, 8085277, 8085301, 8085302, 8085303, 8085304, 8085305, 8085306, 8085307, 8085326, 8085327, 8085401, 8085402, 8085403, 8085404, 8085405, 8085406, 8085407, 8085408, 8085409, 8085410, 8085411, 8085412, 8085413, 8085414, 8085415, 8085416, 8085417, 9310701, 9310702, 9310703, 9310704, 9310705, 9310706, 9310707, 9310708, 9310709, 9310710);
INSERT INTO `creature_ai_events`
(`id`, `creature_id`, `condition_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action1_script`, `action2_script`, `action3_script`, `comment`)
VALUES
(9310701, 93107, 0, 11, 0, 100, 1, 0, 0, 0, 0, 9310701, 0, 0, 'Arc''tiras - rooted and not turning, at spawn'),
(9310702, 93107, 0, 21, 0, 100, 0, 0, 0, 0, 0, 9310702, 0, 0, 'Arc''tiras - rooted and not turning, at home again'),
(9310703, 93107, 0, 4, 0, 100, 0, 0, 0, 0, 0, 9310703, 0, 0, 'Arc''tiras - aggro: no melee, the whisper to the group, the vault door shut'),
(9310704, 93107, 0, 0, 0, 100, 129, 3500, 3500, 3500, 3500, 9310704, 0, 0, 'Arc''tiras - Frostbolt'),
(9310705, 93107, 0, 0, 0, 100, 129, 16000, 16000, 16000, 16000, 9310705, 0, 0, 'Arc''tiras - Cause Insanity'),
(9310706, 93107, 0, 2, 0, 100, 0, 59, 0, 0, 0, 9310706, 0, 0, 'Arc''tiras - the chime at 60 %: two Frigid Guardians'),
(9310707, 93107, 0, 2, 0, 100, 0, 34, 0, 0, 0, 9310707, 0, 0, 'Arc''tiras - destabilizing at 35 %: Frost Nova from now on'),
(9310708, 93107, 0, 0, 1, 100, 129, 0, 0, 6500, 6500, 9310708, 0, 0, 'Arc''tiras - Frost Nova, destabilized'),
(9310709, 93107, 0, 7, 0, 100, 0, 0, 0, 0, 0, 9310709, 0, 0, 'Arc''tiras - evading: phase 0, the vault door open if the four are down'),
(9310710, 93107, 0, 6, 0, 100, 0, 0, 0, 0, 0, 9310710, 0, 0, 'Arc''tiras - dead: the obstruction gone, the shards, the door'),
(8085001, 80850, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8085001, 0, 0, 'Black Bride - aggro yell'),
(8085002, 80850, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8085002, 0, 0, 'Black Bride - dying words'),
(8085003, 80850, 0, 0, 0, 100, 37, 16000, 18000, 16000, 18000, 8085003, 0, 0, 'Black Bride - Lich Slap'),
(8085004, 80850, 0, 0, 0, 100, 37, 6000, 6000, 20000, 20000, 8085004, 0, 0, 'Black Bride - Screams of the Past'),
(8085005, 80850, 0, 0, 0, 100, 37, 10000, 10000, 15000, 15000, 8085005, 0, 0, 'Black Bride - Shadow Bolt Volley'),
(8085301, 80853, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8085301, 0, 0, 'Aszosh Grimflame - aggro yell'),
(8085302, 80853, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8085302, 0, 0, 'Aszosh Grimflame - dying words'),
(8085303, 80853, 0, 0, 0, 100, 41, 15000, 15000, 30000, 30000, 8085303, 0, 0, 'Aszosh Grimflame - Corruption on the nearest unit of his threat list'),
(8085304, 80853, 35021, 0, 0, 100, 36, 400, 400, 0, 0, 8085304, 0, 0, 'Aszosh Grimflame - Drain Life at 80 %'),
(8085305, 80853, 807013, 0, 0, 100, 36, 400, 400, 8085304, 0, 8085305, 0, 0, 'Aszosh Grimflame - Drain Life at 40 %'),
(8085306, 80853, 35023, 0, 0, 100, 36, 400, 400, 8085305, 0, 8085306, 0, 0, 'Aszosh Grimflame - Drain Life at 20 %'),
(8085307, 80853, 35020, 0, 0, 100, 37, 400, 400, 400, 400, 8085307, 0, 0, 'Aszosh Grimflame - Mind Blast, 5 % lost since the last'),
(8085326, 80853, 35001, 0, 0, 100, 37, 400, 400, 400, 400, 8085326, 0, 0, 'Aszosh Grimflame - a Risen Lackey, none up'),
(8085327, 80853, 0, 7, 0, 100, 0, 0, 0, 0, 0, 8085327, 0, 0, 'Aszosh Grimflame - evading: his lackeys gone'),
(8085270, 80852, 0, 31, 0, 100, 97, 1, 0, 0, 0, 8085270, 0, 0, 'Tham''Grarr - the aggro pair: Tham says "Finally, something to amuse me."'),
(8085271, 80852, 0, 31, 0, 100, 97, 2, 0, 0, 0, 8085271, 0, 0, 'Tham''Grarr - the aggro pair: Grarr says "Kill them, kill them all!"'),
(8085272, 80852, 0, 31, 0, 100, 97, 3, 0, 0, 0, 8085272, 0, 0, 'Tham''Grarr - Rain of Fire: Tham says "Death comes from above."'),
(8085273, 80852, 0, 31, 0, 100, 97, 4, 0, 0, 0, 8085273, 0, 0, 'Tham''Grarr - Rain of Fire: Grarr says "Grarr sees puny people dance! Dance more for Grarr!"'),
(8085274, 80852, 0, 31, 0, 100, 97, 5, 0, 0, 0, 8085274, 0, 0, 'Tham''Grarr - Knock Away: Tham says "You''re making me angry!"'),
(8085275, 80852, 0, 31, 0, 100, 97, 6, 0, 0, 0, 8085275, 0, 0, 'Tham''Grarr - Knock Away: Grarr says "Back, stay back!"'),
(8085276, 80852, 0, 31, 0, 100, 97, 7, 0, 0, 0, 8085276, 0, 0, 'Tham''Grarr - Ice Block: Tham says "I will not fail!"'),
(8085277, 80852, 0, 31, 0, 100, 97, 8, 0, 0, 0, 8085277, 0, 0, 'Tham''Grarr - Ice Block: Grarr says "Grarr starting to feel cold..."'),
(8085201, 80852, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8085201, 0, 0, 'Tham''Grarr - the aggro pair, the queues'),
(8085202, 80852, 0, 0, 0, 100, 37, 6000, 6000, 18000, 20000, 8085202, 0, 0, 'Tham''Grarr - Rain of Fire'),
(8085203, 80852, 0, 0, 0, 100, 45, 10000, 10000, 10000, 10000, 8085203, 0, 0, 'Tham''Grarr - Fireball at a random player'),
(8085204, 80852, 0, 0, 0, 100, 37, 12000, 14000, 12000, 14000, 8085204, 0, 0, 'Tham''Grarr - Knock Away'),
(8085205, 80852, 35024, 0, 0, 100, 36, 400, 400, 0, 0, 8085205, 0, 0, 'Tham''Grarr - Ice Block once, under 10 %'),
(8085206, 80852, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8085206, 0, 0, 'Tham''Grarr - dead: the two lines, his slot, the door if the four are down'),
(8083001, 80830, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8083001, 0, 0, 'Nazorna - aggro yell'),
(8083002, 80830, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8083002, 0, 0, 'Nazorna - dying words'),
(8083003, 80830, 35025, 0, 0, 100, 36, 400, 400, 0, 0, 8083003, 0, 0, 'Nazorna - Shadow Bolt Volley at 70 %'),
(8083004, 80830, 807003, 0, 0, 100, 36, 400, 400, 8083003, 0, 8083004, 0, 0, 'Nazorna - Shadow Bolt Volley at 50 %'),
(8083005, 80830, 35023, 0, 0, 100, 36, 400, 400, 8083004, 0, 8083005, 0, 0, 'Nazorna - Shadow Bolt Volley at 20 %'),
(8083006, 80830, 35027, 0, 0, 100, 36, 400, 400, 0, 0, 8083006, 0, 0, 'Nazorna - Inferno at 85 %'),
(8083007, 80830, 35025, 0, 0, 100, 36, 400, 400, 8083006, 0, 8083007, 0, 0, 'Nazorna - Inferno at 70 %'),
(8083008, 80830, 35028, 0, 0, 100, 36, 400, 400, 8083007, 0, 8083008, 0, 0, 'Nazorna - Inferno at 55 %'),
(8083009, 80830, 807013, 0, 0, 100, 36, 400, 400, 8083008, 0, 8083009, 0, 0, 'Nazorna - Inferno at 40 %'),
(8083010, 80830, 35029, 0, 0, 100, 36, 400, 400, 8083009, 0, 8083010, 0, 0, 'Nazorna - Inferno at 35 %'),
(8083011, 80830, 35023, 0, 0, 100, 36, 400, 400, 8083010, 0, 8083011, 0, 0, 'Nazorna - Inferno at 20 %'),
(8083012, 80830, 35030, 0, 0, 100, 36, 400, 400, 8083011, 0, 8083012, 0, 0, 'Nazorna - Inferno at 5 %'),
(8083013, 80830, 35031, 0, 0, 100, 36, 400, 400, 0, 0, 8083013, 0, 0, 'Nazorna - Armageddon under 3 %, once'),
(8085401, 80854, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8085401, 0, 0, 'Damian the Ripper - aggro yell, a 2 s gap between his moves'),
(8085402, 80854, 35025, 0, 2, 100, 36, 400, 400, 0, 0, 8085402, 0, 0, 'Damian the Ripper - vanish at 70 %'),
(8085403, 80854, 807013, 0, 2, 100, 36, 400, 400, 8085402, 0, 8085403, 0, 0, 'Damian the Ripper - vanish at 40 %'),
(8085404, 80854, 35024, 0, 2, 100, 36, 400, 400, 8085403, 0, 8085404, 0, 0, 'Damian the Ripper - vanish at 10 %'),
(8085405, 80854, 738, 0, 2, 100, 32, 400, 400, 8085404, 0, 0, 0, 0, 'Damian the Ripper - the vanish finished: its poll, which still takes the queue'),
(8085406, 80854, 0, 0, 0, 100, 128, 800, 800, 8085402, 0, 8085406, 0, 0, 'Damian the Ripper - 0.8 s after the vanish at 70 %: gone from sight, held'),
(8085409, 80854, 0, 0, 0, 100, 136, 3000, 3000, 8085402, 0, 8085409, 0, 0, 'Damian the Ripper - 3 s after the vanish at 70 %: behind a player'),
(8085407, 80854, 0, 0, 0, 100, 128, 800, 800, 8085403, 0, 8085407, 0, 0, 'Damian the Ripper - 0.8 s after the vanish at 40 %: gone from sight, held'),
(8085410, 80854, 0, 0, 0, 100, 136, 3000, 3000, 8085403, 0, 8085410, 0, 0, 'Damian the Ripper - 3 s after the vanish at 40 %: behind a player'),
(8085408, 80854, 0, 0, 0, 100, 128, 800, 800, 8085404, 0, 8085408, 0, 0, 'Damian the Ripper - 0.8 s after the vanish at 10 %: gone from sight, held'),
(8085411, 80854, 0, 0, 0, 100, 136, 3000, 3000, 8085404, 0, 8085411, 0, 0, 'Damian the Ripper - 3 s after the vanish at 10 %: behind a player'),
(8085412, 80854, 35030, 0, 2, 100, 36, 400, 400, 0, 0, 8085412, 0, 0, 'Damian the Ripper - Dark Mending under 5 %, once'),
(8085413, 80854, 0, 0, 2, 100, 45, 15000, 15000, 15000, 15000, 8085413, 0, 0, 'Damian the Ripper - Gouge: a unit of his threat list in reach, then a player who faces him'),
(8085414, 80854, 35017, 0, 2, 100, 37, 10000, 10000, 10000, 10000, 8085414, 0, 0, 'Damian the Ripper - Sinister Strike on his victim within reach'),
(8085415, 80854, 35014, 0, 2, 100, 36, 400, 400, 0, 0, 8085415, 0, 0, 'Damian the Ripper - Madness under 1 %, once'),
(8085416, 80854, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8085416, 0, 0, 'Damian the Ripper - dead: shown, the words, the door'),
(8085417, 80854, 0, 7, 0, 100, 0, 0, 0, 0, 0, 8085417, 0, 0, 'Damian the Ripper - evading: shown again, phase 0, melee (the C++ left him vanished)'),
(8085101, 80851, 0, 4, 0, 100, 0, 0, 0, 0, 0, 8085101, 0, 0, 'Volkan Cruelblade - aggro yell, a 2 s gap between his moves'),
(8085102, 80851, 0, 0, 2, 100, 41, 10000, 10000, 30000, 30000, 8085102, 0, 0, 'Volkan Cruelblade - Blink behind a player who is not his victim'),
(8085103, 80851, 35025, 0, 2, 100, 32, 400, 400, 0, 0, 8085103, 0, 0, 'Volkan Cruelblade - Bloodlust at 70 %'),
(8085104, 80851, 807013, 0, 2, 100, 32, 15000, 15000, 8085103, 0, 8085104, 0, 0, 'Volkan Cruelblade - Bloodlust at 40 %'),
(8085105, 80851, 35024, 0, 2, 100, 32, 15000, 15000, 8085104, 0, 8085105, 0, 0, 'Volkan Cruelblade - Bloodlust at 10 %'),
(8085106, 80851, 0, 0, 2, 100, 33, 15000, 40000, 90000, 120000, 8085106, 0, 0, 'Volkan Cruelblade - Thunderclap'),
(8085107, 80851, 35030, 0, 2, 100, 36, 400, 400, 0, 0, 8085107, 0, 0, 'Volkan Cruelblade - Bladestorm under 5 %: the queue reset, no gap, once'),
(8085108, 80851, 35030, 0, 1, 100, 37, 400, 400, 400, 400, 8085108, 0, 0, 'Volkan Cruelblade - Bladestorm again every 0.4 s'),
(8085109, 80851, 0, 6, 0, 100, 0, 0, 0, 0, 0, 8085109, 0, 0, 'Volkan Cruelblade - dying words'),
(6059701, 60597, 43001, 4, 0, 30, 0, 0, 0, 0, 0, 6059701, 0, 0, 'Maddened Vault Guard - one of three lines in 30 of 100 pulls');

DELETE FROM `creature_ai_scripts` WHERE `id` IN (6059701, 8083001, 8083002, 8083003, 8083004, 8083005, 8083006, 8083007, 8083008, 8083009, 8083010, 8083011, 8083012, 8083013, 8085001, 8085002, 8085003, 8085004, 8085005, 8085101, 8085102, 8085103, 8085104, 8085105, 8085106, 8085107, 8085108, 8085109, 8085201, 8085202, 8085203, 8085204, 8085205, 8085206, 8085270, 8085271, 8085272, 8085273, 8085274, 8085275, 8085276, 8085277, 8085301, 8085302, 8085303, 8085304, 8085305, 8085306, 8085307, 8085326, 8085327, 8085401, 8085402, 8085403, 8085404, 8085406, 8085407, 8085408, 8085409, 8085410, 8085411, 8085412, 8085413, 8085414, 8085415, 8085416, 8085417, 9310701, 9310702, 9310703, 9310704, 9310705, 9310706, 9310707, 9310708, 9310709, 9310710);
INSERT INTO `creature_ai_scripts`
(`id`, `delay`, `priority`, `command`, `datalong`, `datalong2`, `datalong3`, `datalong4`, `target_param1`, `target_param2`, `target_type`, `data_flags`, `dataint`, `dataint2`, `dataint3`, `dataint4`, `x`, `y`, `z`, `o`, `condition_id`, `comments`)
VALUES
(9310701, 0, 0, 74, 17507, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - rooted'),
(9310701, 0, 1, 95, 1, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - can''t rotate'),
(9310702, 0, 0, 74, 17507, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - rooted'),
(9310702, 0, 1, 95, 1, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - can''t rotate'),
(9310703, 0, 0, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - no melee'),
(9310703, 0, 1, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - no combat movement'),
(9310703, 0, 2, 90, 9310730, 0, 0, 0, 0, 0, 0, 2, 100, 0, 0, 0, 0, 0, 0, 0, 35040, 'Arc''tiras - the whisper, to the aggressor''s group'),
(9310703, 0, 3, 80, 1, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Arc''tiras - the vault door shuts (instance_stormwind_vaults.cpp:82-87)'),
(9310704, 0, 0, 15, 17503, 514, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - Frostbolt'),
(9310705, 0, 0, 15, 12888, 514, 0, 0, 0, 0, 5, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - Cause Insanity'),
(9310706, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 9310752, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - the chime'),
(9310706, 0, 1, 10, 60612, 2000, 0, 0, 0, 0, 0, 0, 589824, 9310731, -1, 4, 5, 0, 0, 0, 0, 'Arc''tiras - a Frigid Guardian (1 of 2)'),
(9310706, 0, 2, 10, 60612, 2000, 0, 0, 0, 0, 0, 0, 589824, 9310731, -1, 4, 5, 0, 0, 0, 0, 'Arc''tiras - a Frigid Guardian (2 of 2)'),
(9310707, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 9310753, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - destabilizing'),
(9310707, 0, 1, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - destabilized (phase 1)'),
(9310708, 0, 0, 15, 30094, 2, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - Frost Nova'),
(9310709, 0, 0, 44, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - phase 0'),
(9310709, 0, 1, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035004, 'Arc''tiras - evading after the four died: the vault door opens (inst:157-167)'),
(9310710, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 9310754, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - the shatter'),
(9310710, 0, 1, 81, 5001265, 604800, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - the obstruction gone for a week, its respawn time saved (arc:135-142)'),
(9310710, 0, 2, 81, 5001289, 604800, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - the obstruction decoration gone for a week, its respawn time saved (arc:135-142)'),
(9310710, 0, 3, 76, 2010867, 86400, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -46.262, 179.477, -40.0506, 4.72486, 0, 'Arc''tiras - the shards'),
(9310710, 0, 4, 37, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Arc''tiras dead - 0 = 1, saved: the door open after a reload too (inst:185-189)'),
(9310710, 0, 5, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Arc''tiras dead - the vault door opens (inst:185-189, 200-205)'),
(8085001, 0, 0, 102, 1, 2000, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - a 2 s gap between her spells'),
(8085001, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085051, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - "Come and meet your end."'),
(8085002, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 8085052, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - "D-Damien, my.. my love."'),
(8085002, 0, 1, 37, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Black Bride dead - slot 2 = 1, saved (inst:173-175)'),
(8085002, 0, 2, 37, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Black Bride dead - the four are down: 0 = 1 (inst:194-197)'),
(8085002, 0, 3, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Black Bride dead - the four are down: the vault door opens (inst:194-196, 200-205)'),
(8085003, 0, 0, 15, 28873, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - Lich Slap'),
(8085003, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085053, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - "Your touch defiles me, I am only his!"'),
(8085004, 0, 0, 15, 7074, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - Screams of the Past'),
(8085004, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085054, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - "I would''ve done anything for your love."'),
(8085005, 0, 0, 15, 17228, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - Shadow Bolt Volley'),
(8085005, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085055, 0, 0, 0, 0, 0, 0, 0, 0, 'Black Bride - "Infidels!"'),
(8085301, 0, 0, 102, 1, 0, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - no gap between his spells, one per update'),
(8085301, 0, 1, 104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - his health now: the first Mind Blast is 5 % below it'),
(8085301, 0, 2, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085351, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "I was amongst the first, and I will claim vengeance for Gul''dan!"'),
(8085302, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 8085352, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Your will is not your... *cough* ...own..."'),
(8085302, 0, 1, 37, 4, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Aszosh Grimflame dead - slot 4 = 1, saved (inst:179-181)'),
(8085302, 0, 2, 37, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Aszosh Grimflame dead - the four are down: 0 = 1 (inst:194-197)'),
(8085302, 0, 3, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Aszosh Grimflame dead - the four are down: the vault door opens (inst:194-196, 200-205)'),
(8085303, 0, 0, 15, 18656, 0, 0, 0, 40, 4, 30, 24, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Corruption'),
(8085303, 0, 1, 39, 8085330, 0, 0, 0, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Feel your blood boil." at even odds'),
(8085304, 0, 0, 15, 11700, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Drain Life'),
(8085304, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085361, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - the Drain Life yell at 80 %'),
(8085305, 0, 0, 15, 11700, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Drain Life'),
(8085305, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085362, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - the Drain Life yell at 40 %'),
(8085306, 0, 0, 15, 11700, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Drain Life'),
(8085306, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085363, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - the Drain Life yell at 20 %'),
(8085307, 0, 0, 15, 10947, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Mind Blast'),
(8085307, 0, 1, 104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - his health now, the next 5 % from here'),
(8085307, 0, 2, 39, 8085331, 0, 0, 0, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Your own mind shall become your enemy." at even odds'),
(8085326, 0, 0, 15, 17618, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - Risen Lackey'),
(8085326, 0, 1, 39, 8085332, 0, 0, 0, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - the lackey line at even odds'),
(8085327, 0, 0, 68, 8085333, 2, 10482, 500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - every Risen Lackey within 500 yd gone'),
(8085270, 0, 0, 0, 7, 93109, 0, 0, 0, 0, 0, 0, 8085260, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Tham: "Finally, something to amuse me."'),
(8085271, 0, 0, 0, 6, 93110, 0, 0, 0, 0, 0, 0, 8085261, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Grarr: "Kill them, kill them all!"'),
(8085272, 0, 0, 0, 7, 93109, 0, 0, 0, 0, 0, 0, 8085262, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Tham: "Death comes from above."'),
(8085273, 0, 0, 0, 6, 93110, 0, 0, 0, 0, 0, 0, 8085263, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Grarr: "Grarr sees puny people dance! Dance more for Grarr!"'),
(8085274, 0, 0, 0, 7, 93109, 0, 0, 0, 0, 0, 0, 8085264, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Tham: "You''re making me angry!"'),
(8085275, 0, 0, 0, 6, 93110, 0, 0, 0, 0, 0, 0, 8085265, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Grarr: "Back, stay back!"'),
(8085276, 0, 0, 0, 6, 93109, 0, 0, 0, 0, 0, 0, 8085266, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Tham: "I will not fail!"'),
(8085277, 0, 0, 0, 7, 93110, 0, 0, 0, 0, 0, 0, 8085267, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Grarr: "Grarr starting to feel cold..."'),
(8085201, 0, 0, 102, 1, 4000, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - 4 s between his spells'),
(8085201, 0, 1, 102, 2, 1250, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - 1.25 s between his lines'),
(8085201, 0, 2, 85, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - the aggro pair: Tham''s line queued'),
(8085201, 0, 3, 85, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - the aggro pair: Grarr''s line queued'),
(8085202, 0, 0, 15, 19717, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Rain of Fire'),
(8085202, 0, 1, 85, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Rain of Fire: Tham''s line queued'),
(8085202, 0, 2, 85, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Rain of Fire: Grarr''s line queued'),
(8085203, 0, 0, 15, 25306, 0, 0, 0, 30, 1, 30, 24, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Fireball'),
(8085204, 0, 0, 15, 18670, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Knock Away'),
(8085204, 0, 1, 85, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Knock Away: Tham''s line queued'),
(8085204, 0, 2, 85, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Knock Away: Grarr''s line queued'),
(8085205, 0, 0, 15, 11958, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Ice Block'),
(8085205, 0, 1, 85, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Ice Block: Tham''s line queued'),
(8085205, 0, 2, 85, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Ice Block: Grarr''s line queued'),
(8085206, 0, 0, 0, 7, 93109, 0, 0, 0, 0, 0, 0, 8085268, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Tham: "Defeated by mongrels..." (tg:40)'),
(8085206, 0, 1, 0, 7, 93110, 0, 0, 0, 0, 0, 0, 8085269, 0, 0, 0, 0, 0, 0, 0, 0, 'Tham''Grarr - Grarr: "Tham, Grarr not feel so good..." (tg:41)'),
(8085206, 0, 2, 37, 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Tham''Grarr dead - slot 3 = 1, saved (inst:176-178)'),
(8085206, 0, 3, 37, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Tham''Grarr dead - the four are down: 0 = 1 (inst:194-197)'),
(8085206, 0, 4, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Tham''Grarr dead - the four are down: the vault door opens (inst:194-196, 200-205)'),
(8083001, 0, 0, 102, 1, 2000, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - a 2 s gap between her spells'),
(8083001, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083051, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "Bow before the might of the Legion!"'),
(8083002, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 8083052, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "Lord Archimonde, forgive m-me."'),
(8083003, 0, 0, 15, 15245, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Shadow Bolt Volley'),
(8083003, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083053, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "Perish!"'),
(8083004, 0, 0, 15, 15245, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Shadow Bolt Volley'),
(8083004, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083053, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "Perish!"'),
(8083005, 0, 0, 15, 15245, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Shadow Bolt Volley'),
(8083005, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083053, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "Perish!"'),
(8083006, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083006, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083007, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083007, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083008, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083008, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083009, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083009, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083010, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083010, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083011, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083011, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083012, 0, 0, 15, 19695, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Inferno'),
(8083012, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083054, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "My will burns yours!"'),
(8083013, 0, 0, 15, 20478, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - Armageddon'),
(8083013, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8083055, 0, 0, 0, 0, 0, 0, 0, 0, 'Nazorna - "The flames will eat you all alive!"'),
(8085401, 0, 0, 102, 1, 2000, 400, 400, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - a 2 s gap between his moves'),
(8085401, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085451, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - aggro yell'),
(8085402, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085452, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - the vanish yell at 70 %'),
(8085402, 0, 1, 15, 24222, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Vanish'),
(8085402, 0, 2, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - vanished (phase 1)'),
(8085402, 0, 3, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - no melee while vanished'),
(8085403, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085453, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - the vanish yell at 40 %'),
(8085403, 0, 1, 15, 24222, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Vanish'),
(8085403, 0, 2, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - vanished (phase 1)'),
(8085403, 0, 3, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - no melee while vanished'),
(8085404, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085454, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - the vanish yell at 10 %'),
(8085404, 0, 1, 15, 24222, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Vanish'),
(8085404, 0, 2, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - vanished (phase 1)'),
(8085404, 0, 3, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - no melee while vanished'),
(8085406, 0, 0, 103, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - hidden and held'),
(8085409, 0, 0, 39, 8085430, 0, 0, 0, 80, 1, 30, 24, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - back behind a player of his pick within 80 yd'),
(8085407, 0, 0, 103, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - hidden and held'),
(8085410, 0, 0, 39, 8085430, 0, 0, 0, 80, 1, 30, 24, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - back behind a player of his pick within 80 yd'),
(8085408, 0, 0, 103, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - hidden and held'),
(8085411, 0, 0, 39, 8085430, 0, 0, 0, 80, 1, 30, 24, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - back behind a player of his pick within 80 yd'),
(8085412, 0, 0, 15, 16588, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Dark Mending'),
(8085412, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085455, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Dark Mending yell'),
(8085413, 0, 0, 44, 0, 1, 0, 0, 5, 4, 30, 24, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - the Gouge gate: a unit of his threat list within 5 yd, else the event asks again (dam:285, D2)'),
(8085413, 0, 1, 15, 11286, 2, 0, 0, 5, 1, 30, 24, 0, 0, 0, 0, 0, 0, 0, 0, 35016, 'Damian the Ripper - Gouge'),
(8085413, 0, 2, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085456, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Gouge yell'),
(8085414, 0, 0, 15, 11294, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Sinister Strike'),
(8085414, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085457, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Sinister Strike yell'),
(8085415, 0, 0, 48, 100, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Madness: his victim, all of it'),
(8085415, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085458, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Madness yell'),
(8085416, 0, 0, 103, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - shown again'),
(8085416, 0, 1, 0, 12, 0, 0, 0, 0, 0, 0, 0, 8085459, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - dying words'),
(8085416, 0, 2, 37, 5, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43001, 'Damian the Ripper dead - slot 5 = 1, saved (inst:182-184)'),
(8085416, 0, 3, 37, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Damian the Ripper dead - the four are down: 0 = 1 (inst:194-197)'),
(8085416, 0, 4, 80, 0, 0, 0, 0, 5001499, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10035005, 'Damian the Ripper dead - the four are down: the vault door opens (inst:194-196, 200-205)'),
(8085417, 0, 0, 103, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - shown again'),
(8085417, 0, 1, 44, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - phase 0'),
(8085417, 0, 2, 42, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - melee again'),
(8085101, 0, 0, 102, 1, 2000, 400, 2000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - a 2 s gap between his moves'),
(8085101, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085151, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - aggro yell'),
(8085102, 0, 0, 5, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - his casts stopped'),
(8085102, 0, 1, 39, 8085130, 0, 0, 0, 40, 3, 30, 24, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - blinks behind a player within 40 yd, not his victim'),
(8085103, 0, 0, 15, 23951, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bloodlust'),
(8085103, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085153, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - the Bloodlust yell at 70 %'),
(8085104, 0, 0, 15, 23951, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bloodlust'),
(8085104, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085154, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - the Bloodlust yell at 40 %'),
(8085105, 0, 0, 15, 23951, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bloodlust'),
(8085105, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085155, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - the Bloodlust yell at 10 %'),
(8085106, 0, 0, 15, 23931, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Thunderclap'),
(8085107, 0, 0, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - bladestorm (phase 1): the other moves wait'),
(8085107, 0, 1, 102, 1, 0, 400, 2000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - no gap between his casts'),
(8085107, 0, 2, 0, 6, 0, 0, 0, 0, 0, 0, 0, 8085156, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bladestorm yell'),
(8085107, 0, 3, 15, 9632, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bladestorm'),
(8085108, 0, 0, 15, 9632, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Bladestorm'),
(8085109, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 8085157, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - dying words'),
(6059701, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6059751, 6059752, 6059753, 0, 0, 0, 0, 0, 0, 'Maddened Vault Guard - one of its three lines');

DELETE FROM `generic_scripts` WHERE `id` IN (8085130, 8085330, 8085331, 8085332, 8085333, 8085430, 8085431, 8085432, 9310600, 9310601, 9310610, 9310611, 9310612, 9310613, 9310614, 9310620, 9310621, 9310622, 9310623, 9310624, 9310630, 9310631, 9310632, 9310633, 9310634, 9310640, 9310641, 9310642, 9310643, 9310644, 9310651, 9310652, 9310653, 9310654, 9310730, 9310731);
INSERT INTO `generic_scripts`
(`id`, `delay`, `priority`, `command`, `datalong`, `datalong2`, `datalong3`, `datalong4`, `target_param1`, `target_param2`, `target_type`, `data_flags`, `dataint`, `dataint2`, `dataint3`, `dataint4`, `x`, `y`, `z`, `o`, `condition_id`, `comments`)
VALUES
(9310730, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 18, 9310751, 0, 0, 0, 0, 0, 0, 0, 0, 'Arc''tiras - the aggro whisper'),
(9310731, 0, 0, 49, 1, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Frigid Guardian - SetInCombatWithZone'),
(8085330, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 16, 8085360, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Feel your blood boil."'),
(8085331, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 16, 8085364, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Your own mind shall become your enemy."'),
(8085332, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 16, 8085365, 0, 0, 0, 0, 0, 0, 0, 0, 'Aszosh Grimflame - "Rise bones of misery and serve your new master!"'),
(8085333, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Risen Lackey - gone, Aszosh evading'),
(8085430, 0, 0, 6, 0, 14, 6, 0, 0, 0, 0, 16, 0, 0, 0, 0, 2.5, 0, 0, 3.14159, 0, 'Damian the Ripper - 2.5 yd behind the player'),
(8085430, 0, 1, 29, 6, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, -100, 0, 0, 0, 0, 'Damian the Ripper - every threat gone'),
(8085430, 0, 2, 103, 1, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - seen again'),
(8085430, 0, 3, 44, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - phase 0'),
(8085430, 0, 4, 42, 1, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - melee again'),
(8085430, 0, 5, 26, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - on that player'),
(8085430, 0, 6, 75, 300, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - 300 threat on that player'),
(8085430, 0, 7, 39, 8085431, 0, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35018, 'Damian the Ripper - the Backstab at a player at 40 % or under: all his health'),
(8085430, 0, 8, 39, 8085432, 0, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35019, 'Damian the Ripper - the Backstab at a healthier one: half of it'),
(8085431, 0, 0, 15, 46320, 0, 1, 100, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Backstab, the player''s whole health'),
(8085431, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 16, 8085460, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Backstab yell'),
(8085432, 0, 0, 15, 46320, 0, 1, 50, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Damian the Ripper - Backstab, half the player''s health'),
(8085130, 0, 0, 15, 7141, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - Blink visual'),
(8085130, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 16, 8085152, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - "Behind you!"'),
(8085130, 0, 2, 6, 0, 14, 6, 0, 0, 0, 0, 16, 0, 0, 0, 0, 2.5, 0, 0, 3.14159, 0, 'Volkan Cruelblade - 2.5 yd behind the player'),
(8085130, 0, 3, 29, 6, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, -100, 0, 0, 0, 0, 'Volkan Cruelblade - every threat gone'),
(8085130, 0, 4, 26, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - on that player'),
(8085130, 0, 5, 75, 300, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Volkan Cruelblade - 300 threat on that player'),
(9310600, 0, 0, 105, 300, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Rat trap - the first tick in 0.3 s'),
(9310601, 0, 0, 39, 9310610, 0, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 0, 0, 0, 209001, 'Rat trap - armed'),
(9310601, 0, 1, 39, 9310620, 0, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 0, 0, 0, 129001, 'Rat trap - sprung'),
(9310601, 0, 2, 39, 9310630, 0, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 0, 0, 0, 1112, 'Rat trap - rats out'),
(9310610, 0, 0, 16, 8740, 9, 0, 0, 5, 0, 23, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - the music for the player on it'),
(9310610, 0, 1, 6, 0, 14, 1, 1, 5, 0, 23, 18, 0, 0, 0, 0, 0, 0, 0, 0, 35013, 'Rat trap - the player onto the trap'),
(9310610, 0, 2, 80, 1, 0, 0, 0, 5000697, 0, 12, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - the first portcullis shuts'),
(9310610, 0, 3, 80, 1, 0, 0, 0, 5000698, 0, 12, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - the second portcullis shuts'),
(9310610, 0, 4, 37, 1, 1, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - sprung (1 = 1)'),
(9310610, 0, 5, 105, 1000, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - the next tick in 1 s'),
(9310610, 0, 6, 105, 300, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35009, 'Rat trap - nobody on it: the next tick in 0.3 s'),
(9310620, 0, 0, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 1 of 15 for the player on it'),
(9310620, 0, 1, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 2 of 15 for the player on it'),
(9310620, 0, 2, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 3 of 15 for the player on it'),
(9310620, 0, 3, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 4 of 15 for the player on it'),
(9310620, 0, 4, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 5 of 15 for the player on it'),
(9310620, 0, 5, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 6 of 15 for the player on it'),
(9310620, 0, 6, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 7 of 15 for the player on it'),
(9310620, 0, 7, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 8 of 15 for the player on it'),
(9310620, 0, 8, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 9 of 15 for the player on it'),
(9310620, 0, 9, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 10 of 15 for the player on it'),
(9310620, 0, 10, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 11 of 15 for the player on it'),
(9310620, 0, 11, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 12 of 15 for the player on it'),
(9310620, 0, 12, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 13 of 15 for the player on it'),
(9310620, 0, 13, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 14 of 15 for the player on it'),
(9310620, 0, 14, 39, 9310640, 0, 0, 0, 5, 0, 23, 16, 100, 0, 0, 0, 0, 0, 0, 0, 35008, 'Rat trap - rat 15 of 15 for the player on it'),
(9310620, 0, 15, 37, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Rat trap - rats out (1 = 2)'),
(9310620, 0, 16, 105, 1000, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Rat trap - the next tick in 1 s'),
(9310630, 0, 0, 80, 0, 0, 0, 0, 5000697, 0, 12, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35011, 'Rat trap - the first portcullis opens'),
(9310630, 0, 1, 80, 0, 0, 0, 0, 5000698, 0, 12, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35011, 'Rat trap - the second portcullis opens'),
(9310630, 0, 2, 37, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 35011, 'Rat trap - armed again (1 = 0)'),
(9310630, 0, 3, 105, 3600000, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35011, 'Rat trap - armed again in an hour'),
(9310630, 0, 4, 105, 1000, 9310601, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 35012, 'Rat trap - a rat or a player still about: the next tick in 1 s'),
(9310640, 0, 0, 39, 9310651, 9310652, 9310653, 9310654, 0, 0, 0, 16, 25, 25, 25, 25, 0, 0, 0, 0, 0, 'Rat trap - a rat 1 to 4 yd off in x'),
(9310651, 0, 0, 39, 9310611, 9310612, 9310613, 9310614, 0, 0, 0, 16, 25, 25, 25, 25, 0, 0, 0, 0, 0, 'Rat trap - a rat 1 yd off in x, 1 to 4 yd in y'),
(9310611, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 1, 1, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 1 yd off in x, 1 in y'),
(9310612, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 1, 2, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 1 yd off in x, 2 in y'),
(9310613, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 1, 3, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 1 yd off in x, 3 in y'),
(9310614, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 1, 4, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 1 yd off in x, 4 in y'),
(9310652, 0, 0, 39, 9310621, 9310622, 9310623, 9310624, 0, 0, 0, 16, 25, 25, 25, 25, 0, 0, 0, 0, 0, 'Rat trap - a rat 2 yd off in x, 1 to 4 yd in y'),
(9310621, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 2, 1, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 2 yd off in x, 1 in y'),
(9310622, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 2, 2, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 2 yd off in x, 2 in y'),
(9310623, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 2, 3, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 2 yd off in x, 3 in y'),
(9310624, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 2, 4, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 2 yd off in x, 4 in y'),
(9310653, 0, 0, 39, 9310631, 9310632, 9310633, 9310634, 0, 0, 0, 16, 25, 25, 25, 25, 0, 0, 0, 0, 0, 'Rat trap - a rat 3 yd off in x, 1 to 4 yd in y'),
(9310631, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 3, 1, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 3 yd off in x, 1 in y'),
(9310632, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 3, 2, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 3 yd off in x, 2 in y'),
(9310633, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 3, 3, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 3 yd off in x, 3 in y'),
(9310634, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 3, 4, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 3 yd off in x, 4 in y'),
(9310654, 0, 0, 39, 9310641, 9310642, 9310643, 9310644, 0, 0, 0, 16, 25, 25, 25, 25, 0, 0, 0, 0, 0, 'Rat trap - a rat 4 yd off in x, 1 to 4 yd in y'),
(9310641, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 4, 1, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 4 yd off in x, 1 in y'),
(9310642, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 4, 2, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 4 yd off in x, 2 in y'),
(9310643, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 4, 3, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 4 yd off in x, 3 in y'),
(9310644, 0, 0, 10, 93106, 350000, 0, 0, 0, 0, 0, 17, 262144, 0, 6, 2, 4, 4, 0, 0, 0, 'Rat trap - a Hungry Vault Rat 4 yd off in x, 4 in y');

DELETE FROM `creature_template` WHERE `entry` = 93109;
INSERT INTO `creature_template`
(`entry`, `name`, `subname`, `display_id1`, `level_min`, `level_max`, `health_min`, `health_max`, `faction`, `speed_walk`, `speed_run`, `scale`, `unit_class`, `unit_flags`, `type`, `inhabit_type`, `regeneration`, `flags_extra`, `ai_name`, `script_name`)
VALUES
(93109, 'Tham', 'trt B284', 18184, 62, 62, 37069, 37069, 1374, 2, 1.14286, 1.5, 1, 0, 7, 3, 3, 0, '', '');

DELETE FROM `creature_template` WHERE `entry` = 93110;
INSERT INTO `creature_template`
(`entry`, `name`, `subname`, `display_id1`, `level_min`, `level_max`, `health_min`, `health_max`, `faction`, `speed_walk`, `speed_run`, `scale`, `unit_class`, `unit_flags`, `type`, `inhabit_type`, `regeneration`, `flags_extra`, `ai_name`, `script_name`)
VALUES
(93110, 'Grarr', 'trt B284', 18184, 62, 62, 37069, 37069, 1374, 2, 1.14286, 1.5, 1, 0, 7, 3, 3, 0, '', '');

UPDATE `spell_template` SET `customFlags` = 32 WHERE `entry` = 46320;
-- A gameobject's state as it spawns (AC3; the table from ac3_gameobject_spawn_state_whole.sql).
DELETE FROM `gameobject_spawn_state` WHERE `guid` = 5000746 AND `ord` = 0;
DELETE FROM `gameobject_spawn_state` WHERE `guid` = 5001499 AND `ord` = 0;
INSERT INTO `gameobject_spawn_state`
(`guid`, `ord`, `condition_id`, `state`, `flags_set`, `flags_clear`, `despawn`, `script_id`, `comment`)
VALUES
(5000746, 0, 43001, -1, 0, 0, 0, 9310600, 'Rat trap: its own timer starts as it spawns'),
(5001499, 0, 10035004, 0, 0, 0, 0, 0, 'Vault Door: open as it spawns once slot 0 is 1, after a reload too (inst:123-134)');

-- The generic store's slots (AC7; the table from ac7_instance_data_slot.sql).
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 0;
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 1;
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 2;
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 3;
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 4;
DELETE FROM `instance_data_slot` WHERE `map` = 35 AND `slot` = 5;
INSERT INTO `instance_data_slot`
(`map`, `slot`, `flags`, `name`)
VALUES
(35, 0, 0, 'vault_door_open (1 once the four or Arc''tiras died, saved: C++ type 0)'),
(35, 1, 4, 'rat_trap_step (0 armed, 1 sprung, 2 rats out)'),
(35, 2, 0, 'bride_dead (saved: C++ type 2)'),
(35, 3, 0, 'thamgrarr_dead (saved: C++ type 3)'),
(35, 4, 0, 'aszosh_dead (saved: C++ type 4)'),
(35, 5, 0, 'damian_dead (saved: C++ type 5)');

