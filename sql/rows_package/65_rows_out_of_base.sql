-- 65: the creature rows that stand in for C++ raid scripts, taken out of the converted world (sql/base). A world with the
-- raid modules keeps Turtle's creature settings and runs the C++; selections rows and both (no raid modules) apply this file
-- after sql/base and before 53 and 54. Idempotent. Not part of the stock route (apply.py), which has 47-52 and 57.
-- The rows of each content module are in that module (core modules/<module>/data/sql/world/*.rows.sql).
-- Here stay only the rows no module carries.

