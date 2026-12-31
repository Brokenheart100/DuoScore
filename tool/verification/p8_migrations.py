"""Compare every retained row, including blobs, using a separate SQLite reader."""
import hashlib
import json
import shutil
import sqlite3
import sys
from contextlib import closing
from pathlib import Path


def snapshot(path):
    with closing(sqlite3.connect(path.as_uri() + '?mode=ro', uri=True)) as db:
        assert db.execute('pragma integrity_check').fetchall() == [('ok',)]
        tables = {}
        for name, in db.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"):
            rows = sorted(repr(row) for row in db.execute(f'SELECT * FROM "{name}"'))
            tables[name] = [len(rows), hashlib.sha256(repr(rows).encode()).hexdigest()]
        return {'version': db.execute('pragma user_version').fetchone()[0],
                'fk': len(db.execute('pragma foreign_key_check').fetchall()), 'tables': tables}


def prepare(root, fixtures=None):
    for i in range(1, 8):
        source = fixtures/f'v{i}.sqlite' if fixtures else Path(f'test/fixtures/p{i}/workspace_v{i}.sqlite')
        shutil.copyfile(source, root/f'v{i}.sqlite')
    for name, sql in [('future', 'PRAGMA user_version=99'),
                      ('broken', "UPDATE pages SET workspace_id='orphan-' || workspace_id WHERE number=1")]:
        path = root/f'{name}.sqlite'
        shutil.copyfile(root/'v1.sqlite', path)
        with closing(sqlite3.connect(path)) as db:
            db.execute('pragma foreign_keys=off')
            db.execute(sql)
            db.commit()
    (root/'before.json').write_text(json.dumps({f.name: snapshot(f) for f in root.glob('*.sqlite')}))


def audit(root):
    report = {}
    before = json.loads((root/'before.json').read_text())
    for name, old in before.items():
        new = snapshot(root/name)
        backups = list(root.glob(name+'.v*.bak'))
        if name.startswith('v'):
            assert new['version'] == 7 and new['fk'] == 0 and len(new['tables']) == 24
            assert all(new['tables'][k] == v for k,v in old['tables'].items())
            assert all(not v[0] for k,v in new['tables'].items() if k not in old['tables'])
        else:
            assert new == old
        if old['version'] < 7:
            assert len(backups) == 1 and snapshot(backups[0]) == old
        report[name] = {'version': new['version'], 'unchangedRows': sum(v[0] for v in old['tables'].values()),
                        'fk': new['fk'], 'backups': len(backups)}
    log = (root/'migrate.log').read_text(encoding='utf8')
    assert log.count('listeners=0 rename=ok') == 10 and log.rstrip().endswith('done')
    (root.parent/'migration.json').write_text(json.dumps(report, indent=2))
    print(report)


if __name__ == '__main__':
    audit(Path(sys.argv[1]).resolve()/'migrate/app')
