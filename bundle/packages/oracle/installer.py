#!/usr/bin/env python3
from pathlib import Path
import argparse, hashlib, os, shutil, subprocess, sys, tempfile, time, re
root=Path(__file__).resolve().parent
parser=argparse.ArgumentParser()
parser.add_argument('--component',choices=['oracle'],default='oracle')
parser.add_argument('--dry-run',action='store_true')
parser.add_argument('--uninstall',action='store_true')
a=parser.parse_args()
if os.geteuid()==0: sys.exit('Run as your desktop user, not root.')
def xdg(key, fallback):
    p=Path(os.environ.get(key) or fallback)
    if not p.is_absolute(): sys.exit(f'{key} must be absolute')
    return p
home=Path.home(); data=xdg('XDG_DATA_HOME',home/'.local/share'); state=xdg('XDG_STATE_HOME',home/'.local/state'); binhome=xdg('XDG_BIN_HOME',home/'.local/bin')
dest=data/'violet/oracle'; desktop=data/'applications/org.violet.oracle.desktop'; launcher=binhome/'oracle'
# Reject unusual paths rather than emitting an ambiguous Desktop Entry Exec line.
for p in [dest,desktop,launcher,state]:
    if not re.fullmatch(r'/[A-Za-z0-9_./ -]+',str(p)) or '..' in p.parts: sys.exit(f'Unsupported installation path: {p}')
expected={}
for line in (root/'SHA256SUMS').read_text().splitlines():
    sha,name=line.split('  ',1); p=root/name
    if not p.is_file() or p.is_symlink() or hashlib.sha256(p.read_bytes()).hexdigest()!=sha: sys.exit(f'Integrity failure: {name}')
    expected[name]=sha
print('Package integrity OK')
files={p.relative_to(root/'payload'):p.read_bytes() for p in (root/'payload').rglob('*') if p.is_file()}
if set(expected)!={'KITTY-VERSION','installer.py','install.sh','README.txt'}|{'payload/'+str(p) for p in files}: sys.exit('Unexpected package content or manifest')
if any(p.is_symlink() for p in (root/'payload').rglob('*')): sys.exit('Symlinks in payload')
launcher_content=f'#!/usr/bin/env bash\nexec "{dest}/oracle" "$@"\n'.encode()
desktop_content=f"""[Desktop Entry]
Version=1.0
Type=Application
Name=Oracle
GenericName=Terminal Emulator
Comment=Violet Terminal System
Exec="{dest}/oracle"
Icon={dest}/assets/oracle.png
Terminal=false
Categories=System;TerminalEmulator;
StartupNotify=true
StartupWMClass=org.violet.oracle
Keywords=Terminal;Shell;Oracle;Violet;
""".encode()
marker=b'Violet Oracle deployment v1\n'
def exists(p): return p.exists() or p.is_symlink()
def samefile(p,content): return p.is_file() and not p.is_symlink() and p.read_bytes()==content
def identical():
    if not dest.is_dir() or dest.is_symlink() or not samefile(dest/'.violet-deployment-oracle',marker): return False
    tree=list(dest.rglob('*'))
    if any(p.is_symlink() or not (p.is_dir() or p.is_file()) for p in tree): return False
    actual={p.relative_to(dest) for p in tree if p.is_file()}
    return actual==set(files)|{Path('.violet-deployment-oracle')} and all(samefile(dest/p,b) for p,b in files.items()) and samefile(desktop,desktop_content) and samefile(launcher,launcher_content) and all(os.access(p,os.X_OK) for p in [launcher,dest/'oracle',dest/'oracle-fetch'])
print(f'Runtime: {dest}\nDesktop: {desktop}\nLauncher: {launcher}')
if a.uninstall:
    if not any(map(exists,[dest,desktop,launcher])): print('Oracle not installed.'); sys.exit(0)
    if not identical(): sys.exit('Conflict or modified installation. Nothing removed; manual migration required.')
    if a.dry_run: print('Dry run: would move Oracle to recovery backup.'); sys.exit(0)
    parent=state/'violet/backups'; parent.mkdir(parents=True,exist_ok=True)
    backup=Path(tempfile.mkdtemp(prefix='oracle-'+time.strftime('%Y%m%d-%H%M%S')+'-',dir=parent))
    moved=[]
    try:
        for p,name in [(dest,'runtime'),(desktop,'desktop'),(launcher,'launcher')]:
            shutil.move(str(p),str(backup/name)); moved.append((p,backup/name))
    except Exception:
        for p,b in reversed(moved): shutil.move(str(b),str(p))
        raise
    print(f'Oracle removed. Backup: {backup}'); sys.exit(0)
if any(map(exists,[dest,desktop,launcher])):
    if identical(): print('Oracle already installed and identical.'); sys.exit(0)
    sys.exit('Existing Oracle paths detected. No changes made; explicit migration required.')
kitty=shutil.which('kitty')
if not kitty: sys.exit('Missing dependency: kitty')
version=subprocess.check_output([kitty,'--version'],text=True).strip()
want=(root/'KITTY-VERSION').read_text().strip()
if not re.search(r'\bkitty\s+'+re.escape(want)+r'(?:\s|\(|$)',version,re.I): sys.exit(f'Kitty version not validated: {version}; expected {want}')
fc=shutil.which('fc-list')
if not fc or 'ComicShannsMono Nerd Font Mono' not in subprocess.check_output([fc,':','family'],text=True): sys.exit('Missing dependency: ComicShannsMono Nerd Font Mono')
print('Kitty version and font OK')
if a.dry_run: print('Dry run OK. No changes made.'); sys.exit(0)
created=[]
try:
    for p in [dest.parent,desktop.parent,launcher.parent]: p.mkdir(parents=True,exist_ok=True)
    # Create exclusively, never replace a pre-existing target.
    dest.mkdir(); created.append(dest)
    for p,b in files.items():
        q=dest/p; q.parent.mkdir(parents=True,exist_ok=True); q.write_bytes(b)
        q.chmod(0o755 if p.name in ['oracle','oracle-fetch'] else 0o644)
    (dest/'.violet-deployment-oracle').write_bytes(marker)
    for p,b,mode in [(desktop,desktop_content,0o644),(launcher,launcher_content,0o755)]:
        with p.open('xb') as f: created.append(p); f.write(b)
        p.chmod(mode)
    if not identical(): raise RuntimeError('Post-install verification failed')
except Exception:
    for p in reversed(created):
        if p.is_dir(): shutil.rmtree(p)
        else: p.unlink()
    raise
print('Oracle installed. No services restarted; shell and KDE defaults unchanged.')
