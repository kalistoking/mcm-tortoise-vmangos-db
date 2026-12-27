-- target: world
-- migration: 20261227015000_world
-- generated: 2026-12-27T15:00:00Z
-- files: creatures are flagged for PvP only where Tortoise flags them
-- ==============================================
-- The core reads static flag 0x400000 (PvP enabling) as the PvP state of a creature. Tortoise takes that state from
-- extra flag 0x80000 alone: unit flag 0x1000 in its template is removed again at spawn when the extra flag is not set.
-- tw_x_creature_template holds Tortoise's flags_extra.
UPDATE `creature_template` c
  JOIN `tw_x_creature_template` t ON t.`entry` = c.`entry` AND t.`patch` = c.`patch`
SET c.`static_flags1` = c.`static_flags1` & ~4194304
WHERE (c.`static_flags1` & 4194304) AND NOT (t.`flags_extra` & 524288);
