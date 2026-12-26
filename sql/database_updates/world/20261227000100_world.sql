-- target: world
-- migration: 20261227000100_world
-- generated: 2026-12-27T00:00:00Z
-- files: rows the start log names that nothing can use leave the world
-- ==============================================
-- A dummy spawn that 20261224010900 removed left its addon.
DELETE FROM `creature_addon` WHERE `guid`=332779;
-- Entry limits for leaders that lead no group.
DELETE FROM `creature_groups_entry_limit` WHERE `leader_guid` IN (26252, 84525);
-- Stand-ins for Temple of Ahn'Qiraj C++: the event lacks its script, the script lacks its event. mod-temple-of-ahnqiraj
-- sets both again in a rows world.
DELETE FROM `creature_ai_events` WHERE `id`=1595704;
DELETE FROM `creature_ai_scripts` WHERE `id`=1527648;
