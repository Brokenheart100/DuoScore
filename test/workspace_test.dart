import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);

void main() {
  late Directory root;
  late File file;
  late WorkspaceDatabase db;
  late LocalLibrary repo;
  void connect() {
    db = WorkspaceDatabase.file(file);
    repo = LocalLibrary(
      db,
      root,
      (_) async => [
        for (final a in [0, 90, 180, 270]) PageGeometry(box, box, a),
      ],
    );
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('双谱 ');
    file = File('${root.path}/test.db');
    connect();
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  test('same name, durable ordered pages, managed copy and schema', () async {
    final pdf = File('${root.path}/乐谱 1.pdf');
    await pdf.writeAsString('first');
    final a = await repo.importPdf(pdf.path);
    await pdf.writeAsString('second');
    final b = await repo.importPdf(pdf.path);
    await pdf.delete();
    expect(a.id, isNot(b.id));
    expect(a.digest, isNot(b.digest));
    await db.close();
    connect();
    expect((await repo.recent().first).map((e) => e.id), [b.id, a.id]);
    for (final score in [a, b]) {
      final restored = await repo.reopen(score.id);
      expect(restored.digest, score.digest);
      expect(restored.pages.map((p) => p.rotation), [0, 90, 180, 270]);
      expect(restored.pages.first.crop, box);
    }
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    expect(
      (await db.customSelect('PRAGMA foreign_keys').getSingle())
          .data
          .values
          .single,
      1,
    );
    await File(a.source).writeAsString('corrupted');
    await expectLater(repo.reopen(a.id), throwsA(isA<LibraryError>()));
    expect((await repo.reopen(b.id)).digest, b.digest);
  });

  test(
    'Riverpod keeps B isolated after replacing A, releases last listener',
    () async {
      final input = File('test/fixtures/p1/混合 旋转.pdf');
      final a = await repo.importPdf(input.path),
          b = await repo.importPdf(input.path);
      final scope = ProviderContainer.test(
        overrides: [libraryProvider.overrideWithValue(repo)],
      );
      final watchA = revisionProvider(a.id), watchB = revisionProvider(b.id);
      final first = scope.listen(watchA, (_, _) {});
      expect(await scope.read(watchA.future), 0);
      first.close();
      final values = <int>[];
      final second = scope.listen(watchB, (_, v) {
        if (v.hasValue) values.add(v.requireValue);
      });
      expect(await scope.read(watchB.future), 0);
      await scope.pump();
      expect(scope.read(watchA.exists), isFalse);
      Future<void> revise(String id, int n) async {
        await (db.update(db.projects)..where((p) => p.workspaceId.equals(id)))
            .write(ProjectsCompanion(revision: Value(n)));
      }

      await revise(a.id, 7);
      expect(await repo.watchRevision(a.id).first, 7);
      await revise(b.id, 3);
      for (int i = 0; i < 50 && values.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(values, [0, 3]);
      debugPrint('M6 B projections=$values (A changed to 7, B changed to 3)');
      second.close();
      await scope.pump();
      expect(scope.read(watchB.exists), isFalse);
    },
  );
  test('open a retained v1 database and verify stable IDs', () async {
    await db.close();
    await File('test/fixtures/p1/workspace_v1.sqlite').copy(file.path);
    connect();
    final projects = await repo.recent().first;
    expect(projects.map((p) => p.id), [
      '2c7e33cf8fe6ccff446f8a71f2496d58',
      '66e8a1188b5149333de990118191ee27',
    ]);
    expect((await db.orderedPages(projects.first.id)).map((p) => p.rotation), [
      0,
      90,
      180,
      270,
    ]);
    expect(
      (await root.list().where((entry) => entry.path.endsWith('.bak')).length),
      1,
    );
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      7,
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test('migration error preserves old file and recovery copy', () async {
    await repo.importPdf('test/fixtures/p1/混合 旋转.pdf');
    await db.customStatement('PRAGMA foreign_keys=OFF');
    await db.customStatement(
      "UPDATE pages SET workspace_id='orphan' WHERE number=1",
    );
    await db.customStatement('PRAGMA user_version=1');
    await db.close();
    final bytes = await file.readAsBytes();
    connect();
    await expectLater(repo.recent().first, throwsA(anything));
    await db.close();
    final backup =
        (await root.list().where((e) => e.path.endsWith('.bak')).first) as File;
    expect(await backup.length(), greaterThan(0));
    expect(await file.readAsBytes(), bytes);
    connect();
  });
  test('retained v2 restores decisions, active batch and stable IDs', () async {
    await db.close();
    await File('test/fixtures/p2/workspace_v2.sqlite').copy(file.path);
    connect();
    final id = (await repo.recent().first).single.id;
    final store = RecognitionStore(db);
    final rows = await store.statuses(id).first;
    expect(rows.map((e) => e.selected), ['Bravura', 'Leland', 'Primus']);
    expect(rows.map((e) => e.reason), everyElement('font-hint'));
    expect(rows.first.active, '1798515440318441-956084519');
    final notes = await store.heads(id, 1, rows.first.active!);
    expect(notes.map((n) => n['uid']), contains('b6289e79936a25dd61ab7520'));
    expect((await db.select(db.notes).get()).length, 306);
    expect((await store.options(id)).dpi, 288);
    expect(await db.customSelect('pragma foreign_key_check').get(), isEmpty);
  });
  test('future schema is refused and existing data survives', () async {
    final score = await repo.importPdf('test/fixtures/p1/混合 旋转.pdf');
    await db.customStatement('PRAGMA user_version = 99');
    await db.close();
    connect();
    final snapshot = await file.readAsBytes();
    await expectLater(
      db.byId(score.id).getSingle(),
      throwsA(predicate<Object>((e) => e.toString().contains('不支持的工作区版本 99'))),
    );
    await db.close();
    expect(await file.readAsBytes(), snapshot);
    connect();
  });
  test('pure domain', () {
    for (final file in Directory(
      'lib/domain',
    ).listSync(recursive: true).whereType<File>()) {
      expect(
        file.readAsStringSync(),
        isNot(
          contains(
            RegExp("import '(package:|dart:ui|dart:io|[.][.]/(app|data|ui))"),
          ),
        ),
      );
    }
  });
}
