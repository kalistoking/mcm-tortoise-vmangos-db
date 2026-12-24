-- target: logs
-- migration: 20261224011100_logs
-- generated: 2026-12-23T00:00:00Z
-- files: system_fingerprint_columns.sql
--
-- ==============================================
-- FILE: system_fingerprint_columns.sql
-- ==============================================
-- the shared user data columns of the hardware fingerprint
ALTER TABLE `system_fingerprint_usage`
  ADD COLUMN IF NOT EXISTS `timezoneBias` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `largepageMinimum` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `suiteMask` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `mitigationPolicies` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `numberPhysicalPages` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `sharedDataFlags` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `testRestInstruction` bigint(20) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `qpcFrequency` bigint(20) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `qpcSystemTimeIncrement` bigint(20) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `unparkedProcessorCount` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `enclaveFeatureMask` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `qpcData` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `timeZoneId` int(10) unsigned NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `osVersion` enum('None','WinXP','Win7','Win8','Vista','Win10Up','<Unknown>') NOT NULL DEFAULT '<Unknown>',
  ADD COLUMN IF NOT EXISTS `extendedHash` bigint(20) unsigned NOT NULL DEFAULT 0;
