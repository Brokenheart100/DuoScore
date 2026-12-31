"""Portable Windows field check. Never edits the installed engine or network settings."""
import argparse
import ctypes
import ctypes.wintypes as wt
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import sqlite3
import subprocess
import sys
import time
import zipfile
from contextlib import closing

ROOT = Path(__file__).resolve().parent
INPUTS = ROOT/'inputs'


def sha(path):
    with path.open('rb') as src:
        return hashlib.file_digest(src, 'sha256').hexdigest()


def save(path, value):
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False), encoding='utf8')


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def environment():
    cmd = """$ErrorActionPreference='Stop'
    $net=@(Get-NetAdapter | Where-Object Status -eq Up)
    $default=@(Get-NetRoute | Where-Object { $_.DestinationPrefix -in '0.0.0.0/0','::/0' })
    [pscustomobject]@{adapters=$net.Count; routes=$default.Count} | ConvertTo-Json -Compress"""
    probe = subprocess.run(['powershell.exe','-NoProfile','-NonInteractive','-Command',cmd],
                           capture_output=True, timeout=40, check=True)
    result = json.loads(probe.stdout)
    result['tools'] = [tool for tool in ('flutter','dart','msbuild','cl','devenv')
                       if shutil.which(tool)]
    result['windows'] = platform.version()
    result['python'] = platform.python_version()
    # A DPI-unaware host would otherwise report 96 regardless of scaling.
    user=ctypes.windll.user32
    old=user.SetThreadDpiAwarenessContext(ctypes.c_void_p(-4))
    try:
        result['dpi']=user.GetDpiForSystem()
    finally:
        if old:
            user.SetThreadDpiAwarenessContext(ctypes.c_void_p(old))
    return result


def close_own_window(proc):
    user = ctypes.WinDLL('user32')
    sent = []
    @ctypes.WINFUNCTYPE(wt.BOOL,wt.HWND,wt.LPARAM)
    def visit(hwnd, data):
        pid = wt.DWORD()
        user.GetWindowThreadProcessId(hwnd,ctypes.byref(pid))
        if pid.value==proc.pid and user.IsWindowVisible(hwnd) and proc.poll() is None:
            if user.PostMessageW(hwnd,0x10,0,0):
                sent.append(True)
                return False
        return True
    user.EnumWindows(visit,0)
    return bool(sent)


def smoke(out, env):
    workspace = out/'workspace'
    settings = dict(env,DUOSCORE_DATA_DIR=str(workspace),
                    AUDIVERIS_HOME=str(out/'missing'),JAVA_HOME=str(out/'missing'))
    with (out/'production.log').open('w') as log, subprocess.Popen(
            [ROOT/'release/duoscore.exe',INPUTS/'H.duoscore'],cwd=ROOT/'release',
            env=settings,stdout=log,stderr=subprocess.STDOUT) as proc:
        try:
            for _ in range(45):
                time.sleep(1)
                require(proc.poll() is None,'Unexpected release exit')
                if (workspace/'workspace.sqlite').is_file():
                    try:
                        with closing(sqlite3.connect((workspace/'workspace.sqlite').as_uri()+'?mode=ro',uri=True)) as db:
                            counts = [db.execute(f'SELECT count(*) FROM {name}').fetchone()[0]
                                      for name in ('projects','pages','annotations')]
                            if counts == [1,3,306] and not db.execute('pragma foreign_key_check').fetchall():
                                time.sleep(2)
                                if close_own_window(proc):
                                    break
                    except sqlite3.OperationalError:
                        continue
            else:
                raise RuntimeError('Production window did not load H')
            require(proc.wait(timeout=30)==0,'Release shutdown failed')
        finally:
            if proc.poll() is None:
                proc.kill()
    return counts


def run_phase(folder, phase, env):
    print('Running',phase,flush=True)
    started=time.monotonic()
    with (folder/f'{phase}-host.log').open('w') as log:
        subprocess.run([folder/'duoscore.exe',phase],cwd=folder,env=env,check=True,
                       stdout=log,stderr=subprocess.STDOUT,timeout=7200 if phase=='matrix' else 1200)
    lines=(folder/f'{phase}.log').read_text(encoding='utf8')
    require(lines.rstrip().endswith('done'),phase)
    return round(time.monotonic()-started,3)


