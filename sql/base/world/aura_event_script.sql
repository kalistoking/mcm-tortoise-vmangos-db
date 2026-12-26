-- mcm-tortoise-vmangos-db: converted world, table `aura_event_script`. Derived in part from Tortoise WoW data; see NOTICE.

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `aura_event_script`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `aura_event_script` (
  `spell_id` int(10) unsigned NOT NULL COMMENT 'spell_template.entry',
  `eff_index` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'the aura effect (0-2) the event runs for; a spell hook runs once per effect',
  `event` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT '0 apply, 1 remove (any mode), 2 expire (removed by its duration), 3 periodic tick (end of the tick), 4 dispel (once per aura, eff_index 0; before it is removed)',
  `script_id` int(10) unsigned NOT NULL COMMENT 'generic_scripts.id; the aura target is its source, the aura caster its target',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`,`eff_index`,`event`,`script_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Generic script rows started on an aura event, where no aura script is bound to the spell';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `aura_event_script` WRITE;
/*!40000 ALTER TABLE `aura_event_script` DISABLE KEYS */;
INSERT INTO `aura_event_script` VALUES
(4962,0,0,9100003,'Encasing Webs: apply puts the target\'s threat on Nerub\'enkan aside and drops it (boss_nerubenkan)'),
(4962,0,1,9100004,'Encasing Webs: removal gives the threat back (boss_nerubenkan)'),
(12098,0,0,9100005,'Sleep: apply puts the target\'s threat on Balnazzar aside and drops it (boss_dathrohan_balnazzar)'),
(12098,0,1,9100006,'Sleep: removal sets the threat back (boss_dathrohan_balnazzar)'),
(16336,0,0,3291045,'Haunting Phantoms: applied, the holder casts 16334 or 16335 on himself every 30-90 s (mod-stratholme)'),
(16869,0,0,9100001,'Ice Tomb: apply puts the target\'s threat on Maleki aside and drops it (boss_maleki_the_pallid)'),
(16869,0,1,9100002,'Ice Tomb: removal gives the threat back (boss_maleki_the_pallid)'),
(17172,0,1,3091091,'Hex gone: the player\'s old threat on Jin\'do back'),
(17405,0,1,3291053,'Mind Control (Balnazzar) removed: the player\'s threat comes back (mod-stratholme)'),
(19832,0,1,4690048,'Razorgore\'s possession ends: his maximum health, his threat, the chase of his possessor (raz:657-685)'),
(23155,0,1,4690169,'the red affliction lost by a live player: off the red list (chrom:388-392)'),
(23397,0,1,4698001,'Nefarian warrior class call: when the berserker stance ends the target is put back into the regular Berserker Stance'),
(23603,1,0,4698002,'Nefarian mage class call: the transform takes one of three random looks'),
(24261,0,0,3091093,'Brain Wash applied: the player\'s threat on Jin\'do put aside (slot 2)'),
(24261,0,1,3091095,'Brain Wash gone: the player\'s threat on Jin\'do back (slot 2)'),
(24314,0,0,3091101,'Threatening Gaze on: Bloodlord Mandokir is watching'),
(24314,0,1,3091104,'Threatening Gaze gone: the player killed if he moved or acted'),
(24314,0,1,3091109,'Threatening Gaze gone: Bloodlord Mandokir is not watching'),
(24327,0,1,3091051,'Cause Insanity gone: the player\'s old threat on Hakkar back'),
(25937,1,1,5314002,'Viscidus Freeze: effect 1 removed, the phase back to normal and the count to 0 unless exploded (mod-temple-of-ahnqiraj)'),
(28059,0,1,5330342,'Charge positive (28059): removed, the bonus 29659 with it'),
(28059,1,3,5330341,'Charge positive (28059): each tick counts the near players of the same charge into 29659'),
(28084,0,1,5330346,'Charge negative (28084): removed, the bonus 29660 with it'),
(28084,1,3,5330345,'Charge negative (28084): each tick counts the near players of the same charge into 29660'),
(28169,0,5,9324002,'Mutating Injection removed but not dispelled (expiry, death, cancel): Mutagen Explosion 28206 at x1.5 from the caster on the target, Poison Cloud 28240 by the target'),
(28169,0,6,9324003,'Mutating Injection dispelled, run after the removal: Mutagen Explosion 28206 at /1.5 from the caster on the target, Poison Cloud 28240 by the target'),
(29153,0,0,9018001,'Gargoyle Stoneform: apply sets NOT_SELECTABLE and stand state 9 (spell_gargoyle_stoneform)'),
(29153,0,1,9018002,'Gargoyle Stoneform: remove clears NOT_SELECTABLE and sets stand state 0 (spell_gargoyle_stoneform)'),
(44053,0,2,9263001,'Drazare\'s Embrace: expiry casts the explosion 44052 (spell_drazares_embrace)'),
(47406,0,2,2490225,'Searing Chains ran out: Conflagrate while both are alive'),
(47406,1,3,2490227,'Searing Chains, each tick: Seared Scales when Axelus stands between the two'),
(51087,0,2,9263003,'Owl Gaze: expiry swaps Blue Moon 51080 and Red Moon 51081 (spell_owl_gaze)'),
(51100,0,1,9263002,'Arcane Overload: removal casts Arcane Dampening 51101 and Arcane Bomb 51099 (spell_arcane_overload), effect 0'),
(51100,1,1,9263002,'Arcane Overload: removal casts Arcane Dampening 51101 and Arcane Bomb 51099 (spell_arcane_overload), effect 1'),
(51100,2,1,9263002,'Arcane Overload: removal casts Arcane Dampening 51101 and Arcane Bomb 51099 (spell_arcane_overload), effect 2'),
(51166,0,3,9263006,'Mark of the Highlord: tick casts Shadow Nova 51165 if the target has mana (spell_mark_of_the_highlord)'),
(51210,0,3,9263101,'Pawns\' Advance tick (1 s, the DBC amplitude) sets the Pawn\'s damage from the Pawn count'),
(56508,0,4,9322001,'Solnius aura 56508 dispelled: adds 56509 on map 807 (spell_hateforge_dispel_counterpart)'),
(56510,0,4,9322002,'Solnius aura 56510 dispelled: adds 56511 on map 807 (spell_hateforge_dispel_counterpart)'),
(56512,0,4,9322003,'Solnius aura 56512 dispelled: adds 56513 on map 807 (spell_hateforge_dispel_counterpart)'),
(56514,0,4,9322004,'Solnius aura 56514 dispelled: adds 56515 on map 807 (spell_hateforge_dispel_counterpart)');
/*!40000 ALTER TABLE `aura_event_script` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

