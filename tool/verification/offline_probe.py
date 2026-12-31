"""Runs inside the network-isolated test directory, never on host."""
import socket
import sys
import traceback
import os
import json
import subprocess
from pathlib import Path

with open('probe.log','w',encoding='utf8',buffering=1) as log:
    try:
        s=socket.socket()
        s.settimeout(3)
        result=s.connect_ex(('127.0.0.1',int(sys.argv[1])))
        s.close()
        print('loopback',result,file=log)
        if result not in (10035,10013,10060):
            raise RuntimeError("Expected denied or timed-out TCP connection")
        import pymupdf
        print('PyMuPDF',pymupdf.VersionBind,file=log)
        base=Path.cwd()
        tmp=base/'tmp'
        os.environ.update(TEMP=str(tmp),TMP=str(tmp),APPDATA=str(tmp),LOCALAPPDATA=str(tmp),
            USERPROFILE=str(tmp),JAVA_HOME=str(base/'jdk'),AUDIVERIS_HOME=str(base/'omr'),
            DUOSCORE_PYTHON=sys.executable,JAVA_TOOL_OPTIONS=f'-Duser.home="{tmp}" -Djava.io.tmpdir="{tmp}"')
        if (base/'p8.flag').exists():
            os.environ['PATH'] = os.pathsep.join([str(base/'jdk/bin'),str(base/'python'),os.environ['SystemRoot']+r'\System32',os.environ['SystemRoot']])
            for key in ['FLUTTER_ROOT','DART_SDK','PUB_CACHE','PYTHONPATH','CLASSPATH']:
                os.environ.pop(key,None)
        (base/'isolate.pid').write_text(str(os.getpid()))
        def execute(args):
            print(args,file=log)
            with subprocess.Popen(args,stdin=subprocess.DEVNULL,stdout=log,stderr=subprocess.STDOUT) as child:
                code=child.wait()
                print('pid',child.pid,'exit',code,file=log)
                if code:
                    raise RuntimeError(args)
        os.environ['JAVA_TOOL_OPTIONS']+=' -Dsun.font.layout.ffm=false'
        execute([str(base/'jdk/bin/java.exe'),'-version'])
        execute([str(base/'jdk/bin/javac.exe'),'-version'])
        execute([str(base/'dartvm.exe'),'--version'])
        task=(base/'task.txt').read_text().strip()
        if task.startswith('cold'):
            execute([str(base/'dartvm.exe'),'cold.dill',task])
        elif task=='abc':
            execute([str(base/'runner.exe'),'long.so','ABC'])
        elif task=='long':
            for phase in ['cancel','close','resume']:
                execute([str(base/'runner.exe'),'long.so',phase])
        elif task.startswith('queue'):
            with pymupdf.open('test/fixtures/p0/mixed-book.pdf') as doc:
                Path('book.json').write_text(json.dumps([[p.rect.width,p.rect.height,p.rotation] for p in doc]))
            execute([str(base/'dartvm.exe'),'queue.dill',task])
        else:
            raise ValueError(task)
    except BaseException:
        traceback.print_exc(file=log)
        raise
