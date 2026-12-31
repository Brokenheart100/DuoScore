"""Runs with a capability-free token. The Flutter app uses only the staged directory."""
import socket
import sys
import os
import subprocess
import time
from pathlib import Path

base=Path.cwd()
(base/'isolate.pid').write_text(str(os.getpid()))
task=(base/'task.txt').read_text().strip()
tmp=base/'tmp'
os.environ.update(TEMP=str(tmp),TMP=str(tmp),APPDATA=str(tmp),LOCALAPPDATA=str(tmp),
                  USERPROFILE=str(tmp),JAVA_HOME=str(base/'jdk'),AUDIVERIS_HOME=str(base/'omr'),
                  DUOSCORE_PYTHON=sys.executable,JAVA_TOOL_OPTIONS=f'-Duser.home="{tmp}" -Djava.io.tmpdir="{tmp}"')
os.environ['PATH']=os.pathsep.join([str(base/'python'),str(base/'jdk/bin'),os.environ['SystemRoot']+r'\System32',os.environ['SystemRoot']])
for name in ('FLUTTER_ROOT','DART_SDK','PUB_CACHE','CLASSPATH','PYTHONPATH'):
    os.environ.pop(name,None)
with open('probe.log','w',encoding='utf-8',buffering=1) as log:
    with socket.socket() as s:
        s.settimeout(3)
        result=s.connect_ex(('127.0.0.1',int(sys.argv[1])))
    print('TCP',result,'PATH',os.environ['PATH'],file=log)
    if result not in (10013,10035,10060):
        raise RuntimeError('network probe')
    if task=='smoke':
        import sqlite3
        os.environ['DUOSCORE_DATA_DIR']=str(base/'fresh')
        with subprocess.Popen([str(base/'app/duoscore.exe'),str(base/'H.duoscore')],cwd=base/'app',
                              stdin=subprocess.DEVNULL,stdout=log,stderr=subprocess.STDOUT) as proc:
            print('release',proc.pid,file=log)
            try:
                proc.wait(timeout=35)
            except subprocess.TimeoutExpired:
                proc.kill()
                raise
            print('exit',proc.returncode,file=log)
            assert proc.returncode==0
        with sqlite3.connect('file:fresh/workspace.sqlite?mode=ro',uri=True) as db:
            for table,expected in [('projects',1),('pages',3),('annotations',306)]:
                count=db.execute('select count(*) from '+table).fetchone()[0]
                print(table,count,file=log)
                assert count==expected
            assert not db.execute('pragma foreign_key_check').fetchall()
        sys.exit(0)
    for phase in (['check'] if task=='window' else ['migrate'] if task=='migrate' else ['cold1','cold2','cold3','scroll']):
        start=time.time_ns()//1000
        print(phase,'start',start,file=log)
        with subprocess.Popen([str(base/'app/duoscore.exe'),phase],cwd=base/'app',
                              stdin=subprocess.DEVNULL,stdout=log,stderr=subprocess.STDOUT) as proc:
            try:
                proc.wait(timeout=580 if phase=='scroll' else 185)
            except subprocess.TimeoutExpired:
                proc.kill()
                raise
            print(phase,'pid',proc.pid,'exit',proc.returncode,file=log)
            if proc.returncode:
                sys.exit(1)
