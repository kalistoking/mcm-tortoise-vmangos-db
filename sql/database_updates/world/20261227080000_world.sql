-- target: world
-- migration: 20261227080000_world
-- generated: 2026-12-27T08:00:00Z
-- files: blood_siphon_pet_autocast.sql
-- ==============================================

-- Blood Siphon has icon 1 through spell_mod, not the icon 153 that limits a pet's autocast to combat
DELETE FROM `spell_trait` WHERE `flag` = 0x10000 AND `spell_id` IN (24322, 24324);
