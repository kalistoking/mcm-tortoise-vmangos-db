#!/usr/bin/env python3
"""The stand-in rows of switched-off modules, cut out of the rows package.

The converted world is a C++ world. The rows that stand in for a content module's scripts live in that module (core
modules/<module>/data/sql/world/*.rows.sql); package files 65, 63, 64 and 66 keep only the rows no module carries. A rows
installation applies them whole, a combined one applies them with this tool.

Whose a row is, in this order: the row file of sql/tortoise_d6 that writes the same key; the module that registers the script
name the statement clears; the creature a script or event id is numbered after (entry*100+n); the event or script that starts
it; the other keys of the same statement; OVERRIDES below. A row nobody owns stops the tool, it is never dropped. Condition and
broadcast text rows that no file claims are inert until referenced and go with any switched-off module.

  standin_rows.py --db-repo <dir> --core-dir <dir> [--off mod-a,mod-b | all] [--no-module] --out <file.sql>

Python 3 standard library only. Exit codes: 0 ok, 2 usage or an unattributed row.
"""
import argparse
import collections
import functools
import glob
import os
import re
import sys

PACKAGE_FILES = ("65_rows_out_of_base.sql", "63_tortoise_d6_rows.sql", "64_tortoise_d6_rows_cpp_covered.sql", "66_rows_absolute_stats.sql")

# names the d6 file headers use for a module folder, and files that name none
MODULE_ALIASES = {"mod-wboss-%s" % n: "mod-event-%s" % n for n in (
    "dark-reaver", "dragons-of-nightmare", "lord-kazzak", "nerubian-overseer", "ostarius", "pompa", "rares", "snowball", "turtlhu")}
FILE_MODULES = {"smite": "mod-deadmines", "hateforge_quarry": "mod-hateforge-quarry"}

# Row files that belong to no module: engine fixes and engine trials. A combined installation applies the fixes (rows for what
# no module carries); the trial stays with the rows installation.
NO_MODULE_FILES = {"deal_damage_rows.sql": True, "ac1_unit_state_whole.sql": False}
NO_MODULE = "(no module)"
TRIAL = "(engine trial)"

# (table, key) -> module, for rows no other rule reaches
OVERRIDES = {
    ("generic_scripts", 3091116): "mod-zulgurub",                    # High Priest Thekal, combat pulse
    ("gameobject_spawn_state", 26188): "mod-deadmines",              # Door Lever, gone once Rhahk'Zor is dead
    ("creature_template_stats", 80852): "mod-stormwind-vaults",
    ("creature_template_stats", 80853): "mod-stormwind-vaults",
}
INERT_TABLES = ("conditions", "broadcast_text")
SHARED = "*"

KEY_COLUMNS = {
    "creature_template": "entry", "creature_template_stats": "entry", "broadcast_text": "entry", "creature": "guid",
    "gameobject": "guid", "gameobject_spawn_state": "guid", "quest_template": "entry", "gossip_menu": "entry",
    "gossip_menu_option": "menu_id", "creature_movement_template": "entry", "gameobject_template": "entry", "creature_spells": "entry",
    "spell_template": "entry", "conditions": "condition_entry", "creature_onkill_reputation": "creature_id", "npc_text": "id",
    "gameobject_requirement": "guid", "script_waypoint": "entry", "script_escort_data": "creature_id",
    "mcm_drop_legacy_script": "script_name",
}
SCRIPT_TABLES = ("creature_ai_events", "creature_ai_scripts", "generic_scripts")


class Unattributed(Exception):
    pass


