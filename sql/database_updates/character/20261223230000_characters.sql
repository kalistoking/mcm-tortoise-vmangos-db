-- target: character
-- migration: 20261223230000_characters
-- generated: 2026-12-23T23:00:00
-- files: none
-- Tables of the server tools: whisper targets, item log for restores, inventory copy.

CREATE TABLE IF NOT EXISTS `whisper_targets` (
  `account` int(10) unsigned NOT NULL,
  `target_guid` int(10) unsigned NOT NULL,
  `time` int(10) unsigned NOT NULL,
  UNIQUE KEY `account_target` (`account`,`target_guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `character_item_logs` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `playerLowGuid` int(10) unsigned NOT NULL,
  `itemLowGuid` int(10) unsigned NOT NULL,
  `itemEntry` int(10) unsigned NOT NULL,
  `itemCount` int(10) unsigned NOT NULL,
  `action` int(10) unsigned NOT NULL,
  `timestamp` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `playerLowGuid` (`playerLowGuid`,`itemLowGuid`,`itemEntry`),
  KEY `action` (`action`),
  KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

CREATE TABLE IF NOT EXISTS `character_inventory_copy` LIKE `character_inventory`;
