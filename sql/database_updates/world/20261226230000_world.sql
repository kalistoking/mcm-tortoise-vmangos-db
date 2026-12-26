-- target: world
-- migration: 20261226230000_world
-- generated: 2026-12-26T23:00:00Z
-- files: a map can run its own clock; Kalimdor is 12 hours ahead, as in Tortoise
-- ==============================================
ALTER TABLE `map_trait`
  ADD COLUMN IF NOT EXISTS `time_offset` int(11) NOT NULL DEFAULT 0 COMMENT 'seconds the clock of the map is ahead of the server''s' AFTER `no_movement_sample`;
INSERT INTO `map_trait` (`map_id`, `time_offset`, `comment`) VALUES (1, 43200, 'Kalimdor: the clock is 12 hours ahead')
ON DUPLICATE KEY UPDATE `time_offset` = 43200;
