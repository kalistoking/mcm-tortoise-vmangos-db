"""The boot gate fails on a loader that reads nothing, and the world rows are ones the loader reads."""
import re
from pathlib import Path

import boot_gate

ROOT = Path(__file__).resolve().parents[1]
ALLOW = boot_gate.load_allow_list(str(ROOT / "tools" / "db" / "zero_load_allowlist.tsv"))


def unexplained(lines):
    return boot_gate.classify_lines(boot_gate.zero_load_lines(lines), ALLOW)[1]


def test_empty_skill_line_abilities_is_a_failure():
    lines = ["2026-01-01 00:00:00 >> Loaded 0 skill line abilities. DB table `skill_line_ability` is empty.",
             "2026-01-01 00:00:00 >> Loaded 0 SkillLineAbility MultiMaps Data"]
    assert unexplained(lines) == lines


def test_runtime_and_tortoise_empty_tables_are_accepted():
    lines = [">> Loaded 0 auctions. DB table `auction` is empty.", ">> Table instance_wipes is empty.",
             ">> Loaded 0 start/end game event mails", ">> Loaded `reputation_reward_rate`, table is empty!"]
    assert boot_gate.zero_load_lines(lines) == lines
    assert unexplained(lines) == []


def test_non_zero_loads_are_not_listed():
    assert boot_gate.zero_load_lines([">> Loaded 6770 skill line abilities.", ">> Loaded 10 auctions"]) == []


def test_skill_line_ability_rows_carry_the_loaded_build():
    # ObjectMgr::LoadSkillLineAbility reads `WHERE build=5875`, so any other value is a row the server never sees
    text = (ROOT / "sql" / "base" / "world" / "skill_line_ability.sql").read_text(encoding="utf-8")
    builds = re.findall(r"^\((\d+),(\d+),", text, re.M)
    assert builds
    assert {build for _, build in builds} == {"5875"}
