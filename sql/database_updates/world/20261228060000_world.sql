-- target: world
-- migration: 20261228060000_world
-- generated: 2026-12-28T06:00:00Z
-- files: Baxxil's gossip damages Baxxil, not the player who asks
-- ==============================================
-- DEAL_DAMAGE damages its target. This script runs with Baxxil the source and the player the target; TARGET_SELF (4) keeps
-- "Kill Baxxil" on Baxxil.
UPDATE `gossip_scripts` SET `data_flags` = `data_flags` | 4 WHERE `id` = 6003702 AND `command` = 48;
