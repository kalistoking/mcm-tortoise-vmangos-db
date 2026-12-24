-- target: world
-- migration: 20261224080000_world
-- generated: 2026-12-24T08:00:00Z
-- files: tortoise_summon_attack_params.sql, tortoise_map_event_first_check.sql, tortoise_lab_rows.sql, tortoise_summon_positions.sql, tortoise_escort_group_loss.sql
-- ==============================================
-- A summon step with SF_SUMMONCREATURE_ATTACK_TARGET_PARAMS (dataint 0x200) picks the unit the summon attacks (dataint3)
-- with the step's target_param1 and target_param2. The conversion emptied them, as the step's own target type takes none.
-- Nerubian Overseer: the Nerubling attacks the nearest unit of the threat list within 30 yd (without the range it picks
-- nobody). Ysondre: the Demented Druid Spirit attacks a random player that is not a GM. The values are Tortoise's.
UPDATE `creature_ai_scripts` SET `target_param1` = 30, `target_param2` = 4
WHERE `id` = 5502021 AND `command` = 10 AND `datalong` = 51539 AND (`dataint` & 512) <> 0;

UPDATE `creature_ai_scripts` SET `target_param1` = 512
WHERE `id` = 5503506 AND `command` = 10 AND `datalong` = 15260 AND (`dataint` & 512) <> 0;

-- A scripted map event that reads its failure conditions every N seconds (datalong3) and names no first check
-- (datalong4 bits 18 to 27) makes its first check after N seconds in Tortoise and after 1 second here. The first check
-- is written into the row, so both do the same.
UPDATE `generic_scripts` SET `datalong4` = `datalong4` | (`datalong3` << 18)
WHERE `id` = 1150010 AND `command` = 61 AND `datalong3` = 5 AND (`datalong4` & 268173312) = 0;

UPDATE `quest_start_scripts` SET `datalong4` = `datalong4` | (`datalong3` << 18)
WHERE `id` = 2742 AND `command` = 61 AND `datalong3` = 5 AND (`datalong4` & 268173312) = 0;
-- ==============================================
-- FILE: tortoise_lab_rows.sql
-- ==============================================
-- Trial rows of the script engine came into the world with the conversion. Tortoise has none of them: entering the
-- Deadmines gave Power Word: Fortitude, Mark of the Wild and Arcane Intellect, the Kobold Tunneler of Northshire rooted
-- itself on aggro, and the Deadmines' door lever was gone once Rhahk'Zor was dead.
DELETE FROM `areatrigger_generic_script` WHERE `trigger_id` = 3746 AND `script_id` = 3746;
DELETE FROM `generic_scripts` WHERE `id` = 3746 AND `comments` LIKE 'Deadmines entrance - AC8 prototype:%';
DELETE FROM `map_player_script` WHERE `map_id` = 36 AND `script_id` IN (3690001, 3690002);
DELETE FROM `generic_scripts` WHERE `id` IN (3690001, 3690002) AND `comments` LIKE 'Deadmines % - AC9 prototype:%';
DELETE FROM `generic_scripts` WHERE `id` = 3053301 AND `comments` LIKE 'Factory Door - AC3 whole:%';
DELETE FROM `gameobject_spawn_state` WHERE `guid` = 26188 AND `ord` = 0 AND `comment` LIKE 'Door Lever: not there once%';
DELETE FROM `creature_ai_events` WHERE `id` = 47502 AND `creature_id` = 475 AND `comment` LIKE 'Kobold Tunneler - AC1 whole:%';
DELETE FROM `creature_ai_scripts` WHERE `id` = 47502 AND `command` IN (74, 95) AND `comments` LIKE 'Kobold Tunneler - %';
-- ==============================================
-- FILE: tortoise_summon_positions.sql
-- ==============================================
-- A trial of another position type rewrote these summons from position 1 (x, y, z added to the target's) to 5 (x yards
-- from the source): Lethon's Spirit Shade and the Dark Reaver's spirits appeared at the boss instead of at the player,
-- and the Mirage Raceway and Ostarius summons missed their markers. Position 1 as in Tortoise.
UPDATE `creature_ai_scripts` SET `dataint` = (`dataint` & ~16711680) | 65536
WHERE `command` = 10 AND ((`dataint` >> 16) & 255) = 5
AND ((`id` = 5503466 AND `datalong` = 81266) OR (`id` = 5503467 AND `datalong` = 80937) OR (`id` = 5503520 AND `datalong` = 15261));

UPDATE `generic_scripts` SET `dataint` = (`dataint` & ~16711680) | 65536
WHERE `command` = 10 AND ((`dataint` >> 16) & 255) = 5
AND ((`id` = 5502915 AND `datalong` = 50513) OR (`id` = 5502916 AND `datalong` = 5502905) OR (`id` = 5503801 AND `datalong` = 80938));
-- ==============================================
-- FILE: tortoise_escort_group_loss.sql
-- ==============================================
-- Daphne Stilwell's escort (quest 1651) is lost when the whole group of the starter is dead, away or off the quest
-- (condition 5400001), as Tortoise's escort does, not when the starter alone dies.
UPDATE `conditions` SET `value3` = 5400001
WHERE `condition_entry` = 5400003 AND `type` = -1 AND `value1` = 999 AND `value2` = 1000 AND `value3` = 230126 AND `value4` = 0 AND `flags` = 0;
