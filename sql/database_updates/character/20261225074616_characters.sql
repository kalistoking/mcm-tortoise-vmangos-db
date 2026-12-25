-- target: character
-- migration: 20261225074616_characters
-- generated: 2026-12-25T06:46:16Z
-- files: missing_weapon_skills.sql
-- ==============================================
-- FILE: missing_weapon_skills.sql
-- ==============================================
-- Characters saved while the world loaded no skill line abilities have no weapon or defense skill at all. Without
-- this they would gain each at value 1 on the next login. A skill they have no row for is given the maximum of their
-- level; a skill with a row (or a forgotten value) is left as it is.
DROP TEMPORARY TABLE IF EXISTS `tmp_start_skill`;
CREATE TEMPORARY TABLE `tmp_start_skill` (`skill` mediumint unsigned NOT NULL, `race` tinyint unsigned NOT NULL, `class` tinyint unsigned NOT NULL);
-- the weapon and defense proficiencies of `playercreateinfo_spell` (skill, race, class)
INSERT IGNORE INTO `tmp_start_skill` (`skill`, `race`, `class`) VALUES
(43,1,1),(43,2,1),(43,4,1),(43,5,1),(43,7,1),(43,9,1),(43,10,1),(43,10,2),(44,1,1),(44,2,1),
(44,2,3),(44,3,1),(44,3,3),(44,5,3),(44,6,1),(44,6,3),(44,7,3),(44,8,1),(44,8,3),(45,1,3),
(45,2,3),(45,4,3),(45,8,3),(45,10,3),(46,3,3),(46,6,3),(46,7,3),(46,9,3),(54,1,1),(54,1,2),
(54,1,5),(54,2,7),(54,3,1),(54,3,2),(54,3,5),(54,4,1),(54,4,5),(54,5,5),(54,6,1),(54,6,5),
(54,6,7),(54,6,11),(54,7,1),(54,8,5),(54,8,7),(54,9,1),(54,10,1),(54,10,2),(54,10,5),(55,5,1),
(55,10,1),(55,10,2),(95,1,1),(95,1,2),(95,1,3),(95,1,4),(95,1,5),(95,1,8),(95,1,9),(95,2,1),
(95,2,3),(95,2,4),(95,2,7),(95,2,8),(95,2,9),(95,3,1),(95,3,2),(95,3,3),(95,3,4),(95,3,5),
(95,3,8),(95,3,9),(95,4,1),(95,4,3),(95,4,4),(95,4,5),(95,4,11),(95,5,1),(95,5,3),(95,5,4),
(95,5,5),(95,5,8),(95,5,9),(95,6,1),(95,6,3),(95,6,5),(95,6,7),(95,6,11),(95,7,1),(95,7,3),
(95,7,4),(95,7,8),(95,7,9),(95,8,1),(95,8,3),(95,8,4),(95,8,5),(95,8,7),(95,8,8),(95,8,9),
(95,9,1),(95,9,3),(95,9,4),(95,9,8),(95,9,9),(95,10,1),(95,10,2),(95,10,3),(95,10,4),(95,10,5),
(95,10,8),(136,1,8),(136,2,7),(136,2,8),(136,3,8),(136,4,11),(136,5,8),(136,6,7),(136,6,11),(136,7,8),
(136,8,7),(136,8,8),(136,9,8),(136,10,8),(160,1,2),(160,2,7),(160,3,2),(160,6,1),(160,6,7),(160,8,7),
(160,10,2),(162,1,1),(162,1,2),(162,1,3),(162,1,4),(162,1,5),(162,1,8),(162,1,9),(162,2,1),(162,2,3),
(162,2,4),(162,2,7),(162,2,8),(162,2,9),(162,3,1),(162,3,2),(162,3,3),(162,3,4),(162,3,5),(162,3,8),
(162,3,9),(162,4,1),(162,4,3),(162,4,4),(162,4,5),(162,4,11),(162,5,1),(162,5,3),(162,5,4),(162,5,5),
(162,5,8),(162,5,9),(162,6,1),(162,6,3),(162,6,5),(162,6,7),(162,6,11),(162,7,1),(162,7,3),(162,7,4),
(162,7,8),(162,7,9),(162,8,1),(162,8,3),(162,8,4),(162,8,5),(162,8,7),(162,8,8),(162,8,9),(162,9,1),
(162,9,3),(162,9,4),(162,9,8),(162,9,9),(162,10,1),(162,10,2),(162,10,3),(162,10,4),(162,10,5),(162,10,8),
(172,2,1),(172,2,7),(172,3,1),(172,6,7),(172,8,7),(173,1,3),(173,1,4),(173,1,9),(173,2,4),(173,2,9),
(173,3,4),(173,3,9),(173,4,1),(173,4,3),(173,4,4),(173,4,11),(173,5,1),(173,5,3),(173,5,4),(173,5,9),
(173,7,1),(173,7,3),(173,7,4),(173,7,9),(173,8,1),(173,8,4),(173,8,9),(173,9,1),(173,9,3),(173,9,4),
(173,9,9),(173,10,3),(173,10,4),(176,1,4),(176,2,4),(176,3,4),(176,4,4),(176,5,4),(176,7,4),(176,8,1),
(176,8,4),(176,9,4),(176,10,4),(226,5,3),(228,1,5),(228,1,8),(228,1,9),(228,2,8),(228,2,9),(228,3,5),
(228,3,8),(228,3,9),(228,4,5),(228,5,5),(228,5,8),(228,5,9),(228,6,5),(228,7,8),(228,7,9),(228,8,5),
(228,8,8),(228,8,9),(228,9,8),(228,9,9),(228,10,5),(228,10,8);

