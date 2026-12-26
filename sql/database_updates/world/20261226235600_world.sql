-- target: world
-- migration: 20261226235600_world
-- generated: 2026-12-26T23:56:00Z
-- files: the rows of a test overlay go
-- ==============================================
-- Gaining or losing Arcane Intellect (rank 1) ran a test script that cast Pierce Armor on the player. The scripts, their
-- condition and a third test script nothing calls are removed. Tortoise has none of these rows.
DELETE FROM `aura_event_script` WHERE `spell_id`=1459 AND `script_id` IN (4710090, 4710091);
DELETE FROM `generic_scripts` WHERE `id` IN (4710070, 4710090, 4710091);
DELETE FROM `conditions` WHERE `condition_entry`=9400001 AND `type`=1 AND `value1`=1459;
