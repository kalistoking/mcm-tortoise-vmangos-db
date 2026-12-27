-- target: world
-- migration: 20261227010000_world
-- generated: 2026-12-27T01:00:00Z
-- files: Soul Revival of a dying Necrotic Shard reaches players
-- ==============================================
-- The spell counts as a positive area spell, so without a row here it takes only units friendly to the shard and no player
-- gets the 10 % damage bonus. The row names players as its targets.
-- A deliberate departure from Tortoise.
INSERT IGNORE INTO `spell_script_target` (`entry`, `type`, `targetEntry`) VALUES
(28681, 3, 0);