def statements(text):
    """Split SQL text into statements, dropping comments, honouring quotes."""
    out, cur, quote, i, n = [], [], None, 0, len(text)
    while i < n:
        c = text[i]
        if quote:
            cur.append(c)
            if c == "\\":
                cur.append(text[i + 1])
                i += 2
                continue
            if c == quote:
                quote = None
        elif text.startswith(("-- ", "--\n", "--\r"), i) or c == "#":
            j = text.find("\n", i)
            i = n if j < 0 else j
            continue
        elif text.startswith("/*", i):
            i = text.find("*/", i) + 2
            continue
        elif c in "'\"`":
            quote = c
            cur.append(c)
        elif c == ";":
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    out.append("".join(cur).strip())
    return [s for s in out if s]


def split_top(text):
    """Split at top-level commas."""
    out, cur, quote, depth, i = [], [], None, 0, 0
    while i < len(text):
        c = text[i]
        if quote:
            cur.append(c)
            if c == "\\":
                cur.append(text[i + 1])
                i += 2
                continue
            if c == quote:
                quote = None
        elif c in "'\"`":
            quote = c
            cur.append(c)
        elif c in "()":
            depth += 1 if c == "(" else -1
            cur.append(c)
        elif c == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    out.append("".join(cur).strip())
    return out


def value(token):
    token = token.strip().strip("'\"`")
    return int(token) if re.fullmatch(r"-?\d+", token) else token


class Parsed:
    """One statement as keyed rows. render(keep) gives the statement cut to the kept rows, or None."""

    def __init__(self, text):
        self.text, self.table, self.items, self.keycol = text, None, [], None
        m = re.match(r"(?is)(REPLACE INTO|INSERT IGNORE INTO|INSERT INTO)\s+`?(\w+)`?\s*(\([^)]*\))?\s*VALUES\s*(.*)$", text)
        if m:
            self.table = m.group(2)
            cols = [c.strip(" `\r\n").lower() for c in split_top(m.group(3)[1:-1])] if m.group(3) else []
            self.keycol = KEY_COLUMNS.get(self.table, "id")
            index = cols.index(self.keycol) if self.keycol in cols else 0
            self.head = text[:m.start(4)]
            for tup in split_top(m.group(4)):
                fields = split_top(tup[1:tup.rfind(")")])
                row = dict(zip(cols, (value(f) for f in fields)))
                self.items.append((value(fields[index]), tup, row))
            self.kind = "values"
            return
        m = re.match(r"(?is)(UPDATE|DELETE FROM)\s+`?(\w+)`?.*?\bWHERE\b", text)
        if m:
            self.table = m.group(2)
            self.keycol = KEY_COLUMNS.get(self.table, "id")
            for column in (self.keycol, "entry", "id"):
                k = re.compile(r"(?is)`?\b%s\b`?\s*(?:=\s*('?-?\d+'?)|IN\s*\(([\d\s,'-]+)\))" % column).search(text, m.end())
                if k:
                    break
            if not k:
                raise Unattributed("no key in: %s" % text[:200])
            self.kind = "keys"
            self.span = k.span(2) if k.group(2) else None
            tokens = k.group(2).split(",") if k.group(2) else [k.group(1)]
            self.items = [(value(t), t.strip(), {}) for t in tokens]
            return
        m = re.match(r"(?is)OPTIMIZE TABLE\s+`?(\w+)`?", text)
        if m:
            self.table, self.kind = m.group(1), "table"
            return
        raise Unattributed("statement not understood: %s" % text[:200])

    def render(self, keep):
        if not any(keep):
            return None
        if all(keep):
            return self.text
        kept = [item[1] for item, k in zip(self.items, keep) if k]
        if self.kind == "values":
            return self.head + ",\n".join(kept)
        return self.text[:self.span[0]] + ", ".join(kept) + self.text[self.span[1]:]


def d6_module(path, text):
    stem = os.path.basename(path)[:-len("_as_rows.sql")]
    if stem in FILE_MODULES:
        return FILE_MODULES[stem]
    named = collections.Counter(re.findall(r"mod-[a-z0-9-]*[a-z0-9]", text))
    if not named:
        raise Unattributed("%s names no module" % path)
    name = named.most_common(1)[0][0]
    return MODULE_ALIASES.get(name, name)


