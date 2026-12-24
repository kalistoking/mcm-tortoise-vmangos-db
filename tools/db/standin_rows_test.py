"""standin_rows.py over the real package files. Needs the core sources: CORE_DIR (default: ../core beside this repository)."""
import os
import unittest

import standin_rows as s

DB = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CORE = os.environ.get("CORE_DIR", os.path.join(os.path.dirname(DB), "core"))


def keys(sql):
    return {(p.table, key) for p in map(s.Parsed, s.statements(sql)) for key, _, _ in p.items}


def package():
    text = []
    for name in s.PACKAGE_FILES:
        with open(os.path.join(DB, "sql", "rows_package", name), encoding="utf-8", newline="") as fh:
            text.append(fh.read())
    return "\n;\n".join(text)


@unittest.skipUnless(os.path.isdir(os.path.join(CORE, "modules")), "no core sources at CORE_DIR")
class StandinRows(unittest.TestCase):
    def test_every_module_off_is_the_whole_package(self):
        sql, counts = s.build(DB, CORE, None)
        self.assertEqual(s.statements(sql), s.statements(package()))
        self.assertEqual([m for m in counts if m.startswith("mod-")], [])   # a module's rows live in the module

    def test_the_modules_partition_the_package(self):
        _, counts = s.build(DB, CORE, None)
        cut = set()
        for module in [m for m in counts if m.startswith("mod-")]:
            cut |= keys(s.build(DB, CORE, {module})[0])
        cut |= keys(s.build(DB, CORE, set(), no_module=True)[0])
        left = keys(package()) - cut
        self.assertEqual(left, {("creature_ai_events", 47502), ("creature_ai_scripts", 47502)})   # the engine trial

    def test_a_switched_off_module_takes_no_central_rows(self):
        tables = {table for table, _ in keys(s.build(DB, CORE, {"mod-deadmines"})[0])}
        self.assertLessEqual(tables, {"conditions", "broadcast_text"})      # inert rows no module carries

    def test_nothing_off_is_nothing(self):
        self.assertEqual(s.build(DB, CORE, set())[0], "")

    def test_a_row_nobody_owns_stops(self):
        parsed = [s.Parsed("DELETE FROM `creature_ai_events` WHERE `id` = 999999999")]
        with self.assertRaises(s.Unattributed):
            s.attribute(parsed, {}, {}, [])


if __name__ == "__main__":
    unittest.main()
