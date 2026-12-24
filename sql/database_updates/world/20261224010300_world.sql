-- target: world
-- migration: 20261224010300_world
-- generated: 2026-12-23T18:00:00Z
-- files: player_census.sql
-- ==============================================
-- FILE: player_census.sql
-- ==============================================
-- Turtle records the number of players of each faction once an hour.
CREATE TABLE IF NOT EXISTS `player_census` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `alliance_players` int unsigned NOT NULL,
  `horde_players` int unsigned NOT NULL,
  `total_players` int unsigned NOT NULL,
  `date_time` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
