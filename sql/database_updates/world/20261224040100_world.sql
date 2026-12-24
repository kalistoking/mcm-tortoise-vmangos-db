-- target: world
-- migration: 20261224040100_world
-- generated: 2026-12-24T04:01:00Z
-- files: tortoise_static_flags1.sql
-- ==============================================
-- FILE: tortoise_static_flags1.sql
-- ==============================================
-- static_flags1 as Tortoise's creature columns stand for it, the bits left after the swim flag update.

UPDATE `creature_template` SET `static_flags1` = (`static_flags1` & ~536870912) WHERE `entry` IN (16218);
UPDATE `creature_template` SET `static_flags1` = (`static_flags1` | 32) WHERE `entry` IN (10162);
UPDATE `creature_template` SET `static_flags1` = (`static_flags1` | 576) WHERE `entry` IN (21000);
UPDATE `creature_template` SET `static_flags1` = (`static_flags1` | 608) WHERE `entry` IN (5502601,5502602,5502603,5502604,5502901,5502902,5502903,5502904,5502905,5503301);
UPDATE `creature_template` SET `static_flags1` = (`static_flags1` | 4194304) WHERE `entry` IN (112180,604250,987000);
