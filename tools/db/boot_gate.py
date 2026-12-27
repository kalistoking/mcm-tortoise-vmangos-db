#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""C0: boot-gate a converted world database on a mangosd binary.

Starts a temporary mangosd against --db using a copy of --conf-template with its own logs
directory and world port, waits for "World initialized.", counts load lines and errors, then
stops the process. Does not modify the template or the DB.

Usage:
  python tools/db/boot_gate.py --db mcm_dbconv \
    --mangosd /opt/mcm/server-mcm/bin/mangosd \
    --conf-template /opt/mcm/server-mcm/etc/mangosd.conf \
    --work-dir /tmp/mcm-boot-gate --port 8115 --data-dir /opt/mcm/data
"""
from __future__ import annotations

import argparse
from collections import Counter
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path


def required_runtime_files(platform: str = sys.platform) -> tuple:
    """Patterns, one per needed library, that must each match a file beside mangosd.

    A pattern may list alternatives separated by "|". The MySQL client library is
    libmysql.dll or libmariadb*.dll (package-manager builds); exists on Windows only."""
    return ("libmysql.dll|libmariadb*.dll",) if platform == "win32" else ()


def runtime_file_present(directory: Path, spec: str) -> bool:
    return any(any(True for _ in directory.glob(alt)) for alt in spec.split("|"))


def set_conf_key(lines: list[str], key: str, value: str) -> list[str]:
    pat = re.compile(r"^\s*" + re.escape(key) + r"\s*=")
    out = []
    found = False
    for line in lines:
        if pat.match(line):
            out.append(f"{key} = {value}")
            found = True
        else:
            out.append(line)
    if not found:
        out.append(f"{key} = {value}")
    return out


def load_allow_list(path: str):
    """[(compiled regex, class, reason)]; blank lines and lines starting with # are skipped."""
    rules = []
    p = Path(path)
    if not p.is_file():
        return rules
    for raw in p.read_text(encoding="utf-8").splitlines():
        if not raw.strip() or raw.lstrip().startswith("#"):
            continue
        cols = raw.split("\t")
        if len(cols) < 3 or not cols[2].strip():
            raise SystemExit(f"allow-list line without a reason: {raw[:80]}")
        rules.append((re.compile(cols[0]), cols[1], cols[2]))
    return rules


def classify_lines(lines, rules):
    """(explained {class: count}, unexplained [line]): a line is explained by the first rule whose regex finds it."""
    explained: dict = {}
    unexplained = []
    for ln in lines:
        hit = next((r for r in rules if r[0].search(ln)), None)
        if hit:
            explained[hit[1]] = explained.get(hit[1], 0) + 1
        else:
            unexplained.append(ln)
    return explained, unexplained


# A loader that found nothing: ">> Loaded 0 ...", "Loaded 0 ..." or ">> ... is empty". A table which has rows and loads none
# (a filter that no row passes) prints exactly this and no ERROR, so it needs its own gate.
ZERO_LOAD_RE = re.compile(r"\bLoaded 0\b|>>.*\bis empty\b")


# The core prints the same count line for every script table; only the header
# above it names the table.
SCRIPT_TABLE_RE = re.compile(r"\b(\w+_scripts) :\s*$")


def zero_load_lines(lines):
    found, table = [], ""
    for ln in lines:
        header = SCRIPT_TABLE_RE.search(ln)
        if header:
            table = header.group(1)
        if ZERO_LOAD_RE.search(ln):
            if table and "Loaded 0 script definitions" in ln:
                ln = f"{ln} [{table}]"
            found.append(ln)
    return found


STOCK_ALLOW_LIST = Path(__file__).with_name("stock_boot_allowlist.tsv")
STOCK_WARNING_ALLOW_LIST = Path(__file__).with_name("stock_warning_allowlist.tsv")