def score(folder):
    # Labels and scoring code become accessible to this process only after recognition exits.
    cold=folder/'cold'
    audit=folder.parent/'audit'
    shutil.copytree(ROOT/'audit',audit)
    for pdf in INPUTS.glob('*.pdf'):
        if pdf.name!='G.pdf':
            shutil.copy2(pdf,audit/'test/fixtures/p0'/pdf.name)
    sys.path.insert(0,str(audit))
    previous=Path.cwd()
    try:
        os.chdir(audit)
        from tool.verification.p2_report import check
        from tool.verification.isolated_report import check_outputs
        check(cold)
        result=check_outputs(cold, require_container=False)
        save(cold/'outputs.json',result)
        return result
    finally:
        os.chdir(previous)


def stage(out, env):
    import pymupdf
    from p8_migrations import prepare
    app=out/'app'
    shutil.copytree(ROOT/'qa',app)
    shutil.copytree(app/'data/flutter_assets/assets',app/'assets')
    (app/'test/fixtures/p0').mkdir(parents=True)
    for pdf in INPUTS.glob('*.pdf'):
        shutil.copy2(pdf,app/'test/fixtures/p0'/pdf.name)
    for name in ['G.pdf','H.duoscore']:
        shutil.copy2(INPUTS/name,app/name)
    with pymupdf.open(INPUTS/'mixed-book.pdf') as doc:
        save(app/'book.json',[[p.rect.width,p.rect.height,p.rotation] for p in doc])
    prepare(app,INPUTS)
    return app


def broken_copy(out, env):
    dest=out/'engine-copy'
    source=Path(env['AUDIVERIS_HOME'])/'app'
    shutil.copytree(source,dest/'app',ignore=shutil.ignore_patterns('audiveris.jar'))
    with zipfile.ZipFile(source/'audiveris.jar') as src, zipfile.ZipFile(dest/'app/audiveris.jar','w') as dst:
        require('res/Primus.ttf' in src.namelist(),'Missing Primus before test')
        for item in src.infolist():
            if item.filename!='res/Primus.ttf':
                dst.writestr(item,src.read(item))
    return dict(env,AUDIVERIS_HOME=str(dest))


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--local', action='store_true', help='Record a developer run, never a clean PC pass')
    parser.add_argument('--quick',action='store_true',help='Skip matrix, record an incomplete run')
    args=parser.parse_args()
    require(__debug__ and sys.flags.isolated,'Run using python -I without -O')
    manifest=json.loads((ROOT/'manifest.json').read_text())
    for name,expected in manifest.items():
        require(sha(ROOT/name)==expected,'Invalid file '+name)
    sys.path.insert(0,str(ROOT))
    from p8_migrations import audit
    out=ROOT/time.strftime('run-%Y%m%d-%H%M%S')
    out.mkdir()
    report={'local':args.local,'quick':args.quick,'status':'incomplete','manifest':sha(ROOT/'manifest.json')}
    print('Evidence:',out,flush=True)
    def record(key,value):
        report[key]=value
        save(out/'report.json',report)
    def inspect(name):
        check=environment()
        record(name,check)
        if not args.local:
            require(not check['adapters'] and not check['routes'] and not check['tools'],
                    'Expected offline Windows and no developer tools on PATH, see report.json')
    inspect('before')
    env=os.environ.copy()
    for key in ['AUDIVERIS_HOME','JAVA_HOME']:
        require(env.get(key) and Path(env[key]).is_absolute(), 'Set '+key+' to an absolute directory')
    env['DUOSCORE_PYTHON']=sys.executable
    env['PATH']=os.pathsep.join([str(Path(env['JAVA_HOME'])/'bin'),str(Path(sys.executable).parent),
                                 os.environ['SystemRoot']+r'\System32',os.environ['SystemRoot']])
    for key in ('DART_SDK','FLUTTER_ROOT','PUB_CACHE','CLASSPATH','PYTHONPATH'):
        env.pop(key,None)
    jar=Path(env['AUDIVERIS_HOME'])/'app/audiveris.jar'
    record('productionCounts',smoke(out,env))
    record('engineHash',sha(jar))
    app=stage(out,env)
    record('migrationSeconds',run_phase(app,'migrate',env))
    audit(app)
    record('checkSeconds',run_phase(app,'check',env))
    record('queueSeconds',run_phase(app,'queue',env))
    record('missingSeconds',run_phase(app,'queueMissing',broken_copy(out,env)))
    require(sha(jar)==report['engineHash'],'Engine changed')
    if not args.quick:
        record('matrixSeconds',run_phase(app,'matrix',env))
        record('matrix',score(app))
    inspect('after')
    record('status','partial' if args.quick else 'local-only' if args.local else 'automated-checks-complete')
    print(report['status'])


if __name__=='__main__':
    main()
