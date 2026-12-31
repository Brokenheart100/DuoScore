"""Build a separate, relocatable acceptance kit without installing build tools."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from p7_release import digest
import json
import shutil
import sys


def build(base, qa):
    root = base/'kit'
    root.mkdir(parents=True)
    shutil.copytree(qa, root/'qa', ignore=shutil.ignore_patterns('native_assets.json'))
    with ZipFile(base/'DuoScore-P8-Windows-x64.zip') as z:
        assert digest(Path(z.filename)) == json.loads((base/'package.json').read_text())['sha256']
        z.extractall(root/'release')
    for name in ['sqlite3.dll','pdfium.dll','flutter_windows.dll','data/flutter_assets/assets/omr/DuoExtract.java']:
        assert digest(root/'release'/name)==digest(root/'qa'/name)
    assert digest(root/'release/data/app.so')!=digest(root/'qa/data/app.so')
    inputs=root/'inputs'
    inputs.mkdir()
    shutil.copy2('artifacts/verification/P7/H/H.duoscore', inputs/'H.duoscore')
    shutil.copy2('test/fixtures/p8/G.pdf',inputs/'G.pdf')
    for v in range(1,8):
        shutil.copy2(f'test/fixtures/p{v}/workspace_v{v}.sqlite',inputs/f'v{v}.sqlite')
    for path in Path('test/fixtures/p0').glob('*.pdf'):
        shutil.copy2(path,inputs/path.name)
    for src in ['tool/omr_probe/engine.py','tool/omr_probe/policy.json','tool/verification/geometry.py',
                'tool/verification/metrics.py','tool/verification/p2_report.py','tool/verification/isolated_report.py']:
        dest=root/'audit'/src
        dest.parent.mkdir(exist_ok=True,parents=True)
        shutil.copy2(src,dest)
    labels=root/'audit/test/fixtures/p0'
    labels.mkdir(parents=True)
    for path in Path('test/fixtures/p0').glob('*.json'):
        shutil.copy2(path,labels/path.name)
    shutil.copy2('tool/requirements-p0.txt',root)
    shutil.copy2('tool/verification/p8_migrations.py',root)
    shutil.copy2('tool/verification/p8_visit.py',root/'verify.py')
    shutil.copy2('docs/offline.md',root/'offline.md')
    shutil.copy2('docs/verification/P8-field.md',root/'README.md')
    hashes={p.relative_to(root).as_posix():digest(p) for p in root.rglob('*') if p.is_file()}
    (root/'manifest.json').write_text(json.dumps(hashes,indent=2))
    target=base/'DuoScore-P8-Offline-Checks.zip'
    with ZipFile(target,'w',compression=ZIP_DEFLATED) as z:
        for f in sorted(root.rglob('*')):
            if f.is_file():
                z.write(f, f.relative_to(root))
    with ZipFile(target) as z:
        assert z.testzip() is None
    (base/'kit.sha256').write_text(digest(target)+'  '+target.name+'\n')


if __name__=='__main__':
    base=Path(sys.argv[1])
    build(base,Path(sys.argv[2]) if len(sys.argv)>2 else base/'qa-reader')
