#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Area-trigger script binding gate.

Tortoise binds C++ area-trigger scripts through scripted_areatrigger(entry, script_name); the vmangos-based core reads
areatrigger_template.script_name only (convert_c7.py copies the names across). This gate reads the ScriptNames that C++
area-trigger scripts register (core scripts and modules) and compares them with the world database.

  FAIL  a name registered by code that has a scripted_areatrigger row is not the script_name of that entry's
        areatrigger_template row(s)
  WARN  a name bound in areatrigger_template that no registered script owns (the core logs "No script found"),
        a scripted_areatrigger entry without a template row, and a scripted name no code registers
        (when scripted_areatrigger is absent only the first kind exists)

With --cpp-off (the content modules that run by rows) a name registered only by those modules is expected to be unbound:
the installer clears it, and the trigger's behaviour comes from rows. Such an entry passes when the world carries an
areatrigger_generic_script row for it or its template starts a database script (script_id); without either it is a FAIL.
A name a module lists in its rows_cpp_names.txt keeps its C++ and must be bound as before.

With --tortoise-db the creature_template and spell_template script names of that database are compared as well: a
Tortoise name that this world does not carry is a FAIL, except the entries in MODULE_BOUND (bound by a module's world
SQL or kept empty by design) and the bot recruiter range (excluded by design), which are reported with their reason.

Usage: areatrigger_scripts_bound.py --db <world> [--host H --port P --user U --password PW]
                                    [--source-roots DIR ...] [--cpp-off mod-a,mod-b] [--tortoise-db <db>]
