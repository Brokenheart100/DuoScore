"""Package only the normal Windows build. Exercise the extracted files independently."""
import json
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
from p7_release import digest, release


def package(base):
    target = base/'DuoScore-P8-Windows-x64.zip'
    files = {p.relative_to(release).as_posix():p for p in release.rglob('*') if p.is_file()}
    assert {'duoscore.exe','data/app.so','sqlite3.dll','pdfium.dll','flutter_windows.dll',
            'file_selector_windows_plugin.dll','pdfrx_pdfium_gate.dll'} <= files.keys()
    assert digest(files['data/app.so']) != digest(base/'qa-reader/data/app.so')
    for name in ['DuoExtract.java','prepare_page.py','export_pdf.py']:
        assert digest(files['data/flutter_assets/assets/omr/'+name]) == digest(Path('assets/omr')/name)
    files['offline.md'] = Path('docs/offline.md')
    files['check-offline.ps1'] = Path('tool/check-offline.ps1')
    # The test runner leaves a host-only sidecar with build paths. Windows
    # Release resolves DLLs through the bundled NativeAssetsManifest instead.
    files.pop('native_assets.json',None)
    manifest=json.loads(files['data/flutter_assets/NativeAssetsManifest.json'].read_text())
    for _,dll in manifest['native-assets']['windows_x64'].values():
        assert dll in files and Path(dll).name==dll
    assert not any(p.suffix.lower() in ('.sqlite','.db','.pdf','.log','.duoscore','.bak','.pyc','.pdb') for p in files.values())
    hashes = {k:digest(p) for k,p in sorted(files.items())}
    with ZipFile(target,'w',compression=ZIP_DEFLATED) as z:
        for k in hashes:
            z.write(files[k],k)
    with ZipFile(target) as z:
        assert z.testzip() is None and set(z.namelist()) == set(files)
        import hashlib
        for k,h in hashes.items():
            assert hashlib.sha256(z.read(k)).hexdigest()==h
    report={'sha256':digest(target),'bytes':target.stat().st_size,'files':hashes}
    (base/'package.json').write_text(json.dumps(report,indent=2))
    print(target, report['sha256'], len(hashes), report['bytes'])


if __name__=='__main__':
    package(Path(sys.argv[1]))
