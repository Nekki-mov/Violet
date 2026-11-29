#!/usr/bin/env python3
import argparse, hashlib, json, os, shutil, subprocess as sp, tempfile
from pathlib import Path

def exists(p): return p.exists() or p.is_symlink()
def fail(msg): raise SystemExit(msg)
def safe(p):
    for q in (p,*p.parents):
        if q.is_symlink(): fail('Symlink path refused: '+str(q))
def snapshot(p):
    if p.is_symlink(): fail('Symlink refused: '+str(p))
    if p.is_file(): return {'':hashlib.sha256(p.read_bytes()).hexdigest()}
    if not p.is_dir(): fail('Missing directory: '+str(p))
    result={}
    for f in p.rglob('*'):
        if f.is_symlink() or not (f.is_dir() or f.is_file()): fail('Unsupported file: '+str(f))
        if f.is_file(): result[f.relative_to(p).as_posix()]=hashlib.sha256(f.read_bytes()).hexdigest()
    return result
def version(pkg): return sp.check_output(['dpkg-query','-W','-f=${Version}',pkg],text=True).strip()
def copy(src,dst):
    if src.is_dir(): shutil.copytree(src,dst)
    else: shutil.copy2(src,dst)

p=argparse.ArgumentParser()
p.add_argument('--component',required=True,choices=['core'])
p.add_argument('--dry-run',action='store_true')
p.add_argument('--uninstall',action='store_true')
a=p.parse_args()
if os.geteuid()==0: fail('Run as desktop user, not root.')
os.umask(0o077)
base=Path(__file__).resolve().parent
m=json.loads((base/'manifest.json').read_text())
if snapshot(base/'payload')!=m['payload']: fail('Package integrity mismatch')
def xdg(key,default):
    p=Path(os.environ.get(key) or str(Path.home()/default))
    if not p.is_absolute() or '..' in p.parts: fail('Invalid XDG path: '+str(p))
    return p
D=xdg('XDG_DATA_HOME','.local/share'); S=xdg('XDG_STATE_HOME','.local/state')
rels=[f'plasma/plasmoids/org.violet.{name}' for name in ('clock','music','telemetry','workspaces')]+['color-schemes/VioletNoir.colors','icons/violet-dango.svg','icons/violet-oracle.svg']
items=[(base/'payload'/r,D/r) for r in rels]
receipt=D/'violet/core/receipt.json'
state=S/'violet/backups'
for _,d in items: safe(d); print('Destination:',d)
for d in (receipt,state): safe(d)
expected=json.dumps({'component':'core','files':m['payload']},sort_keys=True)+'\n'
def identical():
    return receipt.is_file() and receipt.read_text()==expected and all(exists(d) and snapshot(s)==snapshot(d) for s,d in items)
if a.uninstall:
    if not exists(receipt) and not any(exists(d) for _,d in items): print('Not installed'); raise SystemExit(0)
    if not identical(): fail('Unmanaged or modified Core; refusing removal.')
else:
    if exists(receipt) or any(exists(d) for _,d in items):
        if identical(): print('Already installed and identical'); raise SystemExit(0)
        fail('Existing unmanaged or modified Core assets; no changes made.')
    for k,v in m['versions'].items():
        if version(k)!=v: fail('Version mismatch: '+k)
    print('Integrity and versions OK')
if a.dry_run: print('Dry run OK. No changes made.'); raise SystemExit(0)
# All new files are staged on the destination filesystem; originals retained for rollback.
holders=[]; changes=[]
try:
    if a.uninstall:
        state.mkdir(parents=True,exist_ok=True)
        backup=Path(tempfile.mkdtemp(prefix='core-',dir=state))
        for r,(_,d) in zip(rels,items):
            dest=backup/'data'/r; dest.parent.mkdir(parents=True,exist_ok=True); copy(d,dest)
        shutil.copy2(receipt,backup/'receipt.json')
        (backup/'restore-map.json').write_text(json.dumps({'data_root':str(D),'paths':rels},indent=2)+'\n')
    prepared=[]
    for src,dst in items+[(None,receipt)]:
        dst.parent.mkdir(parents=True,exist_ok=True)
        h=Path(tempfile.mkdtemp(prefix='.violet-core-',dir=dst.parent)); holders.append(h)
        if not a.uninstall:
            if src is None: (h/'new').write_text(expected)
            else: copy(src,h/'new')
        prepared.append((dst,h))
    for dst,h in prepared:
        old=h/'old'; existed=exists(dst)
        if existed:
            if not a.uninstall: fail('Destination appeared during install: '+str(dst))
            dst.rename(old)
        changes.append((dst,old,existed))
        if not a.uninstall: (h/'new').rename(dst)
except BaseException:
    for dst,old,existed in reversed(changes):
        if exists(dst):
            if dst.is_dir(): shutil.rmtree(dst)
            else: dst.unlink()
        if existed: old.rename(dst)
    raise
finally:
    for h in holders: shutil.rmtree(h)
print('Removed; backup: '+str(backup) if a.uninstall else 'Core assets installed.')
print('No panel layout, theme, font, cursor or service configuration changed.')
