-- target: world
-- migration: 20261223193000_world
-- generated: 2026-12-23T19:30:00Z
-- files: tortoise_no_regen.sql
-- ==============================================
-- FILE: tortoise_no_regen.sql
-- ==============================================
-- Creatures that regenerate nothing in Tortoise (or no health, and have no mana) but regenerated here.
-- CREATURE_STATIC_FLAG_NO_AUTOMATIC_REGEN = 0x400 stops health and mana together, so creatures where only one
-- of the two is off and the other matters are not in this list. Idempotent; restart the world server after it.
UPDATE `creature_template` SET `static_flags1` = `static_flags1` | 1024 WHERE `entry` IN (
4444, 7247, 7604, 7605, 7606, 7607, 7608, 12423, 12427, 12428, 12429, 12430, 14484, 14485, 15141, 15471,
15473, 16136, 50103, 50108, 50109, 60027, 60403, 60407, 60410, 60412, 60413, 60414, 60415, 60416, 60417,
60418, 61972, 80269, 80939, 91745, 91746, 2000013);
