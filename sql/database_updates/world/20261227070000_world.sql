-- target: world
-- migration: 20261227070000_world
-- generated: 2026-12-27T07:00:00Z
-- files: template_flag_not_attackable.sql
-- ==============================================
-- FILE: template_flag_not_attackable.sql
-- ==============================================
-- Tortoise's template unit flag 0x2 (cannot be attacked) was missing on three creatures; the other templates that have it
-- in Tortoise have it here. Players could attack the Sheep (50513). The Ragnaros submerged visual (21000) and
-- invisible_npc-controller (10) are not selectable as well, so for them only the flag the client sees changes.
-- tw_x_creature_template holds Tortoise's unit_flags; the core sets unit_flags_residual at spawn.
-- Idempotent; restart the world server after it.
UPDATE `creature_template` c JOIN `tw_x_creature_template` t ON t.`entry` = c.`entry` AND t.`patch` = c.`patch`
SET c.`unit_flags_residual` = c.`unit_flags_residual` | (t.`unit_flags` & 2)
WHERE c.`entry` IN (10, 21000, 50513);
