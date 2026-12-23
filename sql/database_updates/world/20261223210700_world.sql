-- target: world
-- migration: 20261223210700_world
-- generated: 2026-12-23T21:07:00Z
-- files: tortoise_mc_aq40.sql
-- ==============================================
-- FILE: tortoise_mc_aq40.sql
-- ==============================================
-- Molten Core and Temple of Ahn'Qiraj as in Tortoise: no alternative entry on the Firelord / Lava Surger and
-- Mindslayer / Vekniss Warrior spawns, the Mindslayer spawns without mana, and spells 15748 and 16028 without
-- the second "activate object" effect. Idempotent; restart the world server after it.

UPDATE `creature` SET `id2` = 0 WHERE `map` = 409 AND `id` IN (11665, 11668) AND `id2` IN (11665, 11668);
UPDATE `creature` SET `id2` = 0 WHERE `map` = 531 AND `id` IN (15246, 15250) AND `id2` IN (15246, 15250);
UPDATE `creature` SET `mana_percent` = 0 WHERE `map` = 531 AND `id` = 15246 AND `mana_percent` = 100;
UPDATE `spell_template` SET `effect2` = 0, `effectImplicitTargetA2` = 0, `effectMiscValue2` = 0 WHERE `entry` = 15748 AND `build` = 5875 AND `effect2` = 86;
UPDATE `spell_template` SET `effect3` = 0, `effectImplicitTargetA3` = 0, `effectMiscValue3` = 0 WHERE `entry` = 16028 AND `build` = 5875 AND `effect3` = 86;
