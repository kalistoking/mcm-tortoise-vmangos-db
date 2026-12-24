-- target: world
-- migration: 20261224030200_world
-- generated: 2026-12-24T03:02:00Z
-- files: tortoise_broadcast_text.sql
-- ==============================================
-- FILE: tortoise_broadcast_text.sql
-- ==============================================
-- Texts that had been written through the Windows console code page (an ellipsis or an apostrophe became three
-- other characters), and two emotes Tortoise does not play. Idempotent; restart the world server after it.
SET NAMES utf8mb4;
UPDATE `broadcast_text` SET `male_text` = 'These were the minions of Nightmare for sure. Oh, what is happening…', `female_text` = 'These were the minions of Nightmare for sure. Oh, what is happening…' WHERE `entry` = 65017;
UPDATE `broadcast_text` SET `male_text` = 'Lady Ysera… ', `female_text` = 'Lady Ysera… ' WHERE `entry` = 65019;
UPDATE `broadcast_text` SET `male_text` = 'We are in need of your blessing, my lady. I’ve found a mortal soul willing to stop the Awakening.', `female_text` = 'We are in need of your blessing, my lady. I’ve found a mortal soul willing to stop the Awakening.' WHERE `entry` = 65021;
UPDATE `broadcast_text` SET `male_text` = 'If this happens… The reflection of Nordrassil in the Dream would be vulnerable to attack, and the Dreamways would close, trapping those without the innate ability to Dreamwalk.', `female_text` = 'If this happens… The reflection of Nordrassil in the Dream would be vulnerable to attack, and the Dreamways would close, trapping those without the innate ability to Dreamwalk.' WHERE `entry` = 65025;
UPDATE `broadcast_text` SET `male_text` = 'Oh no…', `female_text` = 'Oh no…' WHERE `entry` = 65029;
UPDATE `broadcast_text` SET `emote_id1` = 0 WHERE `entry` IN (4134, 4206);
