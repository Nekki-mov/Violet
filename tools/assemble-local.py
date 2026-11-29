#!/usr/bin/env python3
import argparse, hashlib, json, shutil, tempfile
from pathlib import Path
BINS = ['packages/native/payload/iwasawa/runtime/bin/krunner', 'packages/native/payload/yui/runtime/plugins/plasma/applets/org.kde.plasma.notifications.so', 'packages/yuri/payload/runtime/qml/Violet/Yuri/Acrylic/libyuriacrylic.so']
def snapshot(root):
    out={}
    for f in sorted(root.rglob('*')):
        if f.is_symlink() or not (f.is_file() or f.is_dir()): raise ValueError(f'Unsafe entry: {f}')
        if f.is_file() and f.relative_to(root).as_posix()!='BUNDLE-MANIFEST.json': out[f.relative_to(root).as_posix()]=hashlib.sha256(f.read_bytes()).hexdigest()
    return out
p=argparse.ArgumentParser(); p.add_argument('original',type=Path); p.add_argument('output',type=Path); a=p.parse_args()
src=Path(__file__).resolve().parents[1]/'bundle'; dst=a.output.absolute(); original=a.original.resolve()
manifest=json.loads((src/'BUNDLE-MANIFEST.json').read_text())
if snapshot(src)!={k:v for k,v in manifest.items() if k not in BINS}: raise SystemExit('Source tree differs from frozen manifest')
if snapshot(original)!=manifest: raise SystemExit('Original bundle differs from frozen manifest')
if dst.exists() or dst.is_symlink(): raise SystemExit('Output already exists')
if dst.resolve().is_relative_to(src) or dst.resolve().is_relative_to(original): raise SystemExit('Output must be outside input directories')
if not dst.parent.is_dir(): raise SystemExit('Output parent must exist')
with tempfile.TemporaryDirectory(prefix='.violet-assemble-',dir=dst.parent) as td:
    out=Path(td)/'bundle'; shutil.copytree(src,out)
    for rel in BINS:
        dest=out/rel; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(original/rel,dest)
    if snapshot(out)!=manifest: raise SystemExit('Reconstructed bundle integrity mismatch')
    out.rename(dst)
print('Reconstructed exact local bundle:',dst)
