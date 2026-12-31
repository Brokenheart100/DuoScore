import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/data/database/annotation_store.dart';
import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:duoscore/ui/features/editor/annotation_model.dart';
import 'package:duoscore/ui/features/editor/painters/mark_painter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

void main() {
  test('P4.1 A-C numbered reference and P5 baseline, every member independently hit', () {
    const output = String.fromEnvironment('P4_REPORT');
    for (final sample in [
      'A1-1',
      'A1-2',
      'A2-1',
      'A2-2',
      'B-1',
      'B-2',
      'B-3',
      'C-1',
      'C-2',
    ]) {
      final raw = reference('.', sample);
      final notes = scoreMusic(raw.map(Head.new), []);
      final marks = layoutNotes(notes, 600, 800);
      expect(marks.map((m) => m.id), unorderedEquals(raw.map((n) => n['uid'])));
      final groups = <String, List<Mark>>{};
      for (final m in marks) {
        final n = raw.singleWhere((n) => n['uid'] == m.id);
        expect(m.anchor, Pt(n['x'], n['y']));
        expect(m.pitch, n['pitch']);
        expect(m.staff, n['staff']);
        expect(
          hitTestMarks(marks, m.center)?.id,
          m.id,
          reason: '$sample ${m.toJson()}',
        );
        expect(hitTestMarks(marks, m.anchor)?.id, m.id);
        expect(m.bounds.bottom, lessThanOrEqualTo(800));
        (groups[m.group] ??= []).add(m);
      }
      expect(
        groups.values
            .where((g) => g.length > 1)
            .expand((g) => g)
            .map((m) => m.id),
        unorderedEquals(
          raw.where((n) => n['tag'] == 'chord').map((n) => n['uid']),
        ),
      );
      for (final group in groups.values) {
        for (int i = 1; i < group.length; i++) {
          expect(group[i - 1].bounds.bottom, lessThan(group[i].bounds.top));
          expect(
            Pitch.parse(group[i - 1].pitch).chromatic,
            greaterThan(Pitch.parse(group[i].pitch).chromatic),
          );
        }
      }
      expect(
        jsonEncode(layoutNotes(notes.reversed, 600, 800)),
        jsonEncode(marks),
      );
      if (output.isNotEmpty) {
        final directory = Directory('$output/baseline')
          ..createSync(recursive: true);
        File('${directory.path}/$sample.json').writeAsStringSync(
          jsonEncode({
            'sample': sample,
            'version': 1,
            'groups': groups.map(
              (k, v) => MapEntry(k, v.map((m) => m.id).toList()),
            ),
            'marks': marks,
          }),
        );
      }
      debugPrint(
        '$sample ${marks.length} pairs, ${groups.values.where((g) => g.length > 1).length} chords',
      );
    }
  });

  test('P4.1/3 shared head, cross staff chord, unknown voice, explicit hand and filters', () {
    final a = fixtureHead(1, const Pt(90, 110), chord: 5);
    final notes = scoreMusic([
      Head(a),
      Head({...a, 'uid': 'n2', 'id': '2', 'voice': 2}),
      Head({
        ...fixtureHead(
          3,
          const Pt(90, 148),
          staff: 2,
          voice: 2,
          pitch: 'G3',
          chord: 5,
        ),
        'hand': 'left',
      }),
      Head(fixtureHead(4, const Pt(190, 110), voice: null)),
    ], []);
    final all = layoutNotes(notes, 600, 800);
    expect(all.map((e) => e.id), ['n1', 'n3', 'n4']);
    expect(all[0].group, all[1].group);
    expect(all[0].aliases, ['n1', 'n2']);
    expect(all[0].hand, isNull);
    expect(all.first.color(Palette.hand), all.first.color(Palette.staff));
    expect(all[1].color(Palette.hand), isNot(all[1].color(Palette.staff)));
    final model = AnnotationModel()
      ..select('n1')
      ..filter(voice: 2);
    expect(model.visible(all).map((e) => e.id), ['n1', 'n3']);
    model.filter(voice: 2, staff: 1);
    model.compare(true);
    expect(model.visible(all), isEmpty);
    model.compare(false);
    expect(model.visible(all).single.id, model.selected);
    model.dispose();
  });

  test(
    'P4.1 vector ink within measured box for all digits and multiple dots',
    () async {
      const u = 100.0;
      for (final a in [-2, -1, 0, 1, 2]) {
        for (final d in [-3, 0, 3]) {
          final r = ui.PictureRecorder();
          final canvas = ui.Canvas(r);
          for (var i = 1; i <= 7; i++) {
            canvas.save();
            canvas.translate((i - 1) * 240 + 20, 20);
            paintGlyph(
              canvas,
              Glyph(Digit(i, a, d), u),
              const ui.Color(0xff000000),
            );
            canvas.restore();
          }
          final picture = r.endRecording();
          final image = await picture.toImage(7 * 240, 250);
          final bytes = (await image.toByteData())!.buffer.asUint8List();
          final g = Glyph(Digit(1, a, d), u);
          final counts = List.filled(7, 0);
          for (var i = 3; i < bytes.length; i += 4) {
            if (bytes[i] < 5) continue;
            final x = (i ~/ 4) % image.width, y = (i ~/ 4) ~/ image.width;
            if (x % 240 < 20 ||
                x % 240 >= 20 + g.width.ceil() ||
                y < 20 ||
                y >= 20 + g.height.ceil()) {
              fail('outside at $x $y alter=$a dots=$d');
            }
            counts[x ~/ 240]++;
          }
          expect(counts, everyElement(greaterThan(500)));
          image.dispose();
          picture.dispose();
        }
      }
    },
  );

  test(
    'P4 M6 v3 migration, atomic issue/group/style rollback and reopen',
    () async {
      final dir = await Directory.systemTemp.createTemp('p4');
      final file = await File('test/fixtures/p3/workspace_v3.sqlite')
          .copy('${dir.path}/db.sqlite');
      var db = WorkspaceDatabase.file(file);
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      final store = AnnotationStore(db);
      final id = (await db.select(db.projects).getSingle()).workspaceId;
      await store.prepare(id).first;
      expect(await dir.list().where((e) => e.path.endsWith('.bak')).length, 1);
      expect(await db.select(db.annotations).get(), hasLength(306));
      expect(await db.select(db.styles).get(), hasLength(3));
      final first = await store.watch(id, 1).first;
      final key = (workspace: id, page: 1, job: first.job!);
      final music = MusicStore(db);
      final before = await music.open(key);
      Future<String> dump() async => jsonEncode({
        for (final table in [
          'annotations',
          'annotation_groups',
          'styles',
          'project_settings',
          'review_issues',
          'context_events',
          'corrections',
          'projects',
        ])
          table: [
            for (final r
                in await db
                    .customSelect('SELECT * FROM $table ORDER BY rowid')
                    .get())
              r.data,
          ],
      });
      final original = await dump();
      const edit = MusicEdit.naming(1, Naming.movable(), end: 2);
      await expectLater(
        MusicStore(
          db,
          beforeCommit: () => throw StateError('stop'),
        ).save(before, edit),
        throwsStateError,
      );
      expect(await dump(), original);
      final changed = await music.save(before, edit);
      final after = await store.watch(id, 1).first;
      expect(
        after.marks.map((m) => m.id).toSet(),
        first.marks.map((m) => m.id).toSet().difference(changed),
      );
      expect(changed, isNotEmpty);
      await store.setPalette(id, Palette.mono);
      final persisted = await dump();
      await db.close();
      db = WorkspaceDatabase.file(file);
      final restored = AnnotationStore(db);
      await restored.prepare(id).first;
      expect(await dump(), persisted);
      expect((await restored.watch(id, 1).first).palette, Palette.mono);
      expect(await db.customSelect('pragma foreign_key_check').get(), isEmpty);
    },
  );
}
