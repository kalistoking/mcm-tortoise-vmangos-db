-- target: world
-- migration: 20261223220000_world
-- generated: 2026-12-23T22:00:00Z
-- files: tortoise_blackout_proc.sql
-- ==============================================
-- FILE: tortoise_blackout_proc.sql
-- ==============================================
-- Blackout procs on a normal hit only, as in Tortoise. The higher ranks use the first rank's row.
-- Idempotent; restart the world server after it.
UPDATE `spell_proc_event` SET `procEx` = 1 WHERE `entry` = 15268;
