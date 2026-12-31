import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:duoscore/data/database/annotation_store.dart';
import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/layout_repository.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/domain/engines/collision/occupancy.dart';
import 'package:duoscore/domain/engines/layout/adaptive.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:duoscore/ui/features/editor/annotation_model.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

void main() {
  const options = LayoutOptions();
  final white = Uint8List(200 * 240);
  final first = fixtureHead(1, const Pt(100, 70));
  final second = fixtureHead(2, const Pt(100, 170), staff: 2);
  final notes = scoreMusic([Head(first), Head(second)], []);
  final marks = layoutNotes(notes, 200, 240);
  List<Mark> solve(
    LayoutOptions settings, {
    Uint8List? pixels,
    List<Mark>? input,
    Set<String>? targets,
  }) => adaptLayout(
    marks: input ?? marks,
    notes: notes,
    ink: Occupancy(pixels ?? white, 200, 240, 1, 1),
    width: 200,
    height: 240,
    options: settings,
    targets: targets,
  );
  test('P5.2 thin pixels, clearance and off-page rectangle', () {
    final buffer = Uint8List(100)..[55] = 1;
    final mask = Occupancy(buffer, 10, 10, 1, 1);
    expect(mask.touches(const Bounds(3, 5, 1, 1), 0), isFalse);
    expect(mask.touches(const Bounds(3, 5, 1, 1), 1.1), isTrue);
    expect(mask.touches(const Bounds(0, 0, 1, 1), .1), isTrue);
    expect(mask.touches(const Bounds(4.9, 5, .2, 1), 0), isTrue);
    final block = Uint8List(white.length)..fillRange(0, white.length, 1);
    final results = solve(options, pixels: block);
    expect(results.map((m) => m.conflict), everyElement(Problem.layoutInk));
    expect(AnnotationModel().visible(results), isEmpty);
    expect(hitTestMarks(results, results.first.center), isNull);
    expect(hitTestMarks(results, results.first.anchor)?.id, results.first.id);
  });
  test('P5.4 seven placement rules, default spacing and flipped side', () {
    for (final mode in Placement.values) {
      final result = solve(LayoutOptions(preference: mode));
      final expected = switch (mode) {
        Placement.above => ['above', 'above'],
        Placement.inside => ['below', 'above'],
        Placement.outside => ['above', 'below'],
        _ => ['below', 'below'],
      };
      expect(result.map((m) => m.side), expected, reason: mode.name);
      expect(result.first.glyph.unit, closeTo(6.9, .001));
      if (mode == Placement.close) {
        expect(
          result.first.bounds.top,
          lessThan(solve(options).first.bounds.top),
        );
      }
    }
    final half = Uint8List(white.length)..fillRange(70 * 200, white.length, 1);
    expect(
      solve(const LayoutOptions(flip: false), pixels: half).first.conflict,
      Problem.layoutInk,
    );
    expect(solve(options, pixels: half).first.side, 'above');
    expect(
      () => const LayoutOptions(target: 5, minimum: 6).validate(),
      throwsFormatException,
    );
  });
  test('P5.4 width only fits minimum and offset only fits at 2 pt', () {
    Uint8List strip(int x0, int x1) {
      final pixels = Uint8List(white.length)..fillRange(0, white.length, 1);
      for (var y = 0; y < 240; y++) {
        pixels.fillRange(200 * y + x0, 200 * y + x1, 0);
      }
      return pixels;
    }

    final narrow = strip(97, 103);
    expect(
      solve(
        const LayoutOptions(target: 10, shrink: false),
        pixels: narrow,
      ).first.conflict,
      isNotNull,
    );
    final small = solve(const LayoutOptions(target: 10), pixels: narrow).first;
    expect(small.conflict, isNull);
    expect(small.glyph.unit, 5);
    final shift = strip(99, 105);
    expect(
      solve(
        const LayoutOptions(target: 5, offset: 0),
        pixels: shift,
      ).first.conflict,
      isNotNull,
    );
    expect(
      solve(const LayoutOptions(target: 5), pixels: shift).first.center.x,
      102,
    );
  });
  test('P5.2 protected obstacle blocks target, no reassignment', () {
    for (final flag in ['locked', 'manual']) {
      final other = Mark.fromJson({
        ...marks.last.toJson(),
        flag: true,
        'bounds': [70.0, 0.0, 60.0, 155.0],
      });
      final result = solve(options, input: [marks.first, other]);
      expect(result.first.conflict, Problem.layoutSpace);
      expect(identical(result.last, other), isTrue);
    }
  });
  test('P5.3 independent voices never invert and a chord stays together', () {
    final n = scoreMusic([
      Head(first),
      Head(fixtureHead(2, const Pt(100, 80), voice: 2, pitch: 'G4', line: 3)),
    ], []);
    final result = adaptLayout(
      marks: layoutNotes(n, 200, 240),
      notes: n,
      ink: Occupancy(white, 200, 240, 1, 1),
      width: 200,
      height: 240,
      options: options,
    );
    expect(result.first.side, result.last.side);
    expect(result.first.group, isNot(result.last.group));
    expect(result.first.bounds.bottom, lessThan(result.last.bounds.top));
  });
  test('P5.5 real v4 database migrates with backup and stable marks', () async {
    final d = await Directory.systemTemp.createTemp();
    final file = await File('test/fixtures/p4/workspace_v4.sqlite')
        .copy('${d.path}/db.sqlite');
    final db = WorkspaceDatabase.file(file);
    addTearDown(() async {
      await db.close();
      await d.delete(recursive: true);
    });
    expect(await db.select(db.annotations).get(), hasLength(20));
    expect(await db.select(db.pageMasks).get(), isEmpty);
    expect(await d.list().where((e) => e.path.endsWith('.bak')).length, 1);
    expect(await db.customSelect('pragma foreign_key_check').get(), isEmpty);
  });
  test(
    'P5.2/4/5 scope, forced conflicts, locked and manual, restart and rollback',
    () async {
      final root = await Directory.systemTemp.createTemp();
      final f = File('${root.path}/db.sqlite');
      var db = WorkspaceDatabase.file(f);
      addTearDown(() async {
        await db.close();
        await root.delete(recursive: true);
      });
      const box = (left: 0.0, bottom: 0.0, right: 200.0, top: 240.0);
      final library = LocalLibrary(
        db,
        root,
        (_) async => List.filled(2, const PageGeometry(box, box, 0)),
      );
      final score = await library.importPdf('test/fixtures/p0/A1-1.pdf');
      final rows = [
        for (var i = 1; i <= 6; i++)
          {...fixtureHead(i, Pt(i * 25.0, 70)), 'measure': i <= 2 ? '1' : '2'},
      ];
      await seed(RecognitionStore(db), score, [rows, rows]);
      var dao = AnnotationStore(db);
      final k = (workspace: score.id, page: 1, job: 'seed');
      final original = await dao.load(k);
      final chosen = original.firstWhere((m) => m.anchor.x == 25);
      final fixed = {
        for (final m in original.where((m) => m.anchor.x >= 125)) m.id,
      };
      for (final (i, id) in fixed.indexed) {
        final mark = original.singleWhere((m) => m.id == id);
        await db.customStatement(
          'UPDATE annotations SET payload=? WHERE element=?',
          [
            jsonEncode({
              ...mark.toJson(),
              (i == 0 ? 'locked' : 'manual'): true,
            }),
            id,
          ],
        );
      }
      Future<String> dump() async => jsonEncode({
        for (final t in [
          'styles',
          'annotations',
          'annotation_groups',
          'review_issues',
          'projects',
          'page_masks',
        ])
          t: [
            for (final r
                in await db
                    .customSelect('SELECT * FROM $t ORDER BY rowid')
                    .get())
              r.data,
          ],
      });
      final old = await dump();
      final rev = (await db.byId(score.id).getSingle()).revision;
      final events = <int>[];
      final ready = List.generate(3, (_) => Completer<void>());
      final watcher = dao.watch(score.id, 1).listen((page) {
        events.add(page.marks.where((m) => m.conflict != null).length);
        if (events.length <= 3) ready[events.length - 1].complete();
      });
      await ready.first.future;
      expect(events, [0]);
      final pixels = Uint8List(white.length)..fillRange(0, white.length, 1);
      Future<PageMask> loader(PageKey key) async => PageMask(
        workspaceId: key.workspace,
        job: key.job,
        number: key.page,
        pixelsWide: 200,
        pixelsHigh: 240,
        sx: 1,
        sy: 1,
        compressed: Uint8List.fromList(
          zlib.encode(key.page == 1 ? pixels : white),
        ),
      );
      const above = LayoutOptions(preference: Placement.above, flip: false);
      await expectLater(
        LayoutRepository(
          dao,
          beforeCommit: () => throw StateError('rollback'),
        ).reflow(
          score,
          k,
          LayoutScope.measure,
          above,
          selected: chosen,
          loadMask: loader,
        ),
        throwsStateError,
      );
      expect(await dump(), old);
      expect(events, [0]);
      final before = await dao.load(k);
      final one = await LayoutRepository(dao).reflow(
        score,
        k,
        LayoutScope.group,
        above,
        selected: chosen,
        loadMask: loader,
      );
      await ready[1].future;
      expect(one.conflicts, 1);
      for (final m in await dao.load(k)) {
        if (m.id != chosen.id) {
          expect(m.toJson(), before.singleWhere((b) => b.id == m.id).toJson());
        }
      }
      final measure = await LayoutRepository(dao)
          .reflow(score, k, LayoutScope.measure, above, selected: chosen);
      expect(measure.conflicts, 2);
      final refs = await dao.issues(score.id).first;
      expect(
        refs.map((r) => r.uid),
        unorderedEquals(before.where((m) => m.bar == 1).map((m) => m.id)),
      );
      for (final r in refs) {
        expect(r.position, before.singleWhere((m) => m.id == r.uid).anchor);
        expect(r.problem, Problem.layoutInk);
      }
      for (final m in await dao.load(k)) {
        if (m.bar != 1) {
          expect(m.toJson(), before.singleWhere((b) => b.id == m.id).toJson());
        }
      }
      final committed = (await db.byId(score.id).getSingle()).revision;
      expect(committed, rev + 2);
      await ready.last.future;
      await watcher.cancel();
      expect(events, [0, 1, 2]);
      debugPrint('M6 revision $rev -> $committed, pending stream $events');
      final saved = await dump();
      await db.close();
      db = WorkspaceDatabase.file(f);
      dao = AnnotationStore(db);
      expect(await dump(), saved);
      expect((await dao.rules(k))[chosen.group]?.toJson(), above.toJson());
      final secondKey = (workspace: k.workspace, page: 2, job: k.job);
      final outside = await dao.load(secondKey);
      final repo = LayoutRepository(dao);
      final full = await repo.reflow(score, k, LayoutScope.page, options);
      expect(full.conflicts, 4);
      expect(full.protected, 2);
      expect(jsonEncode(await dao.load(secondKey)), jsonEncode(outside));
      final book = await repo.reflow(
        score,
        k,
        LayoutScope.book,
        above,
        loadMask: loader,
      );
      expect(book.pages, 2);
      expect(book.protected, 2);
      expect(book.placed, 6);
      expect(book.conflicts, 4);
      for (final m in (await dao.load(k)).where((m) => fixed.contains(m.id))) {
        expect(m.toJson(), before.singleWhere((b) => b.id == m.id).toJson());
      }
      expect(
        (await dao.load(secondKey)).every((m) => m.side == 'above'),
        isTrue,
      );
      final music = MusicStore(db);
      final page = await music.open(secondKey);
      await music.save(page, MusicEdit.pitch(page.notes.first.head.id, 'C#5'));
      expect(
        (await dao.load(secondKey)).every((m) => m.side == 'above'),
        isTrue,
      );
      debugPrint(
        'M6 exact rollback and restart, conflicts 1/1 group, 2/2 measure, 4/4 page. Book 6 placed 4 pending 2 protected',
      );
    },
  );
}
