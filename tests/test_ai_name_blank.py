# SPDX-License-Identifier: GPL-2.0-or-later
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools", "db"))
import ai_name_blank as m  # noqa: E402


class Blank(unittest.TestCase):
    def test_creatures_the_reference_runs_with_events_are_not_listed(self):
        self.assertFalse(set(m.ALL) & {1892, 1893, 1896, 3284, 3285, 3385, 5661, 6047, 11064, 11746, 16390})

    def test_guards(self):
        sql = m.generic_sql()
        self.assertIn("`ai_name` = 'EventAI'", sql)
        self.assertIn("NOT EXISTS", sql)


if __name__ == "__main__":
    unittest.main()
