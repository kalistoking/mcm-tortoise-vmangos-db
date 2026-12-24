-- target: world
-- migration: 20261224030100_world
-- generated: 2026-12-24T03:01:00Z
-- files: tortoise_swim_animation.sql
-- ==============================================
-- FILE: tortoise_swim_animation.sql
-- ==============================================
-- Tortoise gives the swim animation to every creature that can swim (inhabit_type water) and is not a giant
-- (Creature.cpp, UpdateEntry). This core takes it only from static_flags1 CAN_SWIM (0x10000000); without it these
-- creatures walk on the sea floor. Idempotent; restart the world server after it.
UPDATE `creature_template` SET `static_flags1` = `static_flags1` | 268435456 WHERE `entry` IN (10, 14599, 21000, 50041, 
50112, 50144, 50513, 50673, 50674, 51245, 51691, 51692, 51693, 59967, 59968, 59970, 59971, 59972, 59974, 59975, 59976, 
59977, 59978, 59979, 59981, 59982, 59983, 59984, 59985, 59986, 59987, 59989, 60045, 60318, 60373, 60426, 60427, 60429, 
60430, 60666, 60737, 60738, 60742, 60743, 60745, 60746, 61192, 61193, 61194, 61206, 61207, 61209, 61211, 61212, 61222, 
61545, 61546, 61547, 61946, 62693, 62694, 62695, 62696, 62704, 62705, 65117, 65118, 65119, 65131, 65132, 65133, 65134, 
65135, 65137, 66003, 81041, 81048, 81265, 91001, 93106, 93116, 2000000, 2000002, 2000004, 2000006, 2000092);
