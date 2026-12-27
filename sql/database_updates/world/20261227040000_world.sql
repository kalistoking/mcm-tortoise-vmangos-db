-- target: world
-- migration: 20261227040000_world
-- generated: 2026-12-27T04:00:00Z
-- files: gossip_script_30191_once.sql
-- ==============================================
-- FILE: gossip_script_30191_once.sql
-- ==============================================
-- Gossip script 30191 (Akh Z'ador, the quest "Learn Of My Past" is completed) stands twice in the base data, so its one
-- command runs twice. Tortoise has it once. The table has no unique key: take both rows out and put one back.
-- Idempotent; restart the world server after it.
DELETE FROM `gossip_scripts` WHERE `id` = 30191;
INSERT IGNORE INTO `gossip_scripts` (`id`, `delay`, `command`, `datalong`, `comments`)
VALUES (30191, 0, 7, 41320, 'Akh Z''ador - Complete Quest Learn Of My Past');
