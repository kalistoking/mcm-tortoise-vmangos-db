-- target: world
-- migration: 20261226235500_world
-- generated: 2026-12-26T23:55:00Z
-- files: lab probe rows and area trigger rows nothing starts leave the world
-- ==============================================
-- Arcane Intellect (1459) started a lab probe on apply and on removal that cast Pierce Armor on its target.
DELETE FROM `aura_event_script` WHERE `spell_id`=1459 AND `script_id` IN (4710090,4710091);
DELETE FROM `generic_scripts` WHERE `id` IN (4710070,4710090,4710091);
-- Area triggers 762, 1125 and 2187 have no script binding, and Tortoise has no such table.
DELETE FROM `areatrigger_scripts` WHERE `id` IN (762,1125,2187);
