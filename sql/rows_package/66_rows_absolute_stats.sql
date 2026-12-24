-- Selections rows and both. The creature rows give Tham'Grarr and Aszosh Grimflame 50000 mana in creature_template;
-- a creature with a creature_template_stats row takes its mana from there, so the value is set there too.
-- A C++ installation keeps the Tortoise template values: the module sets the mana itself (on selection both the file repeats it).
-- The rows of each content module are in that module (core modules/<module>/data/sql/world/*.rows.sql).
-- Here stay only the rows no module carries.