def d6_owners(d6_dir):
    """(table, key) -> set of modules, from the per-content row files; and the statements those files write that are not
    keyed rows (module, text), searched for a key no row list shows."""
    owners, loose = collections.defaultdict(set), []
    paths = sorted(glob.glob(os.path.join(d6_dir, "*_as_rows.sql"))) + [os.path.join(d6_dir, n) for n in sorted(NO_MODULE_FILES)]
    for path in paths:
        with open(path, encoding="utf-8", errors="replace") as fh:
            text = fh.read()
        name = os.path.basename(path)
        if name in NO_MODULE_FILES:
            module = NO_MODULE if NO_MODULE_FILES[name] else TRIAL
        else:
            module = d6_module(path, text)
        for stmt in statements(text):
            try:
                parsed = Parsed(stmt)
            except Unattributed:
                loose.append((module, stmt))        # variables, temporary tables, INSERT ... SELECT
                continue
            for key, _, row in parsed.items:
                owners[(parsed.table, key)].add(module)
                if parsed.table == "creature_ai_events" and row.get("creature_id"):
                    owners[("creature_template", row["creature_id"])].add(module)
    return owners, loose


def mentioned(loose, table, key):
    """The modules whose unkeyed statements name both the table and the key."""
    words = [re.compile(r"\b%s\b" % re.escape(str(w))) for w in (table, key)]
    return {module for module, stmt in loose if all(w.search(stmt) for w in words)}


def name_owners(core_dir):
    """script name -> set of modules that register it."""
    register = re.compile(r'(?:Register\w*\s*\(\s*|->Name\s*=\s*|\bScript\s*\(\s*|Script\w*\s*\(\s*)"([A-Za-z0-9_]+)"')
    owners = collections.defaultdict(set)
    for path in glob.glob(os.path.join(core_dir, "modules", "*", "src", "**", "*.cpp"), recursive=True):
        module = os.path.relpath(path, os.path.join(core_dir, "modules")).replace("\\", "/").split("/")[0]
        with open(path, encoding="utf-8", errors="replace") as fh:
            for name in register.findall(fh.read()):
                owners[name].add(module)
    return owners


