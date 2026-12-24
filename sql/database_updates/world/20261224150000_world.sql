-- target: world
-- migration: 20261224150000_world
-- generated: 2026-12-24T15:00:00Z
-- files: core tables for data that was listed in the core's C++
-- ==============================================
CREATE TABLE IF NOT EXISTS `spell_debuff_limit` (
  `spell_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'first rank of the spell; 0 matches by family',
  `spell_family` int(10) unsigned NOT NULL DEFAULT 0,
  `family_mask` bigint(20) unsigned NOT NULL DEFAULT 0,
  `score` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT '0 is pushed off the visible debuff slots first',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`, `spell_family`, `family_mask`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_extra_flag` (
  `spell_id` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'core enum SpellExtraFlags',
  `positive_effects` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'bit per effect index that is positive',
  `negative_effects` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'bit per effect index that is negative',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `gameobject_trait` (
  `id` int(10) unsigned NOT NULL COMMENT 'gameobject_template entry, or a display id',
  `id_is_display` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `trap_radius` float NOT NULL DEFAULT 0 COMMENT '0 keeps the template radius',
  `uses_summon_target` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'summoning ritual cast on the summoned player',
  `custom_anim` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'the display has a custom animation (rows by display id)',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`, `id_is_display`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `creature_trait` (
  `entry` int(10) unsigned NOT NULL COMMENT 'creature_template entry',
  `killed_at_zero_health` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `pet_no_melee` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `pet_attack_power_per_strength` float NOT NULL DEFAULT 0 COMMENT '0 keeps the core factor',
  `pet_summon_text` int(10) unsigned NOT NULL DEFAULT 0,
  `pet_summon_text_build_max` int(10) unsigned NOT NULL DEFAULT 0,
  `pet_aggro_text_chance` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `pet_aggro_texts` varchar(255) NOT NULL DEFAULT '',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`entry`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_diminishing_rule` (
  `priority` int(10) unsigned NOT NULL,
  `spell_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `spell_family` int(11) NOT NULL DEFAULT -1 COMMENT '-1 any',
  `family_mask` bigint(20) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `mechanic` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `spell_visual` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `dr_group` tinyint(3) unsigned NOT NULL,
  `build_min` int(10) unsigned NOT NULL DEFAULT 0,
  `build_max` int(10) unsigned NOT NULL DEFAULT 65535,
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`priority`, `spell_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_location` (
  `spell_id` int(10) unsigned NOT NULL,
  `map_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 anywhere, else a battleground map the player is in',
  `battleground_started` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `required_area` int(10) unsigned NOT NULL DEFAULT 0,
  `build_min` int(10) unsigned NOT NULL DEFAULT 0,
  `build_max` int(10) unsigned NOT NULL DEFAULT 65535,
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`, `build_min`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_stack_rule` (
  `priority` int(10) unsigned NOT NULL,
  `family_1` int(11) NOT NULL DEFAULT -1 COMMENT 'spell family of the first aura, -1 any',
  `family_2` int(11) NOT NULL DEFAULT -1,
  `spell_1` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `icon_1` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `visual_1` int(11) NOT NULL DEFAULT -1 COMMENT '-1 any',
  `mask_1` bigint(20) unsigned NOT NULL DEFAULT 0 COMMENT 'family flags, 0 any unless exact',
  `mask_1_exact` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `spell_2` int(10) unsigned NOT NULL DEFAULT 0,
  `icon_2` int(10) unsigned NOT NULL DEFAULT 0,
  `visual_2` int(11) NOT NULL DEFAULT -1,
  `mask_2` bigint(20) unsigned NOT NULL DEFAULT 0,
  `mask_2_exact` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `same_icon` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `disjoint_masks` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'the two family flags share no bit',
  `periodic_damage` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'both first effects are periodic damage auras',
  `result` tinyint(3) unsigned NOT NULL COMMENT '1 both stay, 2 exclusive, 3 a shared icon alone does not exclude',
  `build_min` int(10) unsigned NOT NULL DEFAULT 0,
  `build_max` int(10) unsigned NOT NULL DEFAULT 65535,
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_fixed_coefficient` (
  `spell_id` int(10) unsigned NOT NULL,
  `done_coefficient` float NOT NULL COMMENT 'spell power coefficient of the bonus done',
  `taken_coefficient` float NOT NULL COMMENT 'of the bonus taken',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `spell_cast_refusal` (
  `spell_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0 any',
  `spell_effect` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'spells with this effect, 0 any',
  `map_id` int(11) NOT NULL DEFAULT -1 COMMENT 'the player is on this map, -1 any',
  `area_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'the player is in this area, 0 any',
  `caster_min_map` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'the caster is on this map id or a higher one, 0 any',
  `team_only` int(11) NOT NULL DEFAULT -1 COMMENT 'in a battleground only this team may (0 alliance, 1 horde), -1 any',
  `result` int(10) unsigned NOT NULL COMMENT '1 unavailable, 2 only battlegrounds, 3 no mounts allowed, 4 fizzle',
  `comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`spell_id`, `spell_effect`, `map_id`, `area_id`, `caster_min_map`, `team_only`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
