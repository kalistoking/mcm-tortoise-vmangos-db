-- target: world
-- migration: 20261227002000_world
-- generated: 2026-12-27T00:20:00Z
-- files: creature templates carry unit flag 64 where Tortoise's template has it
-- ==============================================
-- The core no longer sets unit flag 64 (plus mob) by itself, so it comes from data, as in Tortoise. The core ORs
-- unit_flags_residual into the unit flags at spawn. tw_x_creature_template holds Tortoise's unit_flags.
UPDATE `creature_template` c
  JOIN `tw_x_creature_template` t ON t.`entry` = c.`entry` AND t.`patch` = c.`patch`
SET c.`unit_flags_residual` = c.`unit_flags_residual` | 64
WHERE t.`unit_flags` & 64;