def attribute(parsed_list, owners, names, loose):
    """Return, per statement, a list of owner sets parallel to its items."""
    result = [[None] * len(p.items) for p in parsed_list]
    known = dict(owners)

    def creature_of(key, row):
        for entry in (row.get("creature_id"), key // 100 if isinstance(key, int) and key > 1000 else None):
            if entry is not None and ("creature_template", entry) in known:
                return known[("creature_template", entry)]
        return None

    starters = collections.defaultdict(set)     # script id -> ids of the rows that start it
    for p in parsed_list:
        for key, _, row in p.items:
            for column in ("action1_script", "action2_script", "action3_script"):
                if row.get(column):
                    starters[("creature_ai_scripts", row[column])].add((p.table, key))
            if row.get("command") == 39:
                for column in ("datalong", "datalong2", "datalong3", "datalong4", "dataint", "dataint2", "dataint3", "dataint4"):
                    if row.get(column):
                        starters[("generic_scripts", row[column])].add((p.table, key))

    for _ in range(3):      # references need their starter attributed first
        for n, p in enumerate(parsed_list):
            for i, (key, text, row) in enumerate(p.items):
                if result[n][i]:
                    continue
                found = OVERRIDES.get((p.table, key))
                found = {found} if found else known.get((p.table, key))
                if not found and p.table in ("spell_template", "mcm_drop_legacy_script"):
                    cleared = re.findall(r"'([A-Za-z]\w+)'", p.text) if p.table == "spell_template" else [key]
                    found = set().union(set(), *(names.get(c, set()) for c in cleared))
                if not found and p.table in ("script_waypoint", "script_escort_data"):     # keyed by the creature
                    found = known.get(("creature_template", key))
                if not found and p.table in SCRIPT_TABLES:
                    found = creature_of(key, row)
                if not found:
                    refs = [known.get(r) for r in starters.get((p.table, key), ())]
                    found = set().union(*[r for r in refs if r]) if any(refs) else None
                if not found:
                    found = mentioned(loose, p.table, key)
                if found:
                    result[n][i] = found
                    known.setdefault((p.table, key), found)
                    if "creature_id" in row:
                        known.setdefault(("creature_template", row["creature_id"]), found)
    unowned = []
    for n, p in enumerate(parsed_list):
        votes = collections.Counter(m for o in result[n] if o for m in o)
        for i, (key, _, _) in enumerate(p.items):
            if result[n][i]:
                continue
            if p.table in INERT_TABLES:
                result[n][i] = {SHARED}
            elif votes:
                result[n][i] = {votes.most_common(1)[0][0]}
            else:
                unowned.append("%s %s: %s" % (p.table, key, " ".join(p.items[i][1].split())[:150]))
    if unowned:
        raise Unattributed("nobody owns %d rows:\n%s" % (len(unowned), "\n".join(unowned)))
    return result


def wanted(owner, off, no_module):
    """off: the switched-off modules, None for every module (the whole package)."""
    if off is None:
        return True
    if owner == {SHARED}:
        return bool(off) or no_module
    return bool(owner & off) or (no_module and NO_MODULE in owner)


@functools.lru_cache(maxsize=None)
def load(db_repo, core_dir):
    """The package statements, the file each is from, and the owners of its rows."""
    package = os.path.join(db_repo, "sql", "rows_package")
    parsed, origin = [], []
    for name in PACKAGE_FILES:
        with open(os.path.join(package, name), encoding="utf-8", newline="") as fh:
            for stmt in statements(fh.read()):
                parsed.append(Parsed(stmt))
                origin.append(name)
    owners, loose = d6_owners(os.path.join(db_repo, "sql", "tortoise_d6"))
    return parsed, origin, attribute(parsed, owners, name_owners(core_dir), loose)


def build(db_repo, core_dir, off, no_module=False):
    """Return (sql text, Counter of rows per owner) for the switched-off modules, plus the no-module fixes if asked."""
    parsed, origin, owned = load(db_repo, core_dir)
    out, counts, last, touched = [], collections.Counter(), None, set()
    for p, sets, source in zip(parsed, owned, origin):
        if p.kind == "table":
            keep_statement = p.text if p.table in touched else None
        else:
            keep = [wanted(o, off, no_module) for o in sets]
            keep_statement = p.render(keep)
            for o, k in zip(sets, keep):
                if k:
                    counts.update(o)
        if keep_statement is None:
            continue
        if source != last:
            out.append("-- from " + source)
            last = source
        out.append(keep_statement + ";")
        touched.add(p.table)
    return "".join(line + "\n" for line in out), counts


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--db-repo", required=True)
    parser.add_argument("--core-dir", required=True)
    parser.add_argument("--off", default="", help="comma list of switched-off module folder names, or all")
    parser.add_argument("--no-module", action="store_true", help="also the rows no module carries (combined selection)")
    parser.add_argument("--out", required=True)
    args = parser.parse_args(argv)
    off = None if args.off == "all" else {m.strip() for m in args.off.split(",") if m.strip()}
    try:
        sql, counts = build(args.db_repo, args.core_dir, off, args.no_module)
    except (Unattributed, OSError) as error:
        print("standin_rows: %s" % error, file=sys.stderr)
        return 2
    with open(args.out, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(sql)
    print("standin rows: %d rows for %d modules" % (sum(counts.values()), len([m for m in counts if m.startswith("mod-")])))
    for module, count in sorted(counts.items()):
        print("  %s %d" % (module, count))
    return 0


if __name__ == "__main__":
    sys.exit(main())
