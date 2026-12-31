"""Assemble the private offline Windows build using installed, known-good runtimes."""
import argparse
import hashlib
import importlib.metadata as metadata
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED

PROJECT = Path(__file__).resolve().parents[1]
RELEASE = PROJECT/'build/windows/x64/runner/Release'
JAR_HASH = '47d8e482d6566ebb64d5e8bd121f6a381ca8cef27521000b861885a19413b428'


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def copy_python(target):
    require(sys.platform == 'win32' and sys.maxsize > 2**32 and sys.version_info[:2] == (3, 14),
            'Select Python 3.14 x64 with -Python')
    base = Path(sys.base_prefix)
    target.mkdir()
    for name in ('python.exe', 'python3.dll', 'python314.dll', 'LICENSE.txt'):
        shutil.copy2(base/name, target/name)
    for lib in base.glob('vcruntime*.dll'):
        shutil.copy2(lib, target/lib.name)
    skip = shutil.ignore_patterns('__pycache__', '*.pyc', 'site-packages', 'test', 'tests',
                                  'ensurepip', 'idlelib', 'mupdf-devel')
    shutil.copytree(base/'DLLs', target/'DLLs', ignore=skip)
    shutil.copytree(base/'Lib', target/'Lib', ignore=skip)
    site = target/'Lib/site-packages'
    versions = {'python':sys.version.split()[0]}
    for module, version in [('pymupdf', '2.3'), ('fontTools', '4.62.1')]:
        dist = metadata.distribution(module)
        require(dist.version == version, f'Expected {module}=={version}, got {dist.version}')
        shutil.copytree(dist.locate_file(module), site/module, ignore=skip)
        for f in dist.files or ():
            if f.parts[0].endswith('.dist-info') and (f.name in ('METADATA', 'WHEEL') or
                    'license' in str(f).lower() or 'copying' in str(f).lower()):
                (site/f).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(f.locate(), site/f)
        versions[module] = version
    # Ignore registry, user site and PYTHONPATH, including stale Python installations.
    (target/'python314._pth').write_text('DLLs\nLib\nLib/site-packages\n.\n', encoding='ascii')
    return versions


def stage(dest, omr, jdk, crt):
    require(sha(omr/'app/audiveris.jar') == JAR_HASH, 'Expected the verified Audiveris 5.11.0 Windows build')
    release = (jdk/'release').read_text(encoding='utf8')
    require('JAVA_VERSION="25.' in release and 'OS_ARCH="x86_64"' in release, 'Expected JDK 25 x64')
    require((jdk/'bin/javac.exe').is_file(), 'javac.exe is required')
    require('x64' in [p.lower() for p in crt.parts] and (crt/'msvcp140.dll').is_file(),
            'Expected x64 Microsoft Visual C++ CRT redistributable directory')
    for name in ('duoscore.exe','data/app.so','data/flutter_assets/NativeAssetsManifest.json',
                 'sqlite3.dll','pdfium.dll','flutter_windows.dll','pdfrx_pdfium_gate.dll'):
        require((RELEASE/name).is_file(),f'Missing release file {name}')
    for script in ('DuoExtract.java','prepare_page.py','export_pdf.py'):
        require(sha(RELEASE/'data/flutter_assets/assets/omr'/script)==sha(PROJECT/'assets/omr'/script),
                'Rebuild Windows Release before packaging')
    shutil.copytree(RELEASE,dest,ignore=shutil.ignore_patterns('native_assets.json','*.pdb','*.log','__pycache__'))
    for dll in crt.glob('*.dll'):
        shutil.copy2(dll,dest/dll.name)
    runtime = dest/'runtime'
    # Only app/*.jar is on the classpath. Do not include the separate GUI and its JRE.
    jars = runtime/'audiveris/app'
    jars.mkdir(parents=True)
    for jar in (omr/'app').glob('*.jar'):
        shutil.copy2(jar,jars/jar.name)
    shutil.copytree(jdk,runtime/'jdk')
    versions = copy_python(runtime/'python')
    versions.update(audiveris='5.11.0',jdk=re.search(r'JAVA_VERSION="([^"]+)"',release)[1],
                    jars=len(list(jars.glob('*.jar'))))
    shutil.copy2(PROJECT/'docs/portable.md',dest/'README.md')
    env = dict(os.environ, PATH=str(Path(os.environ['SystemRoot'])/'System32'))
    for key in ['JAVA_HOME','AUDIVERIS_HOME','DUOSCORE_PYTHON','PYTHONPATH','PYTHONHOME',
                '_JAVA_OPTIONS','JAVA_TOOL_OPTIONS','JDK_JAVA_OPTIONS','CLASSPATH']:
        env.pop(key,None)
    for command in [
        [runtime/'jdk/bin/java.exe','-version'], [runtime/'jdk/bin/javac.exe','-version'],
        [runtime/'python/python.exe','-I','-B','-c',
         'import pymupdf,fontTools,sys; from pathlib import Path; from fontTools.ttLib import TTFont; '
         'print(pymupdf.VersionBind,fontTools.__version__); '
         'assert all(Path(m.__file__).is_relative_to(Path(sys.executable).parent) for m in (pymupdf,fontTools))']]:
        subprocess.run(command,cwd=dest,env=env,check=True,timeout=60)
    (dest/'DuoScore.runtime.json').write_text(json.dumps(versions,indent=2),encoding='utf8')
    return versions


def package(output, omr, jdk, crt):
    output.mkdir(parents=True,exist_ok=True)
    version = re.search(r'^version: ([\d.]+)',(PROJECT/'pubspec.yaml').read_text(),re.M)[1]
    target = output/f'DuoScore-{version}-Windows-x64-Portable.zip'
    with tempfile.TemporaryDirectory(dir=output) as work:
        dest = Path(work)/'DuoScore'
        versions = stage(dest,omr,jdk,crt)
        files = {f.relative_to(dest).as_posix():f for f in dest.rglob('*') if f.is_file()}
        for name in files:
            require(not name.lower().endswith(('.sqlite','.duoscore','.log','.pyc','.pdb')),name)
        hashes = {k:sha(f) for k,f in sorted(files.items())}
        temporary = Path(work)/target.name
        with ZipFile(temporary,'w',compression=ZIP_DEFLATED,compresslevel=5) as z:
            for name in hashes:
                z.write(files[name],name)
        with ZipFile(temporary) as z:
            require(len(z.namelist())==len(hashes),'Unexpected archive size')
            for name,expected in hashes.items():
                with z.open(name) as src:
                    require(hashlib.file_digest(src,'sha256').hexdigest()==expected,name)
        temporary.replace(target)
    result = dict(name=target.name,sha256=sha(target),bytes=target.stat().st_size,versions=versions,files=hashes)
    target.with_suffix('.json').write_text(json.dumps(result,indent=2),encoding='utf8')
    print(target, result['bytes'], result['sha256'],versions)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    for key in ('output','omr','jdk','crt'):
        parser.add_argument('--'+key,required=True,type=Path)
    package(**{k:v.resolve() for k,v in vars(parser.parse_args()).items()})
