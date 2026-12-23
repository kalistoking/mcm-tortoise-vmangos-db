-- target: world
-- migration: 20261223200000_world
-- generated: 2026-12-23T20:00:00Z
-- files: tortoise_one_sided_regen.sql
-- ==============================================
-- FILE: tortoise_one_sided_regen.sql
-- ==============================================
-- Creatures that in Tortoise regenerate only one of health and mana. flags_extra 0x100000 = no health
-- regeneration (81261), 0x200000 = no mana regeneration (the rest). Needs a core that reads these flags.
-- Idempotent; restart the world server after it.
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 2097152 WHERE `entry` IN (14862, 50055, 51566, 65102, 65103, 65107, 65108, 65109, 65114, 65115, 65117, 65118, 65119,
65121, 65124, 65125, 81060, 81061);
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 1048576 WHERE `entry` = 81261;
