-- target: world
-- migration: 20261227030000_world
-- generated: 2026-12-27T03:00:00Z
-- files: spell_list_parity.sql
-- ==============================================
-- FILE: spell_list_parity.sql
-- ==============================================
-- Spell lists brought to what Tortoise's C++ does. Idempotent; restart the world server after it.

-- Wyvern Sting's damage over time and the Immolation Trap effect replace each other: Tortoise has no pair for them,
-- so its rule for equal effects of one class applies.
DELETE FROM `spell_stack_rule` WHERE (`priority` = 790 AND `mask_1` = 65536 AND `mask_2` = 4)
    OR (`priority` = 800 AND `mask_1` = 4 AND `mask_2` = 65536);

-- Grace of Air adds to the other agility bonuses, like Strength of Earth (Tortoise exempts both by family mask).
UPDATE `spell_template` SET `customFlags` = `customFlags` | 0x10000 WHERE `entry` IN (8836, 10626, 25360);

-- Ritual of Doom: Tortoise does not clear the client's cooldown when the cast fails.
UPDATE `spell_extra_flag` SET `traits` = `traits` & ~0x01000000 WHERE `spell_id` = 18540;
