# SPDX-License-Identifier: GPL-2.0-or-later
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools", "db"))
import areatrigger_scripts_bound as g


def test_scan_finds_legacy_and_class_registrations(tmp_path):
    mod = tmp_path / "modules" / "mod-x"
    mod.mkdir(parents=True)
    (mod / "a.cpp").write_text(
        'void AddSC() {\n  Script* s = new Script;\n  s->Name = "go_other";\n  s->RegisterSelf();\n'
        '  s = new Script;\n  s->Name = "at_one";\n  s->pAreaTrigger = &AT;\n  s->RegisterSelf();\n}\n'
        'class T : public AreaTriggerScript { T() : AreaTriggerScript("at_two") {} };\n'
        'void f() { s->Name = "at_three"; s->pGOHello = &G; s->RegisterSelf(); }\n')
    found, unresolved = g.scan_registered([str(tmp_path / "modules")])
    assert sorted(found) == ["at_one", "at_two"]
    assert unresolved == 0
    assert g.module_of(found["at_one"][0]) == "mod-x"


def test_evaluate_fail_pass_and_warns():
    reg = {"at_a": ["x/core/a.cpp"], "at_b": ["x/core/b.cpp"]}
    scripted = {1: "at_a", 2: "at_b", 3: "at_nocode", 4: "at_a"}
    templates = {1: {"at_a"}, 2: {""}, 3: {"at_nocode"}, 9: {"at_orphan"}}
    rows, warns, fails = g.evaluate(reg, scripted, templates)
    status = {r[0]: r[2] for r in rows}
    assert status[1] == "PASS"
    assert status[2] == "FAIL unbound"
    assert status[3].startswith("WARN bound, no registered")
    assert status[4].startswith("WARN no template row")
    assert len(fails) == 1 and "entry 2" in fails[0]
    assert any("at_orphan" in w for w in warns)


def test_evaluate_all_build_rows_must_be_bound():
    rows, _, fails = g.evaluate({"at_a": ["p"]}, {1: "at_a"}, {1: {"at_a", ""}})
    assert fails


def test_evaluate_cpp_off_modules_pass_by_rows_only(tmp_path):
    mod = tmp_path / "modules" / "mod-x"
    mod.mkdir(parents=True)
    (mod / "rows_cpp_names.txt").write_text("# kept in C++\nat_kept\n")
    src = (mod / "a.cpp").as_posix()
    reg = {"at_rows": [src], "at_none": [src], "at_kept": [src], "at_other": [str(tmp_path.as_posix()) + "/modules/mod-y/b.cpp"]}
    scripted = {1: "at_rows", 2: "at_none", 3: "at_kept", 4: "at_other"}
    templates = {e: {""} for e in scripted}
    rows, _, fails = g.evaluate(reg, scripted, templates, {"mod-x"}, {1, 3, 4})
    status = {r[0]: r[2] for r in rows}
    assert status == {1: "PASS by rows (C++ off)", 2: "FAIL no rows", 3: "FAIL unbound", 4: "FAIL unbound"}
    assert len(fails) == 3
    assert len(g.evaluate(reg, scripted, templates)[2]) == 4


def test_compare_script_names_exemptions():
    ours = {50529: "npc_car_controller"}
    theirs = {15316: "mob_twins_bug", 15517: "boss_ouro", 95010: "tortoise_mercenary_hire",
              50529: "npc_car_controller", 50537: "npc_landing_site"}
    rows, fails = g.compare_script_names("creature_template", ours, theirs)
    st = {r[0]: r[2] for r in rows}
    assert st[15316] == "bound by module world" and st[15517] == "bound by module world"
    assert st[95010] == "excluded"
    assert st[50537] == "FAIL missing" and len(fails) == 1
    assert 50529 not in st


def test_module_world_requires_the_module_bound_names():
    theirs = {15316: "mob_twins_bug", 15317: "mob_twins_bug", 15517: "boss_ouro"}
    rows, fails = g.compare_script_names("creature_template", {}, theirs, module_world=True)
    assert len(fails) == 3 and all(r[2] == "FAIL missing" for r in rows)
    ours = dict(theirs)
    rows, fails = g.compare_script_names("creature_template", ours, theirs, module_world=True)
    assert not rows and not fails
