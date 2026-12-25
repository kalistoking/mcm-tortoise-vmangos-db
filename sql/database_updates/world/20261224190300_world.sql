-- target: world
-- migration: 20261224190300_world
-- generated: 2026-12-24T19:03:00Z
-- files: Piercing Shots takes no ammo
-- ==============================================
-- Piercing Shots is a bleed laid by a shot already paid for; it takes no ammunition of its own
INSERT INTO `spell_extra_flag` (`spell_id`, `traits`, `comment`) VALUES (51514, 128, 'takes no ammo')
ON DUPLICATE KEY UPDATE `traits` = `traits` | 128;
