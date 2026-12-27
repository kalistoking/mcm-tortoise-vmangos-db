-- target: world
-- migration: 20261227011000_world
-- generated: 2026-12-27T01:10:00Z
-- files: four gossip menus show the same text as in Tortoise
-- ==============================================
-- Of several texts without a condition the core shows the one read last, and it reads the table in stored order. The base files
-- here are sorted by key, Tortoise's are not, so four menus showed the other text. Only the text Tortoise shows stays.
-- 1632: Mountaineer Kadrell (2288, the brewery greeting)
-- 41073: Razzik Goldbucket (60636); the Ancestor of Wisdom shares the menu and sends its text 60863 from its script
-- 41074: Sergeant Perth (60640); the Ancestor of Virtue shares the menu and sends its text 60864 from its script
-- 56004: Petra Grossen's answer about Dadanga (3793); Mortimer Stansfield shares the menu, in Tortoise too
DELETE FROM `gossip_menu` WHERE `entry` = 1632 AND `text_id` = 2289;
DELETE FROM `gossip_menu` WHERE `entry` = 41073 AND `text_id` = 60863;
DELETE FROM `gossip_menu` WHERE `entry` = 41074 AND `text_id` = 60864;
DELETE FROM `gossip_menu` WHERE `entry` = 56004 AND `text_id` = 90352;