def read_text(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def main() -> int:
    ap = argparse.ArgumentParser(description="C0 boot gate")
    ap.add_argument("--db", required=True, help="converted world database name")
    ap.add_argument("--conf-template", required=True, help="mangosd.conf template to copy")
    ap.add_argument("--mangosd", required=True, help="mangosd executable")
    ap.add_argument("--work-dir", required=True, help="scratch directory for conf/logs")
    ap.add_argument("--port", type=int, default=8115, help="temporary WorldServerPort")
    ap.add_argument("--host", default=os.environ.get("MCM_DB_HOST", "127.0.0.1"))
    ap.add_argument("--db-port", type=int, default=int(os.environ.get("MCM_DB_PORT", "3317")))
    ap.add_argument("--user", default=os.environ.get("MCM_DB_USER", "mangos"))
    ap.add_argument("--password", default=os.environ.get("MCM_DB_PASSWORD", "mangos"))
    ap.add_argument("--data-dir", default="", help="override DataDir in the generated config")
    ap.add_argument("--wait", type=int, default=120, help="seconds to wait for World initialized.")
    ap.add_argument("--max-errors", type=int, default=0, help="allowed unexplained ERROR lines (-1 = report only)")
    ap.add_argument("--allow-list", default=str(Path(__file__).with_name("boot_allowlist.tsv")),
                    help="TSV: regex, class, reason (one line each); an ERROR line matching a regex is explained, not counted against --max-errors")
    ap.add_argument("--max-warnings", type=int, default=-1,
                    help="allowed unexplained warning-level DBErrors.log lines (-1 = report only)")
    ap.add_argument("--warning-allow-list", default=str(Path(__file__).with_name("warning_allowlist.tsv")),
                    help="TSV: regex, class, reason; a non-ERROR DBErrors.log line matching a regex is explained")
    ap.add_argument("--max-zero-loads", type=int, default=None,
                    help="allowed unexplained load lines that loaded nothing (-1 = report only; default 0, with --stock -1)")
    ap.add_argument("--zero-allow-list", default=str(Path(__file__).with_name("zero_load_allowlist.tsv")),
                    help="TSV: regex, class, reason; a zero load matching a regex is legitimately empty")
    ap.add_argument("--stock", action="store_true",
                    help="the world is the stock route (vmangos base + rows package): also explain the lines of stock_boot_allowlist.tsv / stock_warning_allowlist.tsv")
    ap.add_argument("--stall", type=int, default=60,
                    help="give up after this many seconds with no console output and no Server.log")
    ap.add_argument("--out", default="", help="markdown report path")
    ap.add_argument("--json-out", default="", help="JSON report path")
    args = ap.parse_args()
    if args.max_zero_loads is None:
        # the accept list is written from Tortoise's data; a stock world is another data set
        args.max_zero_loads = -1 if args.stock else 0

    work = Path(args.work_dir)
    logs = work / "logs"
    logs.mkdir(parents=True, exist_ok=True)
    # the core appends; lines of an earlier run in the same work dir would read as this boot
    for old_log in logs.glob("*.log"):
        old_log.unlink()
    template = Path(args.conf_template)
    if not template.is_file():
        print(f"ERROR: config template not found: {template}", file=sys.stderr)
        return 2
    mangosd = Path(args.mangosd)
    if not mangosd.is_file():
        print(f"ERROR: mangosd not found: {mangosd}", file=sys.stderr)
        return 2

    lines = template.read_text(encoding="utf-8").splitlines()
    info = '"' + ";".join([args.host, str(args.db_port), args.user, args.password, args.db]) + '"'
    lines = set_conf_key(lines, "WorldDatabase.Info", info)
    lines = set_conf_key(lines, "WorldServerPort", str(args.port))
    lines = set_conf_key(lines, "LogsDir", '"' + str(logs).replace("\\", "/") + '"')
    lines = set_conf_key(lines, "LogFile.TimeStamp", "0")
    lines = set_conf_key(lines, "LogFile.Basic", '"Server.log"')
    lines = set_conf_key(lines, "SOAP.Enabled", "0")
    if args.data_dir:
        lines = set_conf_key(lines, "DataDir", '"' + args.data_dir.replace("\\", "/") + '"')
    conf = work / "mangosd.gate.conf"
    conf.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")

    # mangosd reads its module configs from <directory of the -c file>/modules/. Without them it logs the error
    # before any log file or banner exists and then waits for a key press: no output, no logs, never exits.
    # So the template's modules/ directory is copied next to the generated config.
    tpl_modules = template.resolve().parent / "modules"
    if tpl_modules.is_dir():
        shutil.copytree(tpl_modules, work / "modules", dirs_exist_ok=True)
    else:
        print(f"WARNING: no modules/ directory beside the config template {template}; "
              "mangosd will wait silently for a key press if it needs module configs", file=sys.stderr)
    # The bots module reads aiplayerbot.conf from the directory of the -c file; without it the module reports "AI Playerbot is
    # Disabled" and logs an error about its account registry on every gate boot. The one beside the template is copied too.
    tpl_bots = template.resolve().parent / "aiplayerbot.conf"
    if tpl_bots.is_file():
        shutil.copy2(tpl_bots, work / "aiplayerbot.conf")
    missing_dlls = [n for n in required_runtime_files() if not runtime_file_present(mangosd.parent, n)]
    if missing_dlls:
        print(f"ERROR: {', '.join(missing_dlls)} missing next to {mangosd}", file=sys.stderr)
        return 2

    # cwd stays the binary directory so the dynamic modules resolve beside it.
    try:
        conf_arg = os.path.relpath(str(conf), str(mangosd.parent.resolve()))
    except ValueError:  # another drive: no relative form exists
        conf_arg = str(conf)

    console_log = work / "console.log"
    env = os.environ.copy()
    # Do not leak the DB password into the log; the config file necessarily carries it (temp dir).
    started = time.time()
    with open(console_log, "wb") as con_fh:
        proc = subprocess.Popen(
            [str(mangosd), "-c", conf_arg],
            cwd=str(mangosd.parent),
            stdin=subprocess.PIPE,
            stdout=con_fh,
            stderr=subprocess.STDOUT,
            env=env,
        )
        booted = False
        stalled = False
        log_path = logs / "Server.log"
        deadline = started + args.wait
        while time.time() < deadline:
            if log_path.exists() and "World initialized." in read_text(log_path):
                booted = True
                break
            if proc.poll() is not None:
                break
            if time.time() - started > args.stall and not log_path.exists() and console_log.stat().st_size == 0:
                stalled = True
                break
            time.sleep(0.5)
        time.sleep(1.0)
        elapsed = time.time() - started
        if proc.poll() is None:
            if os.name == "nt":
                proc.terminate()
            else:
                proc.send_signal(signal.SIGTERM)
            try:
                proc.wait(timeout=15)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait(timeout=5)
        rc = proc.returncode

    log_text = ""
    for cand in sorted(logs.glob("*Server*.log")) + sorted(logs.glob("server_*.log")):
        if cand.exists():
            log_text += read_text(cand) + "\n"
    if not log_text.strip():
        log_text = read_text(console_log)

    log_lines = log_text.splitlines()
    initialized = [ln for ln in log_lines if "World initialized." in ln]
    errors = [ln for ln in log_lines if re.search(r"\bERROR\b|\bERROR:", ln)]
    loaded_dyn = [ln for ln in log_lines if "Loaded dynamic module" in ln]
    loaded_summary = [ln for ln in log_lines if re.search(r"\bLoaded\b", ln)]
    arrow_loaded = [ln for ln in log_lines if ">> Loaded" in ln]
    mod_lines = [ln for ln in log_lines if "[mod-tortoise-db-scripts]" in ln]
    error_unique = []
    seen = set()
    for ln in errors:
        if ln not in seen:
            seen.add(ln)
            error_unique.append(ln)

    allow = load_allow_list(args.allow_list)
    if args.stock:
        allow = allow + load_allow_list(str(STOCK_ALLOW_LIST))
    explained, unexplained = classify_lines(errors, allow)
    unexplained_unique = list(dict.fromkeys(unexplained))

    warn_lines = []
    dberr = logs / "DBErrors.log"
    if dberr.is_file():
        warn_lines = [ln for ln in read_text(dberr).splitlines()
                      if ln.strip() and not re.search(r"\bERROR\b|\bERROR:", ln)]
    warn_allow = load_allow_list(args.warning_allow_list)
    if args.stock:
        warn_allow = warn_allow + load_allow_list(str(STOCK_WARNING_ALLOW_LIST))
    warn_explained, warn_unexplained = classify_lines(warn_lines, warn_allow)
    warn_unexplained_classes = Counter(re.sub(r"\d+(?:\.\d+)?", "N", re.sub(r"^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d ", "", ln))
                                       for ln in warn_unexplained)

    zero_lines = zero_load_lines(log_lines)
    zero_explained, zero_unexplained = classify_lines(zero_lines, load_allow_list(args.zero_allow_list))

    report = {
        "db": args.db,
        "mangosd": str(mangosd),
        "conf": str(conf),
        "work_dir": str(work),
        "port": args.port,
        "booted": bool(booted),
        "stalled": bool(stalled),
        "elapsed_seconds": round(elapsed, 1),
        "process_returncode": rc,
        "world_initialized_lines": initialized,
        "error_count": len(errors),
        "unique_error_count": len(error_unique),
        "explained_error_count": len(errors) - len(unexplained),
        "explained_by_class": explained,
        "unexplained_error_count": len(unexplained),
        "unexplained_unique_count": len(unexplained_unique),
        "first_unexplained": unexplained_unique[:20],
        "warning_count": len(warn_lines),
        "explained_warning_count": len(warn_lines) - len(warn_unexplained),
        "explained_warnings_by_class": warn_explained,
        "unexplained_warning_count": len(warn_unexplained),
        "unexplained_warning_classes": len(warn_unexplained_classes),
        "top_unexplained_warning_classes": warn_unexplained_classes.most_common(20),
        "zero_load_count": len(zero_lines),
        "explained_zero_loads_by_class": zero_explained,
        "unexplained_zero_load_count": len(zero_unexplained),
        "unexplained_zero_loads": zero_unexplained,
        "loaded_dynamic_modules": loaded_dyn,
        "loaded_line_count": len(loaded_summary),
        "arrow_loaded_line_count": len(arrow_loaded),
        "mod_tortoise_db_scripts_lines": mod_lines,
        "first_errors": error_unique[:20],
        "log_files": [str(p) for p in sorted(logs.glob("*.log"))],
    }
    md = [
        f"# C0 boot gate: `{args.db}`",
        "",
        f"- mangosd: `{mangosd}` (cwd `{mangosd.parent}`), temp conf `{conf}`, port {args.port}",
        f"- booted: **{'YES' if booted else 'NO'}** in {elapsed:.1f}s (process rc {rc})",
        *([f"- STALLED: no console output and no Server.log within {args.stall}s; check modules/ configs beside the "
           "generated conf and the DLLs beside mangosd.exe"] if stalled else []),
        f"- World initialized lines: {len(initialized)}",
        f"- Loaded dynamic modules: {len(loaded_dyn)}"
        + (": " + "; ".join(x.strip() for x in loaded_dyn) if loaded_dyn else ""),
        f"- load lines: `>> Loaded` {len(arrow_loaded)}, `Loaded` total {len(loaded_summary)}, "
        f"`[mod-tortoise-db-scripts]` {len(mod_lines)}",
        f"- ERROR lines: {len(errors)} ({len(error_unique)} unique), explained by the allow-list {len(errors) - len(unexplained)}"
        + (" (" + ", ".join(f"{k} {v}" for k, v in sorted(explained.items())) + ")" if explained else "")
        + f", **unexplained {len(unexplained)}** ({len(unexplained_unique)} unique)",
        f"- warning lines (DBErrors.log, not ERROR): {len(warn_lines)}, explained by the warning allow-list "
        f"{len(warn_lines) - len(warn_unexplained)}, **unexplained {len(warn_unexplained)}** in {len(warn_unexplained_classes)} classes",
        f"- loads of nothing: {len(zero_lines)}, explained by the zero-load allow-list {len(zero_lines) - len(zero_unexplained)}, "
        f"**unexplained {len(zero_unexplained)}**",
        "",
    ]
    if zero_unexplained:
        md += ["## Unexplained loads of nothing", "", "```text", *zero_unexplained, "```", ""]
    if warn_unexplained_classes:
        md += ["## Unexplained warning classes (top 10)", "", "```text"]
        md += [f"{n:5d}  {c[:150]}" for c, n in warn_unexplained_classes.most_common(10)]
        md += ["```", ""]
    if unexplained_unique:
        md += ["## First unexplained errors (unique, max 20)", ""]
        md += ["```text", *unexplained_unique[:20], "```", ""]
    if mod_lines:
        md += ["## mod-tortoise-db-scripts lines", "", "```text", *mod_lines[:10], "```", ""]
    md += [f"Logs kept in `{logs}` (console: `{console_log}`).", ""]
    text = "\n".join(md)
    if args.out:
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out).write_text(text, encoding="utf-8", newline="\n")
    if args.json_out:
        Path(args.json_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json_out).write_text(json.dumps(report, indent=2), encoding="utf-8", newline="\n")
    print(text)
    if not booted:
        return 1
    if args.max_errors >= 0 and len(unexplained) > args.max_errors:
        return 1
    if args.max_warnings >= 0 and len(warn_unexplained) > args.max_warnings:
        return 1
    if args.max_zero_loads >= 0 and len(zero_unexplained) > args.max_zero_loads:
        return 1
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:  # noqa: BLE001
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1)
