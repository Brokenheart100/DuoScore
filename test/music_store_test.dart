import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> snapshot(WorkspaceDatabase db) async => [
  for (final table in [
    'context_events',
    'corrections',
    'review_issues',
    'notes',
    'projects',
  ])
    for (final row
        in await db.customSelect('SELECT * FROM $table ORDER BY rowid').get())
      jsonEncode(row.data),
]..sort();

void main() {
  test('P3.5 v2 -> v7, M6 partial staff update, rollback, stale edit and restart', () async {
    final dir = await Directory.systemTemp.createTemp('DuoScore P3 ');
    final file = await File('test/fixtures/p2/workspace_v2.sqlite')
        .copy('${dir.path}/work.sqlite');
    var db = WorkspaceDatabase.file(file);
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final project = (await db.select(db.projects).get()).single;
    expect(await dir.list().where((f) => f.path.endsWith('.bak')).length, 1);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .first,
      7,
    );
    final key = (
      workspace: project.workspaceId,
      page: 1,
      job: (await db.select(db.pagePublications).get())
          .singleWhere((r) => r.number == 1)
          .active,
    );
    final store = MusicStore(db);
    final before = await store.open(key);
    expect(before.notes.length, 102);
    final h = before.notes;
    // Simulate a second, explicitly recognised treble clef in measure 3.
    for (final note in h.where((n) => n.head.staff == 1 && n.head.bar! >= 3)) {
      await db.customStatement(
        "UPDATE notes SET payload=json_set(payload,'\$.clefId','second') WHERE element=?",
        [note.head.id],
      );
    }
    final start = await store.open(key);
    final original = await snapshot(db);
    await expectLater(
      store.save(start, const MusicEdit.naming(500, Naming.fixed())),
      throwsFormatException,
    );
    final fix = MusicEdit.clef(h[2].head.id, 'F');
    await expectLater(
      MusicStore(
        db,
        beforeCommit: () => throw StateError('rollback'),
      ).save(start, fix),
      throwsStateError,
    );
    expect(await snapshot(db), original);
    final affected = await store.save(start, fix);
    final targets = h.sublist(2, 8).map((n) => n.head.id).toSet();
    expect(affected, targets);
    await expectLater(store.save(start, fix), throwsStateError);
    final middle = await store.open(key);
    expect(middle.revision, start.revision + 1);
    expect(middle.notes[1].clef, 'G');
    expect(middle.notes[2].clef, 'F');
    expect(middle.notes[7].clef, 'F');
    expect(middle.notes[8].clef, 'G');
    const region = MusicEdit.naming(2, Naming.movable(), end: 3, staff: 1);
    final ids = await store.save(middle, region);
    expect(ids, h.sublist(4, 8).map((n) => n.head.id).toSet());
    final done = await store.open(key);
    expect(done.issues, before.issues + 4);
    expect(
      (await db.select(db.reviewIssues).get()).map((r) => r.kind),
      containsAll(['tonality']),
    );
    expect(done.revision, start.revision + 2);
    expect(await store.save(done, region), isEmpty);
    final rows = await db.select(db.contextEvents).get();
    expect(
      rows
          .where((r) => r.revision > start.revision)
          .map((r) => r.element)
          .toSet(),
      targets,
    );
    expect(
      rows
          .where((r) => r.staff != 1)
          .every((r) => r.revision == start.revision),
      isTrue,
    );
    final saved = await snapshot(db);
    await db.close();
    db = WorkspaceDatabase.file(file);
    expect(await snapshot(db), saved);
    final reopened = await MusicStore(db).open(key);
    expect(
      reopened.notes.map((n) => n.toJson()),
      done.notes.map((n) => n.toJson()),
    );
    expect(
      reopened.edits.map((e) => e.toJson()),
      done.edits.map((e) => e.toJson()),
    );
    expect(reopened.revision, done.revision);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    // ignore: avoid_print
    print(
      'M6 revisions ${start.revision} -> ${done.revision}, clef=$affected, naming=$ids, issues=${done.issues}, untouched=${rows.length - affected.length}, rollback and restart snapshots equal',
    );
    expect(await MusicStore(db).save(reopened, region, remove: true), ids);
    expect((await MusicStore(db).open(key)).issues, before.issues);
  });
}
