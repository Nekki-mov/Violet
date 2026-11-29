#!/usr/bin/env python3
import argparse, hashlib, json, os, subprocess, sys
from pathlib import Path

BASE = Path(__file__).resolve().parent
MODULES = {"core":"core", "oracle":"oracle", "charlotte":"access", "iwasawa":"native", "yui":"native", "yuri":"yuri", "ayu":"ayu", "kanon":"access"}
USER_MODULES = [m for m in MODULES if m != "kanon"]

def snapshot(root):
    result = {}
    for p in sorted(root.rglob("*")):
        if p == root / "BUNDLE-MANIFEST.json": continue
        if p.is_symlink() or not (p.is_file() or p.is_dir()):
            raise SystemExit("Unsupported package entry: " + str(p))
        if p.is_file(): result[p.relative_to(root).as_posix()] = hashlib.sha256(p.read_bytes()).hexdigest()
    return result

p = argparse.ArgumentParser(description="Violet modular desktop installer (local candidate)")
g = p.add_mutually_exclusive_group(required=True)
g.add_argument("--component", choices=MODULES, action="append")
g.add_argument("--all", action="store_true", help="all seven user components, excluding Kanon")
g.add_argument("--list", action="store_true")
g.add_argument("--verify", action="store_true")
g.add_argument("--interactive", action="store_true")
p.add_argument("--dry-run", action="store_true")
p.add_argument("--uninstall", action="store_true")
p.add_argument("--theme", choices=["org.kde.breeze.desktop", "org.kde.breezedark.desktop"], help="Ayu only")
p.add_argument("--test-root", type=Path, help="Kanon isolated test only")
a = p.parse_args()
if snapshot(BASE) != json.loads((BASE/"BUNDLE-MANIFEST.json").read_text()):
    raise SystemExit("Bundle integrity mismatch")
print("Violet bundle integrity OK", flush=True)
if a.verify: sys.exit(0)
if a.list:
    for m in MODULES: print(m + (" (system; install separately)" if m == "kanon" else ""))
    sys.exit(0)
if a.interactive:
    print("V I O L E T // COMPONENT SELECTION")
    for i,m in enumerate(USER_MODULES,1): print(f"[{i}] {m}")
    print("[a] All user components  [0] Exit")
    answer = input("Select components (space-separated): ").strip().lower()
    if answer == "0": sys.exit(0)
    if answer == "a": selected = USER_MODULES[:]
    else:
        if not answer or any(x not in [str(i) for i in range(1,len(USER_MODULES)+1)] for x in answer.split()):
            p.error("Invalid selection")
        selected = [USER_MODULES[int(x)-1] for x in answer.split()]
else: selected = USER_MODULES[:] if a.all else a.component
selected = list(dict.fromkeys(selected))
if "kanon" in selected and len(selected) != 1: p.error("Kanon must be managed separately")
if a.test_root and selected != ["kanon"]: p.error("--test-root is Kanon only")
if a.theme and "ayu" not in selected: p.error("--theme requires Ayu")
if os.geteuid() == 0 and (selected != ["kanon"] or a.test_root): p.error("Do not run user components as root")
if selected == ["kanon"] and not a.test_root and not a.dry_run:
    p.error("System-level Kanon activation/removal is not yet validated. Use --test-root for tests.")
# Fixed order for installation, reverse for removal; modules keep their own backups.
selected = [m for m in MODULES if m in selected]
if a.uninstall: selected.reverse()

def invoke(m, dry):
    entry = BASE/"packages"/MODULES[m]/"install.sh"
    args = [str(entry),"--component",m]
    if a.uninstall: args.append("--uninstall")
    if dry: args.append("--dry-run")
    if m == "ayu" and a.theme: args.extend(["--theme",a.theme])
    if m == "kanon" and a.test_root: args.extend(["--test-root",str(a.test_root)])
    print("\n=== " + m.upper() + (" PREFLIGHT" if dry else " APPLY") + " ===",flush=True)
    return subprocess.run(args,cwd=entry.parent).returncode

# Preflight every selected component before applying any of them.
for m in selected:
    if invoke(m,True): raise SystemExit("Preflight failed: " + m + ". No apply phase started.")
if a.dry_run: sys.exit(0)
if a.interactive and input("Apply selected changes? [y/N] ").strip().lower() != "y": sys.exit(0)
completed = []
for m in selected:
    if invoke(m,False):
        raise SystemExit("Stopped at " + m + ". Previous successful operations: " + (", ".join(completed) or "none") + ". No cross-component rollback attempted.")
    completed.append(m)
print("Completed: " + ", ".join(completed))
print("No automatic service restart. Apply session changes explicitly after review.")
