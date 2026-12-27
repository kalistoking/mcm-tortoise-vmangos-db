-- World data brought back to Tortoise. Idempotent; restart the world server after it.

-- Solnius: the fifth dispelled aura (56516) adds 56517 on map 807, as the other four do.
INSERT INTO `generic_scripts` (`id`, `delay`, `priority`, `command`, `datalong`, `data_flags`, `condition_id`, `comments`)
SELECT 9322005, 0, 0, 74, 56517, 4, 9322011, 'Solnius aura 56516 dispelled - adds 56517 on map 807 unless the unit has it' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `generic_scripts` WHERE `id` = 9322005);
INSERT INTO `aura_event_script` (`spell_id`, `eff_index`, `event`, `script_id`, `comment`)
SELECT 56516, 0, 4, 9322005, 'Solnius aura 56516 dispelled: adds 56517 on map 807 (spell_hateforge_dispel_counterpart)' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `aura_event_script` WHERE `spell_id` = 56516 AND `eff_index` = 0 AND `event` = 4);

-- Blackrock Conjurer: Curse of Weakness 2 s after the pull, not in the same instant as the summon.
UPDATE `creature_ai_scripts` SET `delay` = 2 WHERE `id` = 6217702 AND `command` = 15 AND `datalong` = 12493 AND `delay` = 0;

-- Time Rifts keep npc flag 16.
UPDATE `creature_template` SET `npc_flags` = `npc_flags` | 16 WHERE `entry` IN (81048, 81049, 81051, 81267, 91001);

-- Wetlands Crocolisk guid 10740: a waypoint spawn with no path stands still.
UPDATE `creature` SET `movement_type` = 0, `wander_distance` = 0 WHERE `guid` = 10740 AND `id` = 1400 AND `movement_type` = 1;

-- Script 850204: the source despawns 1 s after the start.
UPDATE `generic_scripts` SET `delay` = 1 WHERE `id` = 850204 AND `command` = 18 AND `delay` = 0;
