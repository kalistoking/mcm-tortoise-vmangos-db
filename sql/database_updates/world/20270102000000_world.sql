-- target: world
-- migration: 20270102000000_world
-- generated: 2027-01-02T00:00:00Z
-- files: creature group members on another map than their leader
-- ==============================================
-- The loader skips these rows and reports each one. Tortoise has the same rows and a group cannot act across maps.
DELETE FROM `creature_groups` WHERE (`leader_guid`,`member_guid`) IN ((25,30),(44415,90600),(44415,90617),(44415,90618),(44415,90619),(44415,90620),(1,56942),(9,79289),(11,79315),(43702,43710),(1068501,1068502),(2583011,2583253));
