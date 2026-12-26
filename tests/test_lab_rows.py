# SPDX-License-Identifier: GPL-2.0-or-later
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "sql"))
import check_update as cu  # noqa: E402
import lab_rows as lr  # noqa: E402


def lines(text):
    return [no for no, _ in lr.check_lines(text.splitlines())]


def test_a_reserved_id_is_found_in_a_dump_and_in_a_one_line_statement():
    assert lines("INSERT INTO `generic_scripts` VALUES\n(5,0,0),\n(4710090,0,0,15);") == [3]
    assert lines("REPLACE INTO `conditions` (`condition_entry`,`type`) VALUES (7,1),(9400001,1);") == [1]
    assert lines("REPLACE INTO `creature_template` (`entry`,`patch`) VALUES\n('990646','0','x');") == [2]


def test_an_aura_event_is_found_by_its_script_not_its_spell():
    head = "REPLACE INTO `aura_event_script` (`spell_id`,`eff_index`,`event`,`script_id`,`comment`) VALUES\n"
    assert lines(head + "(1459,0,0,4710090,'x'),\n(1459,0,0,9100005,'x');") == [2]


def test_a_comment_is_found_as_text_and_as_hex():
    head = "INSERT INTO `generic_scripts` VALUES\n"
    assert lines(head + "(1,0,0,'L1-9 applied');") == [2]
    assert lines(head + "(1,0,0,X'%s');" % "L1-9 applied".encode().hex().upper()) == [2]


def test_a_delete_and_the_rows_of_the_lab_command_pass():
    assert lines("DELETE FROM `generic_scripts` WHERE `id` IN\n(4710070, 4710090, 4710091);") == []
    assert lines("INSERT INTO `generic_scripts` VALUES\n(4789001,0,0,80,'Lab: Razorgore done - his exit door open');") == []


def test_check_update_refuses_a_probe_row(tmp_path):
    d = tmp_path / "world"
    d.mkdir()
    f = d / "20260101000000_world.sql"
    f.write_text("-- target: world\n-- migration: 20260101000000_world\n-- generated: 2026-01-01T00:00:00Z\n-- files: x\n"
                 "REPLACE INTO `generic_scripts` (`id`,`delay`) VALUES (4710090,0);\n")
    assert len(cu.check_file(str(f))) == 1


def test_the_shipped_sql_has_no_probe_rows():
    assert [f for p in lr.collect(lr.DEFAULT) for f in lr.check_file(p)] == []
