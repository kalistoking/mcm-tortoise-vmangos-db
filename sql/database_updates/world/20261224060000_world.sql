-- target: world
-- migration: 20261224060000_world
-- generated: 2026-12-24T06:00:00Z
-- files: tortoise_escort_points.sql
-- ==============================================
-- Three escort path points kept the stock position while the Tortoise script_waypoint point differs; a rows installation
-- walks this table. Willix the Importer, Daphne Stilwell, Celebras the Redeemed.
UPDATE `creature_movement_template` SET `position_x` = 1947.02, `position_y` = 1566.42, `position_z` = 81.8 WHERE `entry` = 4508 AND `path_id` = 0 AND `point` = 46;
UPDATE `creature_movement_template` SET `position_x` = -11482.3, `position_y` = 1557.41, `position_z` = 48.6245 WHERE `entry` = 6182 AND `path_id` = 0 AND `point` = 18;
UPDATE `creature_movement_template` SET `position_x` = 651.823, `position_y` = 88.4863, `position_z` = -86.8542 WHERE `entry` = 13716 AND `path_id` = 0 AND `point` = 14;
