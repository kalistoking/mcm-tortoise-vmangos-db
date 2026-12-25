-- target: world
-- migration: 20261224190000_world
-- generated: 2026-12-24T19:00:00Z
-- files: transport_path_refresh names the paths the three long routes use
-- ==============================================
-- the mid-course refresh belongs to the Rut'theran - Auberdine ship (path 117), the Feathermoon ferry (122)
-- and the Orgrimmar - Thunder Bluff zeppelin (295); no transport uses 303 or 293
DELETE FROM `transport_path_refresh` WHERE `path_id` IN (303, 293);
REPLACE INTO `transport_path_refresh` (`path_id`, `keyframe`, `comment`) VALUES
(117, 12, 'Teldrassil ferry'),
(122, 12, 'Feathermoon ferry'),
(295, 12, 'Orgrimmar - Thunder Bluff zeppelin');
