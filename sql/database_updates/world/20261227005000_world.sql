-- target: world
-- migration: 20261227005000_world
-- generated: 2026-12-27T00:50:00Z
-- files: Sapphiron's Wing Buffet and the Buru egg explosion reach players
-- ==============================================
-- Both count as positive area spells, so without rows here they take only units friendly to the caster. Marking them negative
-- does not work: Sapphiron's wing caster is immune to players, and the egg would stop hitting Buru. The rows name the targets.
-- A deliberate departure from Tortoise.
INSERT IGNORE INTO `spell_script_target` (`entry`, `type`, `targetEntry`) VALUES
(29328, 3, 0),
(19593, 3, 0),
(19593, 1, 15370);
