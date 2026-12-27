-- target: world
-- migration: 20261227004000_world
-- generated: 2026-12-27T00:40:00Z
-- files: the knockback at C'Thun's stomach exit reaches players
-- ==============================================
-- The Exit Trigger casts Exit Stomach (26230) around itself. A knockback counts as a positive effect, and an area effect with
-- script targets and no spell_script_target row then takes only units friendly to the caster, so the player who has just left
-- the stomach was missed. Marked negative (Custom 2) it takes those the caster can attack. A deliberate departure from Tortoise.
INSERT INTO `spell_mod` (`Id`, `Custom`, `Comment`) VALUES (26230, 2, 'Exit Stomach: negative, so it throws back players')
ON DUPLICATE KEY UPDATE `Custom` = IFNULL(`Custom`, 0) | 2;
