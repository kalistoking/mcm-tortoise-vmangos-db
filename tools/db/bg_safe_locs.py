#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""battleground safe-loc gate: every WorldSafeLocs id the core's battlegrounds ask for resolves on the server's dbc.

TortoiseWoW's WorldSafeLocs.dbc numbers its locations 1..174; battleground_template (vmangos rows, carried as they are)
and the core's fixed WS/AB/AV graveyard ids use the 1.12 ids. The core module mod-world-safe-locs gives those ids the
dbc's records at startup from `world_safe_locs_alias` (module SQL, staged with the other module SQL). This step reads
the dbc file, applies the alias rows with the core's rules (target must exist, an id that already has a record is
refused) and checks every start point of every battleground_template row (patch rows included) and every fixed
graveyard id. Ids the dbc uses for another place come from `world_safe_locs_map_alias` (id, map the core expects,
target): applied with the core's rules (target must exist and lie on that map) to the core's lookups with a known map only
(the Alterac Valley graveyards and the faction fallback graveyards 10 on map 1 / 4 on map 0). Read-only. Run it on the
staged world (after the module SQL), with the DataDir's WorldSafeLocs.dbc.

Usage: bg_safe_locs.py check --db <staged world> --dbc <DataDir>/dbc/WorldSafeLocs.dbc [--port 3317]
Exit 1 when a start point or a fixed graveyard id does not resolve, or resolves to a record on another map.
"""
import argparse, os, struct, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mcm_env  # noqa: E402

MYSQL = mcm_env.mysql()

# the core's fixed ids (BattleGroundWS.h, BattleGroundAB.h/.cpp, BattleGroundAV.h/.cpp) by battleground map
CORE_IDS = {
    "Warsong Gulch": (489, [769, 770, 771, 772]),
    "Arathi Basin": (529, [890, 889, 895, 894, 893, 897, 896, 898, 899]),
    "Alterac Valley": (30, [611, 610, 751, 689, 729, 749, 690, 750, 169]),
}
# the core's lookups that go through McmWorldSafeLocOnMap(id, map): (label, map, ids)
MAP_LOOKUPS = [
    ("Alterac Valley", 30, [751, 689, 729, 169, 749, 690, 750, 611, 610]),
    ("Fallback graveyard (Horde)", 1, [10]),
    ("Fallback graveyard (Alliance)", 0, [4]),
]
TEMPLATE_MAP = {1: 30, 2: 489, 3: 529, 4: 26}


def q(a, sql):
    r = subprocess.run([MYSQL, "-h" + a.host, "-P" + str(a.port), "-u" + a.user, "--default-character-set=utf8mb4", "-p" + a.password, "-N", "-B", a.db],
                       input=sql.encode("utf-8"), capture_output=True)
    if r.returncode != 0:
        raise SystemExit("SQL error: %s\n%s" % (r.stderr.decode("utf-8", "replace").strip(), sql))
    return [l.rstrip("\r").split("\t") for l in r.stdout.decode("utf-8", "replace").splitlines() if l.strip()]


def read_dbc(path):
    data = open(path, "rb").read()
    magic, count, _fields, size, _strings = struct.unpack("<4s4I", data[:20])
    if magic != b"WDBC":
        raise SystemExit("not a dbc file: %s" % path)
    store = {}
    for i in range(count):
        rid, mapid, x, y, z = struct.unpack("<IIfff", data[20 + i * size:40 + i * size])
        store[rid] = (rid, mapid, x, y, z)
    return store


def check(a):
    store = read_dbc(a.dbc)
    print("dbc %s: %d records, ids %d..%d" % (a.dbc, len(store), min(store), max(store)))
    have_alias = q(a, "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() "
                      "AND table_name = 'world_safe_locs_alias'")[0][0] != "0"
    added = refused = 0
    if have_alias:
        for aid, tid in q(a, "SELECT `id`, `target_id` FROM `world_safe_locs_alias` ORDER BY `id`"):
            aid, tid = int(aid), int(tid)
            if tid in store and aid not in store:
                store[aid] = store[tid]
                added += 1
            else:
                refused += 1
                print("alias %d -> %d refused (target missing or id taken)" % (aid, tid))
    print("world_safe_locs_alias: %s, %d added, %d refused" % ("present" if have_alias else "ABSENT", added, refused))
    have_map_alias = q(a, "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() "
                          "AND table_name = 'world_safe_locs_map_alias'")[0][0] != "0"
    map_alias = {}
    added = refused = 0
    if have_map_alias:
        for aid, mid, tid in q(a, "SELECT `id`, `map_id`, `target_id` FROM `world_safe_locs_map_alias` ORDER BY `id`, `map_id`"):
            aid, mid, tid = int(aid), int(mid), int(tid)
            if tid in store and store[tid][1] == mid:
                map_alias[(aid, mid)] = store[tid]
                added += 1
            else:
                refused += 1
                print("map alias %d on map %d -> %d refused (target missing or on another map)" % (aid, mid, tid))
    print("world_safe_locs_map_alias: %s, %d added, %d refused" % ("present" if have_map_alias else "ABSENT", added, refused))
    on_map = {(sid, mapid) for _n, mapid, ids in MAP_LOOKUPS for sid in ids}
    bad = 0
    for bid, patch, sa, sh in q(a, "SELECT `id`, `patch`, `alliance_start_location`, `horde_start_location` "
                                  "FROM `battleground_template` ORDER BY `id`, `patch`"):
        bid = int(bid)
        for side, sid in (("alliance", int(sa)), ("horde", int(sh))):
            e = store.get(sid)
            want = TEMPLATE_MAP.get(bid)
            ok = e is not None and (want is None or e[1] == want)
            print("template %d patch %s %s start %d: %s%s" % (bid, patch, side, sid,
                  "dbc %d map %d (%.1f, %.1f, %.1f)" % e if e else "MISSING", "" if ok else "  <-- FAIL"))
            bad += not ok
    checks = [(name, mapid, ids) for name, (mapid, ids) in CORE_IDS.items()]
    checks += [(name, mapid, ids) for name, mapid, ids in MAP_LOOKUPS if name not in CORE_IDS]
    for name, mapid, ids in checks:
        for sid in ids:
            e = map_alias.get((sid, mapid)) if (sid, mapid) in on_map else None
            e = e or store.get(sid)
            ok = e is not None and e[1] == mapid
            print("%s graveyard/start %d: %s%s" % (name, sid, "dbc %d map %d" % e[:2] if e else "MISSING",
                                                   "" if ok else "  <-- FAIL"))
            bad += not ok
    print("bg_safe_locs: %s" % ("PASS" if bad == 0 else "FAIL (%d)" % bad))
    return 0 if bad == 0 else 1


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("mode", choices=["check"])
    ap.add_argument("--db", required=True)
    ap.add_argument("--dbc", required=True, help="the server DataDir's dbc/WorldSafeLocs.dbc")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3317)
    ap.add_argument("--user", default="mangos")
    ap.add_argument("--password", default="mangos")
    a = ap.parse_args(argv)
    return check(a)


if __name__ == "__main__":
    sys.exit(main())
