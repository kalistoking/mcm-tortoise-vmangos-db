-- target: world
-- migration: 20261227016000_world
-- generated: 2026-12-27T16:00:00Z
-- files: template_flags_and_shade_regen.sql
-- ==============================================
-- FILE: template_flags_and_shade_regen.sql
-- ==============================================
-- Two of Tortoise's template unit flags that no static flag expresses, still missing on five creatures:
-- 0x8000000 (auras visible): Ley-Watcher Incantagos shows his auras to the players, as under Detect Magic.
-- 0x4000000 (skinnable): Grimscale Raptor, Cinder Scale Dragonspawn, Slavering Crag Coyote and Moonshade Kodo have it from
-- the spawn, so the corpse of one that no player tapped can be skinned. The core takes it off at a respawn, as Tortoise does.
-- tw_x_creature_template holds Tortoise's unit_flags.
UPDATE `creature_template` c JOIN `tw_x_creature_template` t ON t.`entry` = c.`entry` AND t.`patch` = c.`patch`
SET c.`unit_flags_residual` = c.`unit_flags_residual` | (t.`unit_flags` & 201326592)
WHERE c.`entry` IN (61946, 62223, 62239, 62341, 63007);
-- The three shades 65117-65119 regenerate health but no mana in Tortoise. Static flag 0x400 stops both; the extra flag
-- 0x200000, which they already have, stops only the mana.
-- Idempotent; restart the world server after it.
UPDATE `creature_template` SET `static_flags1` = `static_flags1` & ~1024 WHERE `entry` IN (65117, 65118, 65119) AND `flags_extra` & 2097152;