Exit 1 on FAIL. Prints a table and one JSON line starting with "GATE_JSON ".
"""
import argparse
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mcm_env  # noqa: E402
MYSQL = mcm_env.mysql()

def default_roots():
    core = mcm_env.core_dir()
    return [os.path.join(core, "src", "scripts"), os.path.join(core, "modules")]

# (table, entry) -> reason; these entries are not flagged when the world does not carry the Tortoise name
MODULE_BOUND = {
    ("creature_template", 15316): "bound by module world (ai_name EventAI, script_name empty in the rows world by design)",
    ("creature_template", 15317): "bound by module world (ai_name EventAI, script_name empty in the rows world by design)",
    ("creature_template", 15517): "bound by module world (ai_name EventAI, script_name empty in the rows world by design)",
}
# bot recruiter rows stay excluded from the converted world
EXCLUDED_RANGES = [("creature_template", 95000, 95067, "bot recruiter rows excluded by design")]

NAME_RE = re.compile(r'\bName\s*=\s*"([^"]+)"')
CTOR_RE = re.compile(r'\bAreaTriggerScript\s*\(\s*"([^"]+)"\s*\)')


def scan_registered(roots):
    """Return ({name: [files]}, unresolved count) for every area-trigger script the sources register."""
    found = {}
    unresolved = 0
    for root in roots:
        for dp, dns, fns in os.walk(root):
            dns[:] = [d for d in dns if d not in (".git", "build")]
            for fn in fns:
                if not fn.endswith((".cpp", ".h")):
                    continue
                path = os.path.join(dp, fn)
                try:
                    text = open(path, encoding="utf-8", errors="replace").read()
                except OSError:
                    continue
                if "pAreaTrigger" not in text and "AreaTriggerScript" not in text:
                    continue
                for name, owner in registrations(text):
                    found.setdefault(name, []).append(path.replace("\\", "/"))
                unresolved += len(re.findall(r"pAreaTrigger\s*=", text)) - sum(1 for _ in legacy(text))
    return found, max(unresolved, 0)


def legacy(text):
    """Legacy Script objects: Name = "x" ... pAreaTrigger = ... RegisterSelf."""
    for m in NAME_RE.finditer(text):
        end = text.find("RegisterSelf", m.end())
        seg = text[m.end(): end if end >= 0 else len(text)]
        if "pAreaTrigger" in seg and not NAME_RE.search(seg):
            yield m.group(1)


def registrations(text):
    for n in legacy(text):
        yield n, "legacy"
    for m in CTOR_RE.finditer(text):
        yield m.group(1), "class"


def module_of(path):
    m = re.search(r"/modules/(mod-[^/]+)/", path)
    return m.group(1) if m else "core"


def owners(paths):
    if not paths:
        return "-"
    return ", ".join(sorted({module_of(p) + ":" + os.path.basename(p) for p in paths}))


def mysql(a, db, sql):
    r = subprocess.run([MYSQL, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, "-N", "-B", db],
                       input=sql.encode("utf-8"), capture_output=True)
    if r.returncode != 0:
        raise SystemExit("SQL error: %s" % r.stderr.decode("utf-8", "replace").strip())
    return [l.rstrip("\r").split("\t") for l in r.stdout.decode("utf-8", "replace").splitlines() if l.strip()]


def table_exists(a, table):
    return bool(mysql(a, a.db, "SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='%s'" % table))


def cpp_kept_names(path):
    """The names a module keeps in C++ when its .Cpp is off (rows_cpp_names.txt beside the registering source)."""
    m = re.search(r"^(.*/modules/mod-[^/]+)/", path)
    listing = m and os.path.join(m.group(1), "rows_cpp_names.txt")
    if not listing or not os.path.isfile(listing):
        return set()
    with open(listing, encoding="utf-8") as handle:
        return {line.strip() for line in handle if line.strip() and not line.startswith("#")}


def runs_by_rows(name, paths, cpp_off):
    """True when every module that registers the name has its C++ off and none keeps the name in C++."""
    return all(module_of(p) in cpp_off and name not in cpp_kept_names(p) for p in paths)


def evaluate(registered, scripted, templates, cpp_off=(), rows_entries=()):
    """registered: {name: [files]}; scripted: {entry: name} (may be empty); templates: {id: set of script_name}.
    Returns (rows, warns, fails); a row is (entry, name, status, file)."""
    rows, warns, fails = [], [], []
    for entry in sorted(scripted):
        name = scripted[entry]
        path = registered.get(name)  # list of files or None
        if entry not in templates:
            rows.append((entry, name, "WARN no template row", path))
            warns.append("scripted_areatrigger %s '%s' has no areatrigger_template row" % (entry, name))
            continue
        bound = all(n == name for n in templates[entry])
        if path and not bound and runs_by_rows(name, path, cpp_off):
            if entry in rows_entries:
                rows.append((entry, name, "PASS by rows (C++ off)", path))
            else:
                rows.append((entry, name, "FAIL no rows", path))
                fails.append("entry %s: '%s' of %s runs by rows, but no areatrigger_generic_script row or template "
                             "script_id gives it a behaviour" % (entry, name, owners(path)))
        elif path and not bound:
            rows.append((entry, name, "FAIL unbound", path))
            fails.append("entry %s: '%s' is registered by %s but areatrigger_template carries %s"
                         % (entry, name, owners(path), sorted(templates[entry])))
        elif path:
            rows.append((entry, name, "PASS", path))
        elif bound:
            rows.append((entry, name, "WARN bound, no registered script", None))
            warns.append("entry %s: '%s' is bound but no registered script owns it" % (entry, name))
        else:
            rows.append((entry, name, "WARN not registered, not bound", None))
            warns.append("entry %s: '%s' is neither registered by code nor bound" % (entry, name))
    for tid in sorted(templates):
        for n in sorted(templates[tid]):
            if n and n not in registered and tid not in scripted:
                warns.append("areatrigger_template %s: bound '%s' has no registered script" % (tid, n))
    return rows, warns, fails


def compare_script_names(table, ours, theirs, module_world=False):
    """ours/theirs: {entry: script_name}. Returns (rows, fails); row = (entry, name, status, reason).
    On a module world (module_world=True) the MODULE_BOUND entries are not exempt: they must carry the name."""
    rows, fails = [], []
    for entry in sorted(theirs):
        name = theirs[entry]
        if not name or ours.get(entry) == name:
            continue
        reason = None if module_world else MODULE_BOUND.get((table, entry))
        if reason is None:
            for t, lo, hi, why in EXCLUDED_RANGES:
                if t == table and lo <= entry <= hi:
                    reason = why
        if reason:
            rows.append((entry, name, "bound by module world" if (table, entry) in MODULE_BOUND else "excluded", reason))
        else:
            rows.append((entry, name, "FAIL missing", "ours: %r" % ours.get(entry)))
            fails.append("%s %s: Tortoise '%s', this world %r" % (table, entry, name, ours.get(entry)))
    return rows, fails


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--db", required=True)
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3317)
    ap.add_argument("--user", default="mangos")
    ap.add_argument("--password", default="mangos")
    ap.add_argument("--source-roots", nargs="*", default=None)
    ap.add_argument("--tortoise-db", default=None)
    ap.add_argument("--module-world", action="store_true",
                    help="the world runs the modules: the module-bound creatures must carry their script names")
    ap.add_argument("--cpp-off", default="", help="comma-separated content modules that run by rows")
    a = ap.parse_args(argv)

    a.source_roots = a.source_roots or default_roots()
    roots = [r for r in a.source_roots if os.path.isdir(r)]
    if not roots:
        raise SystemExit("no source root exists: %s" % a.source_roots)
    registered, unresolved = scan_registered(roots)

    scripted = {}
    if table_exists(a, "scripted_areatrigger"):
        scripted = {int(e): n for e, n in mysql(a, a.db, "SELECT entry, script_name FROM scripted_areatrigger")}
    templates = {}
    for tid, n in mysql(a, a.db, "SELECT id, script_name FROM areatrigger_template"):
        templates.setdefault(int(tid), set()).add(n)

    cpp_off = {m for m in a.cpp_off.split(",") if m}
    rows_entries = set()
    if cpp_off:
        rows_entries = {int(i) for i, in mysql(a, a.db, "SELECT id FROM areatrigger_template WHERE script_id<>0")}
        if table_exists(a, "areatrigger_generic_script"):
            rows_entries |= {int(i) for i, in mysql(a, a.db, "SELECT DISTINCT trigger_id FROM areatrigger_generic_script")}
    rows, warns, fails = evaluate(registered, scripted, templates, cpp_off, rows_entries)
    extra = {}
    if a.tortoise_db:
        for table in ("creature_template", "spell_template"):
            ours = {int(e): n for e, n in mysql(a, a.db, "SELECT entry, script_name FROM %s WHERE script_name<>''" % table)}
            theirs = {int(e): n for e, n in mysql(a, a.tortoise_db, "SELECT entry, script_name FROM %s WHERE script_name<>''" % table)}
            r2, f2 = compare_script_names(table, ours, theirs, a.module_world)
            extra[table] = r2
            fails.extend(f2)

    print("areatrigger_scripts_bound: db %s, %d registered area-trigger names (%d pAreaTrigger assignments unresolved), %d scripted entries"
          % (a.db, len(registered), unresolved, len(scripted)))
    print("%-7s %-34s %-34s %s" % ("entry", "script", "status", "registered in"))
    for entry, name, status, path in rows:
        print("%-7s %-34s %-34s %s" % (entry, name, status, owners(path)))
    for table, r2 in extra.items():
        for entry, name, status, reason in r2:
            print("%-7s %-34s %-34s %s %s" % (entry, name, status, table, reason))
    for w in warns:
        print("WARN " + w)
    for f in fails:
        print("FAIL " + f)
    verdict = "FAIL" if fails else "PASS"
    print("GATE_JSON " + json.dumps({
        "gate": "areatrigger_scripts_bound", "db": a.db, "result": verdict, "registered": len(registered),
        "scripted": len(scripted), "fail": fails, "warn": warns,
        "owners": {n: sorted({module_of(p) for p in ps}) for n, ps in registered.items()},
        "unbound": [e for e, n, s, p in rows if s.startswith("FAIL")],
        "module_bound": [[t, e] for t, rr in extra.items() for e, n, s, r in rr if s != "FAIL missing"],
    }))
    print("%s: %d fail, %d warn" % (verdict, len(fails), len(warns)))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
