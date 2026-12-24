-- Selections rows and both. The creature rows give Tham'Grarr and Aszosh Grimflame 50000 mana in creature_template;
-- a creature with a creature_template_stats row takes its mana from there, so the value is set there too.
-- A C++ installation keeps the Tortoise template values: the module sets the mana itself (on selection both the file repeats it).
UPDATE `creature_template_stats` SET `mana_min` = 50000, `mana_max` = 50000 WHERE `entry` IN (80852, 80853);
