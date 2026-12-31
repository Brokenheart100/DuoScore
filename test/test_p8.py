"""P8 kit uses only copies of the selected resources, including failure tests."""
import json
import sqlite3
from types import SimpleNamespace
import zipfile
from contextlib import closing
from pathlib import Path

import pytest

from tool.verification import p8_migrations, p8_visit


def test_primus_fault_affects_only_the_staged_engine(tmp_path):
    engine = tmp_path/'original'
    app = engine/'app'
    app.mkdir(parents=True)
    (app/'other.jar').write_bytes(b'dependency')
    jar = app/'audiveris.jar'
    with zipfile.ZipFile(jar, 'w') as z:
        for name in ['res/Bravura.otf', 'res/Primus.ttf', 'res/Leland.otf']:
            z.writestr(name, name)
    digest = p8_visit.sha(jar)
    env = {'AUDIVERIS_HOME': str(engine), 'JAVA_HOME': 'jdk'}
    changed = p8_visit.broken_copy(tmp_path, env)
    copied = Path(changed['AUDIVERIS_HOME'])/'app'
    assert env['AUDIVERIS_HOME'] == str(engine)
    assert changed['JAVA_HOME'] == env['JAVA_HOME']
    assert p8_visit.sha(jar) == digest
    assert (copied/'other.jar').read_bytes() == b'dependency'
    with zipfile.ZipFile(copied/'audiveris.jar') as z:
        assert z.namelist() == ['res/Bravura.otf', 'res/Leland.otf']
        assert z.testzip() is None
    with pytest.raises(FileExistsError):
        p8_visit.broken_copy(tmp_path, env)


def test_portable_migration_seeds_match_repo_and_detect_damage(tmp_path):
    dev, portable = tmp_path/'dev', tmp_path/'portable'
    dev.mkdir()
    portable.mkdir()
    p8_migrations.prepare(dev)
    p8_migrations.prepare(portable, dev)
    reference = json.loads((dev/'before.json').read_text())
    assert json.loads((portable/'before.json').read_text()) == reference
    assert reference['future.sqlite']['version'] == 99
    assert reference['broken.sqlite']['fk'] > 0
    for version in range(1, 8):
        state = reference[f'v{version}.sqlite']
        assert state['version'] == version and state['fk'] == 0
        assert state['tables']['projects'][0] >= 1
    path = portable/'v7.sqlite'
    with closing(sqlite3.connect(path)) as db:
        db.execute('UPDATE projects SET revision=revision+1')
        db.commit()
    changed = p8_migrations.snapshot(path)['tables']['projects']
    unchanged = reference['v7.sqlite']['tables']['projects']
    assert changed[0] == unchanged[0] and changed[1] != unchanged[1]


def test_connected_host_cannot_be_certified(tmp_path, monkeypatch):
    monkeypatch.setattr(p8_visit, 'ROOT', tmp_path)
    monkeypatch.setattr(p8_visit, 'environment', lambda: {'adapters':1,'routes':1,'tools':[]})
    monkeypatch.setattr(p8_visit.sys, 'argv', ['verify.py'])
    monkeypatch.setattr(p8_visit, 'sys', SimpleNamespace(flags=SimpleNamespace(isolated=1), path=[]))
    monkeypatch.syspath_prepend(str(Path(p8_migrations.__file__).parent))
    (tmp_path/'manifest.json').write_text('{}')
    with pytest.raises(RuntimeError, match='Expected offline'):
        p8_visit.main()
    report = json.loads(next(tmp_path.glob('run-*/report.json')).read_text())
    assert report['status'] == 'incomplete' and not report['local']
    assert 'productionCounts' not in report
