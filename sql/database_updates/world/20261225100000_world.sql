-- target: world
-- migration: 20261225100000_world
-- generated: 2026-12-25T10:00:00Z
-- files: the Tortoise zone emote chat type of four talk steps becomes the core's
-- ==============================================
-- The rows were converted with Tortoise's number for a zone emote (10). In this core a zone emote is chat type 7.
UPDATE `creature_ai_scripts` SET `datalong`=7 WHERE `command`=0 AND `datalong`=10 AND `id` IN (5501494,5501495,5501496);
UPDATE `generic_scripts` SET `datalong`=7 WHERE `command`=0 AND `datalong`=10 AND `id`=5501245;
