#!/usr/bin/env python3
from pathlib import Path
import argparse, os, shutil, tempfile, subprocess as sp, hashlib, json, re
p=argparse.ArgumentParser()
p.add_argument('--component',required=True,choices=['yuri'])
p.add_argument('--dry-run',action='store_true')
p.add_argument('--uninstall',action='store_true')
a=p.parse_args()
if os.geteuid()==0: raise SystemExit('Run as desktop user, not root.')
os.umask(0o077)
base=Path(__file__).resolve().parent
m=json.loads((base/'manifest.json').read_text())
def fail(s): raise SystemExit(s)
def exists(p): return p.exists() or p.is_symlink()
def snap(p,exclude=()):
    if p.is_symlink(): return {'':'link:'+os.readlink(p)}
    if p.is_file(): return {'':hashlib.sha256(p.read_bytes()).hexdigest()}
    out={}
    for f in p.rglob('*'):
        if f.relative_to(p).as_posix() in exclude: continue
        if f.is_symlink(): out[f.relative_to(p).as_posix()]='link:'+os.readlink(f)
        elif f.is_file(): out[f.relative_to(p).as_posix()]=hashlib.sha256(f.read_bytes()).hexdigest()
        elif not f.is_dir(): fail('Unsupported file: '+str(f))
    return out
if snap(base/'payload')!=m['payload'] or snap(base/'source')!=m['source']: fail('Package integrity mismatch')
def xdg(key,default):
    q=Path(os.environ.get(key) or str(Path.home()/default))
    if not q.is_absolute(): fail('XDG path must be absolute')
    return q
D=xdg('XDG_DATA_HOME','.local/share'); C=xdg('XDG_CONFIG_HOME','.config'); S=xdg('XDG_STATE_HOME','.local/state')
stock=Path('/usr/share/plasma/shells/org.kde.plasma.desktop')
shell=D/'plasma/shells/org.kde.plasma.desktop'; osd=shell/'contents/osd'
run=D/'violet/yuri'; drop=C/'systemd/user/plasma-plasmashell.service.d/98-yuri-acrylic.conf'
sm='.violet-deployment-shell'; marker='.violet-deployment-yuri'
for q in [shell,osd,run,drop,S/'violet/backups']:
    for v in (q,*q.parents):
        if v.is_symlink(): fail('Symlink path refused: '+str(v))
if exists(shell) and not (shell/sm).is_file(): fail('Existing unmanaged shell: explicit migration required.')
qml=str(run/'qml')
if not re.fullmatch(r'/[\w./ -]+',qml,re.ASCII): fail('Unsupported systemd path: '+qml)
conf='[Service]\nEnvironment="QML_IMPORT_PATH='+qml+'"\n'
source=base/'payload'
def ver(pkg): return sp.check_output(['dpkg-query','-W','-f=${Version}',pkg],text=True).strip()
if not a.uninstall:
    if sp.check_output(['dpkg','--print-architecture'],text=True).strip()!=m['architecture']: fail('Architecture mismatch')
    for k,v in m['versions'].items():
        if ver(k)!=v: fail('Version mismatch: '+k)
    print('Integrity and versions OK')
owned=(osd/marker).is_file()
def identical():
    return (owned and (osd/marker).read_text()=='yuri\n' and snap(osd,(marker,))==snap(source/'osd') and run.is_dir() and snap(run)==snap(source/'runtime') and drop.is_file() and drop.read_text()==conf)
print('OSD:',osd,'\nRuntime:',run,'\nDrop-in:',drop)
if a.uninstall:
    if not owned and not exists(run) and not exists(drop): print('Not installed'); raise SystemExit(0)
    if not identical(): fail('Unmanaged or modified component: refusing removal.')
    if ver('plasma-desktop-data')!=m['versions']['plasma-desktop-data']: fail('Stock shell version changed; review before restoring.')
else:
    if owned or exists(run) or exists(drop):
        if identical(): print('Already installed and identical'); raise SystemExit(0)
        fail('Existing unmanaged or modified Yuri; no changes made.')
    if exists(shell) and snap(osd)!=snap(stock/'contents/osd'): fail('Existing OSD is not stock; refusing overwrite.')
    for key in ('QML_IMPORT_PATH','QML2_IMPORT_PATH'):
        if os.environ.get(key): fail('Existing '+key+'; review before installation.')
    for f in drop.parent.glob('*.conf'):
        if re.search(r'\bQML2?_IMPORT_PATH\b',f.read_text()): fail('Conflicting override: '+str(f))
if a.dry_run: print('Dry run OK. No changes made.'); raise SystemExit(0)
# Stage each replacement next to its destination. Retain originals until all changes succeed.
# A backup is made before touching existing directories, including a shared Charlotte shell.
state=S/'violet/backups'; state.mkdir(parents=True,exist_ok=True)
b=Path(tempfile.mkdtemp(prefix='yuri-',dir=state))
items=[(shell,'shell'),(run,'runtime'),(drop,'dropin.conf')]
for dst,label in items:
    if exists(dst):
        if dst.is_dir(): shutil.copytree(dst,b/label,symlinks=True)
        else: shutil.copy2(dst,b/label)
(b/'restore-map.json').write_text(json.dumps([[label,str(dst),exists(dst)] for dst,label in items],indent=2)+'\n')
changes=[]; holders=[]
def stage(dst):
    dst.parent.mkdir(parents=True,exist_ok=True)
    h=Path(tempfile.mkdtemp(prefix='.violet-yuri-',dir=dst.parent)); holders.append(h); return h
try:
    sh=stage(shell); new=sh/'new'
    shutil.copytree(shell if exists(shell) else stock,new,symlinks=True)
    (new/sm).touch()
    target=new/'contents/osd'; shutil.rmtree(target)
    shutil.copytree(stock/'contents/osd' if a.uninstall else source/'osd',target,symlinks=True)
    if not a.uninstall: (target/marker).write_text('yuri\n')
    remove_shell=a.uninstall and snap(new,(sm,))==snap(stock)
    replacements=[(shell,None if remove_shell else new,sh)]
    rh=stage(run); dh=stage(drop)
    if not a.uninstall:
        shutil.copytree(source/'runtime',rh/'new')
        (dh/'new').write_text(conf)
    replacements.extend([(run,None if a.uninstall else rh/'new',rh),(drop,None if a.uninstall else dh/'new',dh)])
    for dst,new,h in replacements:
        old=h/'old'; existed=exists(dst)
        if existed: dst.rename(old)
        changes.append((dst,old,existed))
        if new is not None: new.rename(dst)
except BaseException:
    for dst,old,existed in reversed(changes):
        if exists(dst):
            if dst.is_dir(): shutil.rmtree(dst)
            else: dst.unlink()
        if existed: old.rename(dst)
    raise
finally:
    for h in holders: shutil.rmtree(h)
print(('Removed' if a.uninstall else 'Installed')+'; backup: '+str(b))
print('No service restarted. Reload user units and log in again to apply.')
