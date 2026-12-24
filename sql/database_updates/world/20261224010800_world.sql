-- target: world
-- migration: 20261224010800_world
-- generated: 2026-12-23T18:00:00Z
-- files: creature_eventai_names.sql
-- ==============================================
-- FILE: creature_eventai_names.sql
-- ==============================================
-- Creatures Tortoise gives the EventAI name (without events or with a script that wins): the core picks no other default AI for them.
UPDATE `creature_template` SET `ai_name` = 'EventAI' WHERE `ai_name` = '' AND `entry` IN (50144, 50673, 50674, 60425, 60426, 60427, 60431, 60666, 60742, 60743, 60745, 60746, 61192, 61194, 61211, 61212, 61545, 61546, 61547, 62452, 62499, 62671, 62673, 62691, 62692, 62693, 62694, 62695, 62696, 62702, 62703, 62704, 62705, 63093, 63202, 65132, 65134, 65135, 81041, 81048, 91000, 91001);
