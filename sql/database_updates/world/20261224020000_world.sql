-- target: world
-- migration: 20261224020000_world
-- generated: 2026-12-24T02:00:00Z
-- files: taxipathnode_355.sql
-- ==============================================
-- FILE: taxipathnode_355.sql
-- ==============================================
-- Flight path nodes that replace or add to the client's TaxiPathNode.dbc (path 355), read by the world server at start.
CREATE TABLE IF NOT EXISTS `taxipathnode` (
  `id` int(10) unsigned NOT NULL DEFAULT 0,
  `pathId` int(10) unsigned NOT NULL DEFAULT 0,
  `nodeIndex` int(10) unsigned NOT NULL DEFAULT 0,
  `mapId` int(10) unsigned NOT NULL DEFAULT 0,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `delay` int(10) unsigned NOT NULL DEFAULT 0,
  `arrivalEventId` int(10) unsigned NOT NULL DEFAULT 0,
  `departureEventId` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT IGNORE INTO `taxipathnode` (`id`, `pathId`, `nodeIndex`, `mapId`, `x`, `y`, `z`, `flags`, `delay`, `arrivalEventId`, `departureEventId`) VALUES
(11140, 355, 0, 1, 6705.37, -6476.47, 74.32, 0, 0, 0, 0),
(11141, 355, 1, 1, 6550, -6500, 95, 0, 0, 0, 0),
(11142, 355, 2, 1, 6300, -6550, 130, 0, 0, 0, 0);
