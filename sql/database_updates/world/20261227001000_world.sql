-- target: world
-- migration: 20261227001000_world
-- generated: 2026-12-27T00:10:00Z
-- files: generic scripts whose only caller was removed leave the world
-- ==============================================
-- Morridune and Aurius: only the unbound area triggers 762 and 2187 named these, so they never ran. As in Tortoise,
-- Morridune comes with Aku'mai's death and speaks through his own AI. The Mark of the Highlord tick is done by
-- spell_mark_of_the_highlord, in a rows world too. Tortoise has none of these rows.
DELETE FROM `generic_scripts` WHERE `id` IN (672901, 1091702, 9263006);
-- Kernobee's old escort: mod-gnomeregan removes these two and then copied them back from here. Its SQL runs again after
-- this update. generic_scripts itself is left alone, as a world without the module still calls them.
SET @sql = IF((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mcm_dead_generic_scripts') > 0,
  'DELETE FROM `mcm_dead_generic_scripts` WHERE `id` IN (785002, 785003)', 'DO 0');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
