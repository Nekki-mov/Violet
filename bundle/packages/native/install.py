#!/usr/bin/env python3
import argparse, hashlib, json, os, re, shutil, subprocess as sp, tempfile
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument('--component', required=True, choices=['iwasawa','yui'])
p.add_argument('--dry-run', action='store_true')
p.add_argument('--uninstall', action='store_true')
a = p.parse_args()
base = Path(__file__).resolve().parent
home = Path.home()
if os.geteuid() == 0: raise SystemExit('Run as your desktop user, not root.')
def root(var, default):
    x = Path(os.environ.get(var) or home/default)
    if not x.is_absolute(): raise SystemExit(f'{var}: absolute path required')
    return x
D = root('XDG_DATA_HOME','.local/share')
C = root('XDG_CONFIG_HOME','.config')
S = root('XDG_STATE_HOME','.local/state')
def exists(x): return x.exists() or x.is_symlink()
def digest(x): return hashlib.sha256(x.read_bytes()).hexdigest()
def snapshot(x):
    if x.is_symlink(): raise SystemExit(f'Symlink refused: {x}')
    if x.is_file(): return {'':digest(x)}
    out = {}
    for f in x.rglob('*'):
        if f.is_symlink() or not (f.is_file() or f.is_dir()): raise SystemExit(f'Unsupported file: {f}')
        if f.is_file(): out[f.relative_to(x).as_posix()] = digest(f)
    return out
manifest = json.loads((base/'manifest.json').read_text())
if snapshot(base/'payload') != manifest['payload'] or snapshot(base/'source') != manifest['source']:
    raise SystemExit('Package integrity mismatch')
print('Package integrity OK')
name = a.component
src = base/'payload'/name
runtime = D/'violet'/name
if name == 'iwasawa':
    drop = C/'systemd/user/plasma-krunner.service.d/99-iwasawa.conf'
    binary = runtime/'bin/krunner'
else:
    drop = C/'systemd/user/plasma-plasmashell.service.d/99-yui.conf'
    binary = runtime/'plugins/plasma/applets/org.kde.plasma.notifications.so'

def safe_path(path):
    s = str(path)
    if not re.fullmatch(r'/[\w./ -]+', s, re.ASCII): raise SystemExit(f'Unsupported systemd path: {s}')
    return s
if name == 'iwasawa':
    conf = f'[Service]\nExecStart=\nExecStart="{safe_path(binary)}" --daemon\n'
else:
    conf = f'[Service]\nEnvironment="QT_PLUGIN_PATH={safe_path(runtime/"plugins")}"\n'
items = [(src/'runtime',runtime)]
if name == 'yui': items.append((src/'plasmoid',D/'plasma/plasmoids/org.kde.plasma.notifications'))
items.append((conf,drop))
marker = runtime/'.violet-deployment-native'

def expected(s):
    return snapshot(s) if isinstance(s,Path) else {'':hashlib.sha256(s.encode()).hexdigest()}

def identical():
    if not marker.is_file() or marker.is_symlink() or marker.read_text()!=name+'\n': return False
    for s,d in items:
        if not exists(d): return False
        got = snapshot(d)
        if d == runtime: got.pop(marker.name,None)
        if got != expected(s): return False
    return True

for _,d in items: print('Destination:',d)
# Refuse symlinked path components: avoid writing outside requested roots.
for _,d in items:
    for parent in (d,*d.parents):
        if parent.is_symlink(): raise SystemExit(f'Symlink path refused: {parent}')
if a.uninstall:
    if not any(exists(d) for _,d in items): print('Not installed'); raise SystemExit(0)
    if not identical(): raise SystemExit('Unmanaged or modified installation; not removing anything.')
    if a.dry_run: print('Dry run OK: would back up and remove component'); raise SystemExit(0)
    backups=S/'violet/backups'; backups.mkdir(parents=True,exist_ok=True)
    backup=Path(tempfile.mkdtemp(prefix=name+'-',dir=backups)); moved=[]
    try:
        for i,(_,d) in enumerate(reversed(items)):
            dst=backup/f'{i}-{d.name}'
            shutil.move(str(d),str(dst)); moved.append((dst,d))
        (backup/'restore-map.json').write_text(json.dumps([[str(x.name),str(y)] for x,y in moved],indent=2))
    except BaseException:
        for x,y in reversed(moved): shutil.move(str(x),str(y))
        raise
    print('Removed; backup:',backup)
    print('No service restarted. Reload user units and log in again to apply.')
    raise SystemExit(0)

if any(exists(d) for _,d in items):
    if identical(): print('Already installed and identical'); raise SystemExit(0)
    raise SystemExit('Existing unmanaged or modified installation; no changes made.')
if sp.check_output(['dpkg','--print-architecture'],text=True).strip()!=manifest['architecture']:
    raise SystemExit('Architecture mismatch')
for pkg, ver in manifest['versions'].items():
    r=sp.run(['dpkg-query','-W','-f=${Version}',pkg],capture_output=True,text=True)
    if r.returncode or r.stdout != ver: raise SystemExit(f'Version mismatch: {pkg} (expected {ver})')
print('Recorded platform versions OK')
if name=='yui':
    # Never replace a custom plugin search path silently.
    if os.environ.get('QT_PLUGIN_PATH'): raise SystemExit('Existing QT_PLUGIN_PATH; review before installing Yui.')
    for f in (drop.parent.glob('*.conf') if drop.parent.exists() else []):
        if 'QT_PLUGIN_PATH' in f.read_text(): raise SystemExit(f'Conflicting override: {f}')
if a.dry_run: print('Dry run OK. No changes made.'); raise SystemExit(0)
created=[]
try:
    for s,d in items:
        d.parent.mkdir(parents=True,exist_ok=True)
        if isinstance(s,Path):
            d.mkdir(); created.append(d)
            shutil.copytree(s,d,dirs_exist_ok=True)
        else:
            with d.open('x') as f:
                created.append(d); f.write(s)
    marker.write_text(name+'\n')
    if not identical(): raise RuntimeError('Installed content mismatch')
except BaseException:
    for d in reversed(created):
        if d.is_dir(): shutil.rmtree(d)
        else: d.unlink(missing_ok=True)
    raise
print('Installed. No services restarted. Explicitly reload user units and log in again to apply.')
