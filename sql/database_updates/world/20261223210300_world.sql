-- target: world
-- migration: 20261223210300_world
-- generated: 2026-12-23T21:03:00Z
-- files: tortoise_type_flags.sql
-- ==============================================
-- FILE: tortoise_type_flags.sql
-- ==============================================
-- High Priest Thekal carries the client's raid boss and no-vertex-colouring type flags, as in Tortoise. Idempotent.

UPDATE `creature_template` SET `static_flags1` = `static_flags1` | 0x00010000, `static_flags2` = `static_flags2` | 0x00000008 WHERE `entry` = 14599;