DROP TEMPORARY TABLE IF EXISTS `tmp_taught_skill`;
CREATE TEMPORARY TABLE `tmp_taught_skill` (`spell` int unsigned NOT NULL, `skill` mediumint unsigned NOT NULL);
-- the spells that give one of these skills to a character who learned it later
INSERT IGNORE INTO `tmp_taught_skill` (`spell`, `skill`) VALUES
(196,44),(197,172),(198,54),(199,160),(200,229),(201,43),(202,55),(203,162),
(204,95),(227,136),(264,45),(266,46),(1180,173),(2567,176),(5009,228),(5011,226),
(15590,473),(16269,160),(16269,172);

INSERT IGNORE INTO `character_skills` (`guid`, `skill`, `value`, `max`)
SELECT `c`.`guid`, `s`.`skill`, `c`.`level` * 5, `c`.`level` * 5
FROM `characters` `c` INNER JOIN `tmp_start_skill` `s` ON `s`.`race` = `c`.`race` AND `s`.`class` = `c`.`class`
WHERE `c`.`level` > 0 AND NOT EXISTS (SELECT 1 FROM `character_forgotten_skills` `f` WHERE `f`.`guid` = `c`.`guid` AND `f`.`skill` = `s`.`skill`);

INSERT IGNORE INTO `character_skills` (`guid`, `skill`, `value`, `max`)
SELECT `c`.`guid`, `t`.`skill`, `c`.`level` * 5, `c`.`level` * 5
FROM `characters` `c` INNER JOIN `character_spell` `p` ON `p`.`guid` = `c`.`guid` AND `p`.`disabled` = 0
INNER JOIN `tmp_taught_skill` `t` ON `t`.`spell` = `p`.`spell`
WHERE `c`.`level` > 0 AND NOT EXISTS (SELECT 1 FROM `character_forgotten_skills` `f` WHERE `f`.`guid` = `c`.`guid` AND `f`.`skill` = `t`.`skill`);

DROP TEMPORARY TABLE `tmp_start_skill`;
DROP TEMPORARY TABLE `tmp_taught_skill`;

