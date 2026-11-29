#!/usr/bin/env python3
"""Violet appearance candidate. check/plan are read-only; apply is test-account only."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

HOME = Path.home()
CONFIG = Path(os.environ.get('XDG_CONFIG_HOME') or HOME/'.config')
DATA = Path(os.environ.get('XDG_DATA_HOME') or HOME/'.local/share')
STATE = Path(os.environ.get('XDG_STATE_HOME') or HOME/'.local/state')
ROOT = STATE/'violet/appearance-backups'
FONT = 'Inter,10,-1,5,50,0,0,0,0,0'
FIXED = 'JetBrains Mono,10,-1,5,50,0,0,0,0,0'
SETTINGS = [
    ('kdeglobals','General','font',FONT),
    ('kdeglobals','General','fixed',FIXED),
    ('kdeglobals','WM','activeFont',FONT),
    ('kdeglobals','Icons','Theme','Papirus-Dark'),
    ('kdeglobals','KDE','widgetStyle','Breeze'),
    ('plasmarc','Theme','name','default'),
    ('kcminputrc','Mouse','cursorTheme','Moga-Light-Pink'),
    ('kcminputrc','Mouse','cursorSize','32'),
    ('kwinrc','Plugins','blurEnabled','true'),
    ('krunnerrc','General','FreeFloating','true'),
]
COLOR = ('kdeglobals','General','ColorScheme','VioletNoir')
FILES = sorted({s[0] for s in SETTINGS+[COLOR]})
FONTS = ['Inter','JetBrains Mono','ComicShannsMono Nerd Font Mono']
TOOLS = ['kreadconfig6','kwriteconfig6','plasma-apply-colorscheme','fc-list','dpkg-query','pgrep']

def run(*args):
    return subprocess.check_output(args,text=True).strip()

def value(s):
    file,group,key,_ = s
    return run('kreadconfig6','--file',str(CONFIG/file),'--group',group,'--key',key,'--default','<unset>')

def report():
    missing=[]
    print('=== COMMANDS ===')
    for tool in TOOLS:
        path=shutil.which(tool)
        print(f'{tool}: {path or "MISSING"}')
        if not path: missing.append(tool)
    print('\n=== PLATFORM ===')
    if shutil.which('dpkg-query'):
        try: version=run('dpkg-query','-W','-f=${Version}','plasma-workspace')
        except subprocess.CalledProcessError: version='unknown'
        print('plasma-workspace:',version)
        if version!='4:6.3.6-2': missing.append('exact Plasma Workspace build')
    print('\n=== ASSETS ===')
    paths=[DATA]+[Path(p) for p in os.environ.get('XDG_DATA_DIRS','/usr/local/share:/usr/share').split(':') if p]
    iconpaths=[p/'icons' for p in paths]+[HOME/'.icons']
    for name,choices in [
        ('VioletNoir', [p/'color-schemes/VioletNoir.colors' for p in paths]),
        ('Papirus-Dark',[p/'Papirus-Dark/index.theme' for p in iconpaths]),
        ('Moga-Light-Pink',[p/'Moga-Light-Pink/index.theme' for p in iconpaths])]:
        found=next((p for p in choices if p.is_file()),None)
        print(f'{name}: {found or "MISSING"}')
        if not found: missing.append(name)
    if shutil.which('fc-list'):
        families={x.strip() for line in run('fc-list',':','family').splitlines() for x in line.split(',')}
        for font in FONTS:
            ok=font in families
            print(f'{font}: {"OK" if ok else "MISSING"}')
            if not ok: missing.append(font)
    print('\n=== APPEARANCE ===')
    if shutil.which('kreadconfig6'):
        for s in [COLOR]+SETTINGS:
            actual=value(s)
            print(f'{s[0]} [{s[1]}] {s[2]}: {actual} | target: {s[3]}')
        look=value(('kdeglobals','KDE','LookAndFeelPackage',''))
        print('Look and feel (not modified):',look)
    print('\n=== RESULT ===')
    print('Missing: '+', '.join(missing) if missing else 'Appearance dependencies OK')
    return missing

def verify_paths():
    if os.geteuid()==0: raise RuntimeError('Run as desktop user, not root')
    if any(not p.is_absolute() for p in (CONFIG,DATA,STATE)): raise RuntimeError('XDG paths must be absolute')
    for name in FILES:
        p=CONFIG/name
        if p.is_symlink() or (p.exists() and not p.is_file()):
            raise RuntimeError('Unsafe config path: '+str(p))

def snapshot():
    ROOT.mkdir(parents=True,exist_ok=True,mode=0o700)
    backup=Path(tempfile.mkdtemp(prefix='appearance-',dir=ROOT))
    present=[]
    for name in FILES:
        src=CONFIG/name
        if src.exists(): shutil.copy2(src,backup/name); present.append(name)
    (backup/'snapshot.json').write_text(json.dumps({'config':str(CONFIG.resolve()),'present':present},indent=2)+'\n')
    print('Appearance backup:',backup,flush=True)
    return backup

def require_live():
    if os.environ.get('XDG_CURRENT_DESKTOP','').lower().find('kde')<0:
        raise RuntimeError('Apply from the KDE session of the test account')
    pid=int(run('systemctl','--user','show','-p','MainPID','--value','plasma-plasmashell.service'))
    if pid<=0: raise RuntimeError('Plasma user service not running')
    env=dict(x.split(b'=',1) for x in Path(f'/proc/{pid}/environ').read_bytes().split(b'\0') if b'=' in x)
    for key,actual,default in [(b'XDG_CONFIG_HOME',CONFIG,HOME/'.config'),(b'XDG_DATA_HOME',DATA,HOME/'.local/share')]:
        shell=Path(os.fsdecode(env.get(key) or os.fsencode(default)))
        if shell.resolve()!=actual.resolve(): raise RuntimeError('XDG paths differ from live shell; refusing apply')

def require_offline():
    for process in ('plasmashell','kwin_wayland','kwin_x11','ksmserver'):
        rc=subprocess.run(['pgrep','-u',str(os.getuid()),'-x',process],stdout=subprocess.DEVNULL).returncode
        if rc!=1: raise RuntimeError('Log out of all Plasma sessions of this account before restore: '+process)

def restore(backup):
    require_offline()
    backup=backup.resolve()
    if backup.parent!=ROOT.resolve() or not backup.name.startswith('appearance-'):
        raise RuntimeError('Choose a backup under '+str(ROOT))
    record=json.loads((backup/'snapshot.json').read_text())
    present=record['present']
    if record['config']!=str(CONFIG.resolve()) or not set(present)<=set(FILES): raise RuntimeError('Wrong backup/config directory')
    if any(not (backup/name).is_file() or (backup/name).is_symlink() for name in present): raise RuntimeError('Incomplete backup')
    snapshot() # Keep the current state too.
    CONFIG.mkdir(parents=True,exist_ok=True)
    for name in FILES:
        target=CONFIG/name
        if name not in present: target.unlink(missing_ok=True); continue
        fd,tmp=tempfile.mkstemp(prefix='.violet-appearance-',dir=CONFIG);os.close(fd)
        try: shutil.copy2(backup/name,tmp);os.replace(tmp,target)
        finally: Path(tmp).unlink(missing_ok=True)
    print('Restored the five saved KDE configuration files. Log in again.')

def apply():
    require_live()
    if report(): raise RuntimeError('Missing dependencies')
    # Preserve Ayu: do not apply/change the global theme.
    backup=snapshot()
    try:
        if value(COLOR)!=COLOR[3]:
            subprocess.run(['plasma-apply-colorscheme',COLOR[3]],check=True)
        for file,group,key,target in SETTINGS:
            subprocess.run(['kwriteconfig6','--file',str(CONFIG/file),'--group',group,'--key',key,target],check=True)
        bad=[f'{s[0]} [{s[1]}] {s[2]}' for s in [COLOR]+SETTINGS if value(s)!=s[3]]
        if bad: raise RuntimeError('Readback mismatch: '+', '.join(bad))
    except BaseException:
        print('Appearance may be partially applied. Log out and restore from:',backup,flush=True)
        raise
    print('Appearance configured. Log out and back in to load all settings. Verify actual blur, colors and cursor visually.')
    print('Restore point:',backup)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('mode',choices=['plan','check','apply','restore'])
    p.add_argument('--confirm-test-account',action='store_true')
    p.add_argument('--confirm-restore',action='store_true')
    p.add_argument('--backup',type=Path)
    a=p.parse_args()
    if a.mode=='plan':
        print(json.dumps({'color_application':'plasma-apply-colorscheme VioletNoir','settings':SETTINGS,'files':FILES},indent=2));return
    if a.mode=='check': raise SystemExit(1 if report() else 0)
    verify_paths()
    if a.mode=='apply':
        if not a.confirm_test_account: p.error('apply requires --confirm-test-account (fresh test account only)')
        apply()
    else:
        if not a.backup or not a.confirm_restore: p.error('restore requires --backup and --confirm-restore; log out first')
        restore(a.backup)

if __name__=='__main__': main()
