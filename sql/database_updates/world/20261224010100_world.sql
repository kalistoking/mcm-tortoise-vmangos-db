-- target: world
-- migration: 20261224010100_world
-- generated: 2026-12-24T01:01:00Z
-- files: tortoise_pool_instance_member.sql
-- ==============================================
-- FILE: tortoise_pool_instance_member.sql
-- ==============================================
-- Tortoise holds one Blackrock Spire creature (guid 40461) in thorium vein pool 5004, whose veins are on map 0.
-- Its pool loader takes the creature first, so it rejects the veins of that pool and the other sub pools of mother
-- pool 5665: those veins never spawn and the creature is pooled. The core does the same with the row in place.
-- Idempotent; restart the world server after it.
INSERT IGNORE INTO `pool_creature` (`guid`, `pool_entry`, `chance`, `description`, `flags`, `patch_min`, `patch_max`)
  VALUES (40461, 5004, 95, 'Jed Runewatcher', 0, 0, 10);
