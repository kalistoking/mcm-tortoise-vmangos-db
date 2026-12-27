-- target: world
-- migration: 20261227100000_world
-- Two rows of 20261227090000 did not load.

-- Solnius: 56517 applies no aura, so a dispelled 56516 leaves nothing behind.
DELETE FROM `aura_event_script` WHERE `spell_id` = 56516 AND `script_id` = 9322005;
DELETE FROM `generic_scripts` WHERE `id` = 9322005;

-- Blackrock Conjurer: an AI event takes no delayed script, so the Curse of Weakness waits its 2 s in a generic script.
DELETE FROM `generic_scripts` WHERE `id` = 6217702;
INSERT INTO `generic_scripts` (`id`, `delay`, `priority`, `command`, `datalong`, `condition_id`, `comments`) VALUES
(6217702, 2, 0, 15, 12493, 0, 'Blackrock Conjurer - Cast Curse of Weakness');
UPDATE `creature_ai_scripts` SET `delay` = 0, `command` = 39, `datalong` = 6217702, `dataint` = 100, `comments` = 'Blackrock Conjurer - Curse of Weakness 2 s after the pull' WHERE `id` = 6217702 AND `command` = 15 AND `datalong` = 12493;
