#!/usr/bin/env python3
from pathlib import Path
import argparse, os, shutil, subprocess, tempfile, hashlib, datetime, sys, json
p=argparse.ArgumentParser()
p.add_argument('--component',required=True,choices=['charlotte','kanon'])
p.add_argument('--dry-run',action='store_true')
p.add_argument('--uninstall',action='store_true')
p.add_argument('--test-root',type=Path,help='Kanon only: existing non-system test directory')
a=p.parse_args()
base=Path(__file__).resolve().parent
name=a.component
payload=base/'payload'/name
marker='.violet-deployment-'+name
shellmarker='.violet-deployment-shell'
def fail(s): raise SystemExit(s)
def exists(p): return p.exists() or p.is_symlink()
def files(p,exclude=()):
    out={}
    for f in p.rglob('*'):
        if f.name in exclude: continue
        if f.is_symlink(): out[str(f.relative_to(p))]='link:'+os.readlink(f)
        elif f.is_file(): out[str(f.relative_to(p))]=hashlib.sha256(f.read_bytes()).hexdigest()
    return out
def ver(pkg): return subprocess.check_output(['dpkg-query','-W','-f=${Version}',pkg],text=True).strip()
def stage_dir(parent):
    parent.mkdir(parents=True,exist_ok=True)
    return Path(tempfile.mkdtemp(prefix='.violet-',dir=parent))
def backup(src,state):
    state.mkdir(parents=True,exist_ok=True)
    b=Path(tempfile.mkdtemp(prefix=name+'-',dir=state))
    shutil.copytree(src,b/src.name,symlinks=True)
    return b

def replace_dir(dst,new):
    # same filesystem swap; restore on failure
    holder=stage_dir(dst.parent)
    old=holder/'old'
    try:
        if exists(dst): dst.rename(old)
        try: new.rename(dst)
        except BaseException:
            if exists(old): old.rename(dst)
            raise
    finally:
        if not exists(old) or exists(dst): shutil.rmtree(holder)

if name=='charlotte':
    if os.geteuid()==0 or a.test_root: fail('Charlotte: run as desktop user, no --test-root')
    data=Path(os.environ.get('XDG_DATA_HOME',str(Path.home()/'.local/share')))
    state=Path(os.environ.get('XDG_STATE_HOME',str(Path.home()/'.local/state')))/'violet/backups'
    stock=Path('/usr/share/plasma/shells/org.kde.plasma.desktop')
    shell=data/'plasma/shells/org.kde.plasma.desktop'
    dst=shell/'contents/lockscreen'
    if exists(shell) and (shell.is_symlink() or not (shell/shellmarker).is_file()):
        fail('Existing unmanaged shell: no changes made. Migration must be explicit.')
else:
    if a.test_root:
        root=a.test_root.resolve(strict=True)
        if not root.is_dir() or not root.name.startswith('test-kanon-') or root.stat().st_uid!=os.getuid() or root==Path('/'):
            fail('Use a fresh mktemp -d directory named test-kanon-*')
        dst=root/'usr/share/sddm/themes/kanon'; state=root/'backups'
        if not dst.resolve().is_relative_to(root) or not state.resolve().is_relative_to(root): fail('Unsafe test path')
    else:
        dst=Path('/usr/share/sddm/themes/kanon'); state=Path('/var/backups/violet')
        if not a.dry_run and os.geteuid()!=0: fail('Kanon system installation requires administrator privileges')
    if exists(dst) and (dst.is_symlink() or not (dst/marker).is_file()): fail('Existing unmanaged Kanon: no changes made.')
print('Component:',name,'Destination:',dst)
expected=json.loads((base/'versions.json').read_text())
if not a.uninstall:
    subprocess.run(['sha256sum','-c','SHA256SUMS'],cwd=base,check=True,stdout=subprocess.DEVNULL)
    for pkg,version in expected[name].items():
        if ver(pkg)!=version: fail('Incompatible package: '+pkg)
    if files(payload)=={}: fail('Empty payload')
    if not a.test_root and not any('Inter' in line.split(',') for line in subprocess.check_output(['fc-list',':','family'],text=True).splitlines()): print('Warning: Inter font not visible; font fallback may change layout')
    print('Integrity and versions OK')
owned=(dst/marker).is_file()
if a.uninstall:
    if not owned:
        print('Not installed by this installer'); sys.exit(0)
    recorded=json.loads((dst/marker).read_text())
    if files(dst,(marker,))!=recorded: fail('Installed files modified: refusing removal')
    if a.dry_run: print('Would back up and remove component'); sys.exit(0)
    if name=='kanon' and not a.test_root: fail('Deactivate Kanon in SDDM first; system removal requires separate review of active configuration.')
    if name=='charlotte':
        if ver('plasma-desktop-data')!=expected[name]['plasma-desktop-data']: fail('Stock shell version changed; review before restoring')
        b=backup(shell,state)
        stage=stage_dir(shell.parent)
        try:
            shutil.copytree(shell,stage/'shell',symlinks=True)
            target=stage/'shell/contents/lockscreen'
            shutil.rmtree(target); shutil.copytree(stock/'contents/lockscreen',target,symlinks=True)
            # Remove local shell only if it is otherwise identical to stock.
            if files(stage/'shell',(shellmarker,))==files(stock):
                shell.rename(stage/'removed')
            else: replace_dir(shell,stage/'shell')
        finally: shutil.rmtree(stage)
    else:
        b=backup(dst,state)
        holder=stage_dir(dst.parent)
        dst.rename(holder/'removed'); shutil.rmtree(holder)
    print('Removed; backup:',b); sys.exit(0)
if owned:
    if files(dst,(marker,))==files(payload): print('Already installed and identical'); sys.exit(0)
    fail('Existing component differs; explicit migration required')
if name=='charlotte' and exists(shell):
    if dst.is_symlink() or files(dst)!=files(stock/'contents/lockscreen'): fail('Existing lockscreen is not stock; refusing overwrite')
if a.dry_run: print('Dry run OK; no changes made'); sys.exit(0)
parent=shell.parent if name=='charlotte' else dst.parent
stage=stage_dir(parent)
try:
    if name=='charlotte':
        new=stage/'shell'
        shutil.copytree(shell if exists(shell) else stock,new,symlinks=True)
        (new/shellmarker).touch()
        target=new/'contents/lockscreen'
        shutil.rmtree(target); shutil.copytree(payload,target)
        (target/marker).write_text(json.dumps(files(payload),sort_keys=True))
        if exists(shell): print('Backup:',backup(shell,state))
        replace_dir(shell,new)
    else:
        new=stage/'theme'; shutil.copytree(payload,new)
        (new/marker).write_text(json.dumps(files(payload),sort_keys=True))
        for d in [new,*new.rglob('*')]: d.chmod(0o755 if d.is_dir() else 0o644)
        replace_dir(dst,new)
finally: shutil.rmtree(stage)
print('Installed. No service restarted and no SDDM activation performed.')
