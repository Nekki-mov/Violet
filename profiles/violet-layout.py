#!/usr/bin/env python3
"""Violet layout candidate for Plasma 6.3.6. Inspect is read-only."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

CONFIG = Path(os.environ.get('XDG_CONFIG_HOME') or Path.home()/'.config')
DATA = Path(os.environ.get('XDG_DATA_HOME') or Path.home()/'.local/share')
STATE = Path(os.environ.get('XDG_STATE_HOME') or Path.home()/'.local/state')
ROOT = STATE/'violet/layout-backups'
UNIT = 'plasma-plasmashell.service'
FILES = ('plasma-org.kde.plasma.desktop-appletsrc', 'plasmashellrc')
PROFILE = {
    'reference': [2021, 1137],
    'top': {'height': 32, 'lengthMode': 'fill', 'hiding': 'none', 'floating': True,
            'widgets': ['org.kde.plasma.kickoff', 'org.violet.workspaces', 'org.violet.telemetry', 'org.kde.plasma.panelspacer', 'org.kde.plasma.digitalclock', 'org.kde.plasma.panelspacer', 'org.kde.plasma.systemtray']},
    'bottom': {'height': 48, 'lengthMode': 'fit', 'hiding': 'dodgewindows', 'floating': True, 'alignment': 'center', 'widgets': ['org.kde.plasma.icontasks']},
    'desktop': [{'plugin': 'org.violet.clock', 'geometry': [144,288,704,288]}, {'plugin': 'org.violet.music', 'geometry': [144,576,464,144]}],
    'appearance_pending': {'colors': 'VioletNoir', 'icons': 'Papirus-Dark', 'cursor': 'Moga-Light-Pink', 'cursorSize': 32, 'font': 'Inter', 'fixedFont': 'JetBrains Mono'},
}
INSPECT = r'''(function(){
    function widgets(c){return c.widgets().map(function(w){return {id:w.id,type:w.type};});}
    var out={screens:screenCount,activities:activities().length,locked:locked,panels:[],desktops:[]};
    for(var i=0;i<screenCount;i++){var r=screenGeometry(i);out.desktops.push({screen:i,width:r.width,height:r.height});}
    out.panels=panels().map(function(p){return {id:p.id,screen:p.screen,location:p.location,height:p.height,lengthMode:p.lengthMode,hiding:p.hiding,floating:p.floating,alignment:p.alignment,opacity:p.opacity,widgets:widgets(p)};});
    var ds=desktopsForActivity(currentActivity());
    out.desktopWidgets=ds.map(function(d){return {screen:d.screen,widgets:widgets(d)};});
    out.missing=REQUIRED.filter(function(x){return knownWidgetTypes.indexOf(x)<0;});
    print(JSON.stringify(out));
})();'''
REQUIRED = sorted(set(PROFILE['top']['widgets']+PROFILE['bottom']['widgets']+[w['plugin'] for w in PROFILE['desktop']]))
INSPECT = 'var REQUIRED='+json.dumps(REQUIRED)+';\n'+INSPECT
APPLY = r'''(function(){
    function require(ok,msg){if(!ok)throw new Error(msg);}
    require(screenCount===1 && activities().length===1 && !locked,"One screen, one activity, unlocked desktop required");
    require(REQUIRED.every(function(x){return knownWidgetTypes.indexOf(x)>=0;}),"Missing widgets");
    var ds=desktopsForActivity(currentActivity()).filter(function(d){return d.screen===0;});
    require(ds.length===1 && ds[0].widgets().length===0,"Desktop is not empty");
    var old=panels();
    require(old.length<=1 && old.every(function(p){return p.screen===0 && p.location==='bottom' && p.widgets().every(function(w){return w.type.indexOf('org.violet.')!==0;});}),"Existing custom layout; refusing replacement");
    var r=screenGeometry(0);
    require(r.width>=1024 && r.height>=650,"Screen too small for this layout candidate");
    function add(c,id,geometry){
        var w=geometry ? c.addWidget(id,geometry[0],geometry[1],geometry[2],geometry[3]) : c.addWidget(id);
        require(w && w.type===id,"Failed to add "+id);
        return w;
    }
    function makePanel(location, settings){
        var p=new Panel;
        require(p && p.id,"Could not create panel");
        p.screen=0;p.location=location;p.height=settings.height;
        p.lengthMode=settings.lengthMode;p.floating=settings.floating;p.hiding=settings.hiding;
        if(settings.alignment)p.alignment=settings.alignment;
        settings.widgets.forEach(function(id,i){var w=add(p,id);w.index=i;});
        return p;
    }
    var top=makePanel('top',PROFILE.top);
    var bottom=makePanel('bottom',PROFILE.bottom);
    var kickoff=top.widgets('org.kde.plasma.kickoff')[0];
    if(ICON){kickoff.currentConfigGroup=['General'];kickoff.writeConfig('icon',ICON);}
    var tasks=bottom.widgets('org.kde.plasma.icontasks')[0];
    tasks.currentConfigGroup=['General'];
    var pins=['preferred://filemanager','preferred://browser'];
    if(applicationExists('org.violet.oracle.desktop'))pins.unshift('applications:org.violet.oracle.desktop');
    tasks.writeConfig('launchers',pins.join(','));
    var s=Math.min(1,r.width/PROFILE.reference[0],r.height/PROFILE.reference[1]);
    PROFILE.desktop.forEach(function(spec){var g=spec.geometry.map(function(v){return Math.round(v*s);});add(ds[0],spec.plugin,g);});
    old.forEach(function(p){p.remove();});
    print('VIOLET_LAYOUT_CREATED');
})();'''

def run(*args):
    return subprocess.run(args, check=True, text=True, stdout=subprocess.PIPE).stdout

def dbus(js):
    raw=run('busctl','--user','--json=short','call','org.kde.plasmashell','/PlasmaShell','org.kde.PlasmaShell','evaluateScript','s',js)
    data=json.loads(raw)['data']
    return data[0] if isinstance(data,list) else data

def inspect():
    return json.loads(dbus(INSPECT))

def preflight(info):
    if info['screens']!=1 or info['activities']!=1 or info['locked'] or info['missing']:
        raise RuntimeError('Requires one unlocked screen/activity and all widgets installed')
    if len(info['desktopWidgets'])!=1 or info['desktopWidgets'][0]['widgets']:
        raise RuntimeError('Existing desktop widgets; use a fresh test account')
    if len(info['panels'])>1 or any(p['location']!='bottom' or p['screen']!=0 or any(w['type'].startswith('org.violet.') for w in p['widgets']) for p in info['panels']):
        raise RuntimeError('Existing custom layout; use a fresh test account')
    d=info['desktops'][0]
    if d['width']<1024 or d['height']<650:
        raise RuntimeError('Screen too small')

def verify_platform():
    if os.geteuid()==0:
        raise RuntimeError('Run as desktop user, not root')
    if run('dpkg-query','-W','-f=${Version}','plasma-workspace').strip()!='4:6.3.6-2':
        raise RuntimeError('Only the recorded Debian Plasma Workspace build is supported')
    if run('systemctl','--user','is-active',UNIT).strip()!='active':
        raise RuntimeError('Plasma user service not active')
    pid=int(run('systemctl','--user','show','-p','MainPID','--value',UNIT).strip())
    env=dict(x.split(b'=',1) for x in Path(f'/proc/{pid}/environ').read_bytes().split(b'\0') if b'=' in x)
    actual=Path(os.fsdecode(env.get(b'XDG_CONFIG_HOME') or os.fsencode(Path.home()/'.config')))
    if actual.resolve()!=CONFIG.resolve():
        raise RuntimeError('Shell config directory differs from plasmashell; refusing')

def service(action):
    run('systemctl','--user',action,UNIT)

def wait_shell():
    for _ in range(40):
        try:
            info=inspect()
            if info['screens'] and info['desktopWidgets']:
                return info
        except (subprocess.CalledProcessError, ValueError, KeyError):
            pass
        time.sleep(.5)
    raise RuntimeError('Plasma did not become ready')

def snapshot():
    ROOT.mkdir(mode=0o700,parents=True,exist_ok=True)
    backup=Path(tempfile.mkdtemp(prefix='layout-',dir=ROOT))
    service('stop')
    try:
        present=[]
        for name in FILES:
            path=CONFIG/name
            if path.is_symlink(): raise RuntimeError('Refusing symlink configuration: '+name)
            if path.exists():
                shutil.copy2(path,backup/name);present.append(name)
        (backup/'snapshot.json').write_text(json.dumps({'config':str(CONFIG.resolve()),'present':present},indent=2))
    finally:
        service('start')
    print('Layout backup:',backup,flush=True)
    return backup

def restore(backup):
    backup=backup.resolve()
    if backup.parent!=ROOT.resolve() or not backup.name.startswith('layout-'):
        raise RuntimeError('Choose a layout backup from '+str(ROOT))
    record=json.loads((backup/'snapshot.json').read_text())
    if record['config']!=str(CONFIG.resolve()) or not set(record['present'])<=set(FILES):
        raise RuntimeError('Backup belongs to a different configuration directory')
    for name in record['present']:
        if not (backup/name).is_file(): raise RuntimeError('Incomplete backup')
    service('stop')
    try:
        for name in FILES:
            dest=CONFIG/name
            if name in record['present']:
                fd,tmp=tempfile.mkstemp(prefix='.violet-restore-',dir=CONFIG);os.close(fd)
                try:
                    shutil.copy2(backup/name,tmp);os.replace(tmp,dest)
                finally:
                    Path(tmp).unlink(missing_ok=True)
            else:
                dest.unlink(missing_ok=True)
    finally:
        service('start')
    print('Restored layout from',backup)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('mode',choices=['plan','inspect','apply','restore'])
    p.add_argument('--confirm-clean',action='store_true',help='Confirm replacement of the existing bottom panel in a test account')
    p.add_argument('--backup',type=Path)
    a=p.parse_args()
    if a.mode=='plan':
        print(json.dumps(PROFILE,indent=2));return
    if a.mode=='inspect':
        print(json.dumps(inspect(),indent=2));return
    verify_platform()
    if a.mode=='restore':
        if not a.backup: p.error('restore requires --backup')
        restore(a.backup);return
    if not a.confirm_clean: p.error('apply requires --confirm-clean (fresh test account only)')
    preflight(inspect())
    backup=snapshot()
    try:
        preflight(wait_shell())
        icon=DATA/'icons/violet-oracle.svg'
        js='var PROFILE='+json.dumps(PROFILE)+';\nvar REQUIRED='+json.dumps(REQUIRED)+';\nvar ICON='+json.dumps(str(icon) if icon.is_file() else '')+';\n'+APPLY
        if 'VIOLET_LAYOUT_CREATED' not in dbus(js): raise RuntimeError('Layout completion marker missing')
        time.sleep(2)
        after=inspect()
        if sorted(p['location'] for p in after['panels'])!=['bottom','top']:
            raise RuntimeError('Panel verification failed')
        for panel in after['panels']:
            spec=PROFILE[panel['location']]
            if sorted(w['type'] for w in panel['widgets'])!=sorted(spec['widgets']):
                raise RuntimeError('Panel widget verification failed')
        if sorted(w['type'] for d in after['desktopWidgets'] for w in d['widgets'])!=sorted(w['plugin'] for w in PROFILE['desktop']):
            raise RuntimeError('Desktop widget verification failed')
        print(json.dumps(after,indent=2))
    except BaseException:
        print('Layout failed; attempting recovery.',flush=True)
        restore(backup);raise
    print('Layout created. Verify geometry and appearance visually. Restore point:',backup)

if __name__=='__main__':
    main()
