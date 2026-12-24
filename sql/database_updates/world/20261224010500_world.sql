-- target: world
-- migration: 20261224010500_world
-- generated: 2026-12-23T18:00:00Z
-- files: mirage_raceway_unbound.sql
-- ==============================================
-- FILE: mirage_raceway_unbound.sql
-- ==============================================
-- The car controller and the landing site creature have no script in Tortoise. A world that bound them is unbound.
UPDATE `creature_template` SET `script_name` = '' WHERE `entry` IN (50529, 50531) AND `script_name` = 'npc_car_controller';
UPDATE `creature_template` SET `script_name` = '' WHERE `entry` = 50537 AND `script_name` = 'npc_landing_site';
