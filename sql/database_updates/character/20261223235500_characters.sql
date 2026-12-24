-- target: character
-- migration: 20261223235500_characters
-- generated: 2026-12-23T23:55:00Z
-- files: easter_egg_loot.sql
-- ==============================================
-- FILE: easter_egg_loot.sql
-- ==============================================
-- What each character got from easter eggs.
CREATE TABLE IF NOT EXISTS `character_egg_loot` (
  `id` int(10) unsigned NOT NULL,
  `player_guid` int(10) unsigned NOT NULL,
  `item_entry` int(10) unsigned NOT NULL,
  `item_guid` int(10) unsigned NOT NULL,
  `refunded` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_player` (`player_guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

