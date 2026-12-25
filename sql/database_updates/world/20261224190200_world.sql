-- target: world
-- migration: 20261224190200_world
-- generated: 2026-12-24T19:02:00Z
-- files: item_kept_aura names Petrified Scarab
-- ==============================================
-- unequipping Petrified Scarab removes none of its auras
INSERT IGNORE INTO `item_kept_aura` (`item_id`, `comment`) VALUES (21685, 'Petrified Scarab');
