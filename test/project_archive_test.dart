import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/services/project_package.dart';
import 'package:duoscore/data/services/pdf_export.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

void main() {
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  const geometry = PageGeometry(box, box, 0);
  late Directory root;
  late File input, output;
  late LocalLibrary lib;
  late WorkspaceDatabase db;
  Future<void> connect(String name, {int pages = 1}) async {
    db = WorkspaceDatabase.file(File('${root.path}/$name.sqlite'));
    lib = LocalLibrary(db, root, (_) async => List.filled(pages, geometry));
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('DuoScore P7 ');
    input = await File('test/fixtures/p0/B-1.pdf').copy('${root.path}/原稿.pdf');
    output = File('${root.path}/工程.duoscore');
    await connect('start');
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  test(
    'P7.1 v6 real edits migrate, move, restore from archive in empty DB',
    () async {
      await db.close();
      final fixture = File('test/fixtures/p6/workspace_v6.sqlite');
      final old = await fileHash(fixture);
      await fixture.copy('${root.path}/v6.sqlite');
      await connect('v6');
      final project = (await db.select(db.projects).get()).single;
      final id = project.workspaceId;
      await Directory('${root.path}/sources').create();
      await input.copy('${root.path}/${project.source}');
      final e = Editor(db, id);
      final job = (await db.select(db.pagePublications).get()).single.active;
      final k = (workspace: id, page: 1, job: job);
      final mark = (await e.marks(k)).first;
      await e.patch(k, '锁定与删除', {
        mark.id: {'frozen': mark.toJson()},
        (await e.marks(k)).last.id: {'deleted': true},
      });
      final manual = await e.add(k, const Pt(75, 46), 'C5');
      await e.patch(k, '移位与颜色', {
        manual: {
          'x': 85.0,
          'y': 58.0,
          'opacity': .75,
          'color': 0xff9b3428,
          'dots': 1,
        },
      });
      await e.preset(k, '打印', {'bold': true, 'font': 'Georgia'});
      final a = lib.archives;
      final expectedMarks = (await e.marks(k)).map((m) => m.toJson()).toList();
      final before = await a.snapshot(id);
      expect(before.tables['pending_edits'], hasLength(28));
      await a.save(id, output.path);
      final second = '${root.path}/副本.duoscore';
      await a.save(id, second, overwrite: true);
      final moved = await File(second).rename('${root.path}/移动.duoscore');
      await input.delete();
      await File('${root.path}/${project.source}').delete();
      await db.close();
      await connect('empty');
      final copy = (await lib.archives.open(moved.path))!;
      expect(copy, isNot(id));
      expect((await lib.reopen(copy)).digest, project.digest);
      final after = await lib.archives.snapshot(copy);
      expect(after.header, before.header);
      final imported = Editor(db, copy);
      final page = (workspace: copy, page: 1, job: job);
      expect(
        (await imported.marks(page)).map((m) => m.toJson()),
        expectedMarks,
      );
      for (final name in portableTables) {
        expect(after.tables[name], before.tables[name], reason: name);
      }
      expect(await fileHash(fixture), old);
      expect(await db.select(db.pageMasks).get(), isEmpty);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      printOnFailure('tables ${after.tables.keys}');
    },
  );

  test('P7.2 invalid, traversal, future, missing references, failure, backup and legacy migration', () async {
    final score = await lib.importPdf(input.path);
    final a = lib.archives, id = score.id;
    await seed(RecognitionStore(db), score, [
      [fixtureHead(1, const Pt(50, 80))],
    ]);
    await a.save(id, output.path);
    final first = await output.readAsBytes();
    await expectLater(
      a.save(
        id,
        output.path,
        hook: (stage) async {
          if (stage == 'beforeReplace') {
            throw const FileSystemException('disk full');
          }
        },
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await output.readAsBytes(), first);
    await a.save(id, output.path);
    expect(await File('${output.path}.bak').readAsBytes(), first);
    final bad = File('${root.path}/bad.duoscore');
    Future<void> change(String kind) async {
      final entries = {
        for (final e in ZipDecoder().decodeBytes(first)) e.name: e.content,
      };
      final manifest = jsonDecode(utf8.decode(entries['manifest.json']!));
      if (kind == 'future') manifest['version'] = 99;
      if (kind == 'legacy') {
        manifest['version'] = 0;
        manifest['pageCount'] = manifest.remove('pages').length;
      }
      if (kind == 'escape') entries['../escape'] = utf8.encode('evil');
      if (kind == 'badPdf') entries['source/original.pdf'] = utf8.encode('bad');
      if (kind == 'group') {
        const name = 'annotations/page-1.json';
        final page = jsonDecode(utf8.decode(entries[name]!));
        page['annotation_groups'][0]['payload'] = jsonEncode(['removed']);
        entries[name] = utf8.encode(jsonEncode(page));
        manifest['files'][name] = checksum(entries[name]!);
      }
      if (kind == 'broken') {
        const name = 'recognition/score.json';
        final score = jsonDecode(utf8.decode(entries[name]!));
        score['page_publications'][0]['active'] = 'missing';
        entries[name] = utf8.encode(jsonEncode(score));
        manifest['files'][name] = checksum(entries[name]!);
      }
      entries['manifest.json'] = utf8.encode(jsonEncode(manifest));
      final zip = Archive();
      for (final e in entries.entries) {
        zip.addFile(
          ArchiveFile.bytes(e.key, e.value)..compression = CompressionType.none,
        );
      }
      await bad.writeAsBytes(
        kind == 'corrupt'
            ? first.take(23).toList()
            : ZipEncoder().encodeBytes(zip),
      );
    }

    for (final kind in [
      'future',
      'escape',
      'badPdf',
      'group',
      'broken',
      'corrupt',
    ]) {
      await change(kind);
      final hash = await fileHash(bad);
      await expectLater(a.open(bad.path), throwsA(anything), reason: kind);
      if (kind == 'future') {
        await expectLater(
          a.save(id, bad.path, overwrite: true),
          throwsA(isA<LibraryError>()),
        );
      }
      expect(await fileHash(bad), hash);
      expect(await db.select(db.projects).get(), hasLength(1));
      expect(await Directory('${root.path}/sources').list().length, 1);
    }
    expect(await File('${root.path}/escape').exists(), false);
    expect(await fileHash(input), score.digest);
    await change('legacy');
    final hash = await fileHash(bad);
    final copy = await a.open(bad.path);
    expect((await a.snapshot(copy!)).tables, (await a.snapshot(id)).tables);
    expect(await fileHash(bad), hash);
  });

  test(
    'P7.5 R+1 while saving R, conflict, preserve both and serialize',
    () async {
      final score = await lib.importPdf(input.path);
      final a = lib.archives, id = score.id, store = RecognitionStore(db);
      await a.save(
        id,
        output.path,
        hook: (stage) async {
          if (stage == 'snapshot') {
            await store.configure(id, const RecognitionOptions(mode: 'Primus'));
          }
        },
      );
      final row = await db.byId(id).getSingle();
      expect(row.revision, 1);
      expect(row.archivedRevision, 0);
      expect(await a.open(output.path, choose: (_, _) async => true), id);
      expect(await a.open(output.path, choose: (_, _) async => null), isNull);
      final copy = (await a.open(output.path, choose: (_, _) async => false))!;
      expect((await store.options(copy)).mode, 'auto');
      expect((await store.options(id)).mode, 'Primus');
      expect(
        await Future.wait([a.save(id, output.path), a.save(id, output.path)]),
        [1, 1],
      );
      await expectLater(
        a.save(copy, output.path),
        throwsA(isA<LibraryError>()),
      );
    },
  );

  test(
    'P7.3 preflight and cancellation leave source and archive state intact',
    () async {
      await db.close();
      await connect('four', pages: 4);
      final score = await lib.importPdf(input.path);
      final store = RecognitionStore(db);
      await seed(store, score, [
        [
          fixtureHead(1, const Pt(120, 120)),
          fixtureHead(2, const Pt(180, 120)),
          fixtureHead(3, const Pt(250, 120)),
        ],
      ]);
      final e = Editor(db, score.id),
          k = (workspace: score.id, page: 1, job: 'seed');
      final rows = await e.marks(k);
      await e.patch(k, 'preflight', {
        rows.first.id: {'deleted': true},
        for (final m in rows.skip(1)) m.id: {'x': 120, 'y': 150},
      });
      await store.begin(score, 'bad', [2], const RecognitionOptions(), 'test');
      await store.claim(score.id, 'bad', 2);
      await store.fail(score.id, 'bad', 2, 'test');
      await store.finish(score.id, 'bad', 'done');
      final plan = await ExportPlan.prepare(db, score);
      expect(plan.count, 2);
      expect(plan.warnings.first, contains('缺失标注 1'));
      expect(plan.warnings.first, contains('冲突 1'));
      expect(plan.warnings[1], contains('识别失败 1'));
      expect(plan.warnings.last, contains('第 4 页　未识别 1'));
      expect((await db.byId(score.id).getSingle()).archivedRevision, isNull);
      await expectLater(
        guardDestination(input.path, '.pdf', [plan.original], score.digest),
        throwsA(isA<LibraryError>()),
      );
      expect(await fileHash(input), score.digest);
    },
  );
}
