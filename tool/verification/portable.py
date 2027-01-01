"""Exercise the exact ZIP, then its bundled runtime via an instrumented Flutter entry point."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import time
from contextlib import closing
from zipfile import ZipFile

import pymupdf
from p8_visit import close_own_window, require, sha

root=Path(sys.argv[1]).resolve()
qa=Path(sys.argv[2]).resolve()
bundle=root.with_suffix('.zip')
manifest=json.loads(root.with_suffix('.json').read_text())
require(sha(bundle)==manifest['sha256'],'ZIP digest')
out=root.parent/time.strftime('test-%Y%m%d-%H%M%S')
out.mkdir()
app=out/'DuoScore 中文 便携版'
with ZipFile(bundle) as z:
    require(set(z.namelist())==set(manifest['files']),'Unexpected ZIP member')
    z.extractall(app)
for k,h in manifest['files'].items():
    require(sha(app/k)==h,k)
src=Path('test/fixtures/p0/mixed-book.pdf').resolve()
env=dict(os.environ)
for name in ['AUDIVERIS_HOME','JAVA_HOME','JDK_HOME','DUOSCORE_PYTHON','PYTHONHOME','PYTHONPATH',
             'JAVA_TOOL_OPTIONS','JDK_JAVA_OPTIONS','_JAVA_OPTIONS','CLASSPATH','DART_SDK','FLUTTER_ROOT']:
    env.pop(name,None)
system=Path(os.environ['SystemRoot'])
env['PATH']=os.pathsep.join([str(system/'System32'),str(system)])
env['DUOSCORE_DATA_DIR']=str(out/'work')
for cmd in ['java','javac','python','flutter','dart']:
    require(not shutil.which(cmd,path=env['PATH']),cmd)
print(out,env['PATH'],flush=True)
with (out/'production.log').open('wb') as log, subprocess.Popen(
    [app/'duoscore.exe',src],cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT) as proc:
    try:
        for _ in range(60):
            time.sleep(1)
            require(proc.poll() is None,'Unexpected exit')
            db=out/'work/workspace.sqlite'
            if db.exists():
                try:
                    # Poll a private snapshot. Even a read-only SQLite connection
                    # can take a shared lock during the app's first schema creation.
                    if db.with_name(db.name+'-journal').exists():
                        continue
                    with closing(sqlite3.connect(':memory:')) as conn:
                        conn.deserialize(db.read_bytes())
                        if conn.execute('select count(*) from pages').fetchone()[0]!=3:
                            continue
                    time.sleep(1)
                    if close_own_window(proc):
                        break
                except (sqlite3.DatabaseError, OSError):
                    continue
        else:
            raise RuntimeError('PDF did not open')
        require(proc.wait(timeout=20)==0,'Shutdown failed')
    finally:
        if proc.poll() is None:
            proc.kill()
print('Production opened 3 pages, exit 0',flush=True)
# Retain the verified production folder. Replace only the Flutter test entry in a separate copy.
probe=out/'移动后 QA'
shutil.copytree(app,probe)
require(sha(qa/'data/app.so')!=sha(app/'data/app.so'),'Test binary in release')
shutil.copy2(qa/'data/app.so',probe/'data/app.so')
shutil.copy2(src,probe/src.name)
# Force a non-default style in the driver to exercise fontTools during export.
with (out/'host.log').open('wb') as log:
    subprocess.run([probe/'duoscore.exe','portable'],cwd=probe,env=env,
                   stdout=log,stderr=subprocess.STDOUT,timeout=420,check=True)
lines=(probe/'portable.log').read_text(encoding='utf8')
require(lines.rstrip().endswith('done') and 'exported=306' in lines,lines)
paths=json.loads(lines.splitlines()[1].split(' ',1)[1])
for value in paths.values():
    require(Path(value).is_relative_to(probe/'runtime'),value)
require(sha(probe/src.name)==sha(src),'Original changed')
with pymupdf.open(probe/'portable-export.pdf') as pdf, pymupdf.open(src) as original:
    require(len(pdf)==len(original)==3,'Missing export pages')
    for n in range(3):
        require(pdf[n].rect==original[n].rect and
                pdf[n].get_pixmap().samples!=original[n].get_pixmap().samples,'Missing overlay')
report={'package':manifest['sha256'],'productionPages':3,'marks':306,'paths':paths,
        'export':sha(probe/'portable-export.pdf'),'source':sha(src)}
(out/'verified.json').write_text(json.dumps(report,indent=2),encoding='utf8')
print(lines,flush=True)
