-- target: world
-- migration: 20261224010400_world
-- generated: 2026-12-23T18:00:00Z
-- files: deadmines_cannon_condition.sql
-- ==============================================
-- FILE: deadmines_cannon_condition.sql
-- ==============================================
-- The Deadmines cannon door and event rows name condition 10036002, which `conditions` does not hold: Turtle's
-- 10036002 (condition 10036001, patch 10 and later, in a quest state) is 3600102 here.
UPDATE `event_scripts` SET `condition_id` = 3600102 WHERE `condition_id` = 10036002;
UPDATE `gameobject_scripts` SET `condition_id` = 3600102 WHERE `condition_id` = 10036002;
