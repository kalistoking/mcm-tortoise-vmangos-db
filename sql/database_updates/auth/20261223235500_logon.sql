-- target: auth
-- migration: 20261223235500_logon
-- generated: 2026-12-23T23:55:00Z
-- files: shop_coins.sql
-- ==============================================
-- FILE: shop_coins.sql
-- ==============================================
-- The token balance the egg hunter pays into.
CREATE TABLE IF NOT EXISTS `shop_coins` (
  `id` int(10) unsigned NOT NULL,
  `coins` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

