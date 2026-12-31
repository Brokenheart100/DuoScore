import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/layout_repository.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/use_cases/edit_marks.dart';
import 'package:duoscore/ui/features/editor/edit_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WorkspaceDatabase db;
  late Editor editor;
  late RecognitionStore store;
  late Score score;
  late PageKey k;
  late List<Json> raw;
  late List<Mark> initial;
  const report = String.fromEnvironment('P6_REPORT');
  void output(String name, Object data) {
    if (report.isNotEmpty) {
      Directory(report).createSync(recursive: true);
      File('$report/$name.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
    }
  }

  Future<List<Mark>> load() => editor.marks(k);
  Future<Mark> pick(int index) async =>
      (await load()).singleWhere((m) => m.id == initial[index].id);
  setUp(() async {
    final temp = await Directory.systemTemp.createTemp('p6');
    db = WorkspaceDatabase.file(File('${temp.path}/work.sqlite'));
    addTearDown(() async {
      await db.close();
      await temp.delete(recursive: true);
    });
    const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
    score = await LocalLibrary(
      db,
      temp,
      (_) async => [const PageGeometry(box, box, 0)],
    ).importPdf('test/fixtures/p0/A1-1.pdf');
    store = RecognitionStore(db);
    editor = Editor(db, score.id);
    k = (workspace: score.id, page: 1, job: 'seed');
    raw = [
      for (int i = 0; i < 24; i++)
        fixtureHead(
          i,
          Pt(32 + i * 20.0, 120),
          chord: i == 18 || i == 19 ? 9 : null,
        ),
    ];
    await seed(store, score, [raw]);
    initial = await load()
      ..sort((a, b) => a.anchor.x.compareTo(b.anchor.x));
  });
  test(
    'P6.1 selection, snapping, alignment, distribution, group and lock',
    () async {
      final model = EditModel()..editing = true;
      addTearDown(model.dispose);
      model.begin(const Pt(21, 115), initial);
      model.update(const Pt(80, 160), initial, 2);
      model.finish(initial, (_) => fail('unexpected move'));
      expect(model.selection, initial.take(3).map((m) => m.id).toSet());
      final a = initial.first;
      expect(snappedDelta(initial, [a], const Pt(19, 1), 2), const Pt(20, 0));
      final untouched = (await pick(5)).toJson();
      Future<void> act(ToolAction action) async {
        final rows = model.chosen(await load());
        await editor.patch(
          k,
          action.name,
          transformMarks(rows, action, Palette.staff),
        );
      }

      await editor.patch(k, '拖动', {
        a.id: {'x': 26.0, 'y': 110.0, 'hand': 'left'},
      });
      expect((await pick(0)).color(Palette.hand), 0xffad4616);
      await act(ToolAction.alignY);
      await act(ToolAction.spaceX);
      final x = model.chosen(await load()).map((m) => m.center.x).toList()
        ..sort();
      expect(x[1] - x[0], closeTo(x[2] - x[1], 1e-6));
      expect(
        model.chosen(await load()).map((m) => m.center.y).toSet(),
        hasLength(1),
      );
      await act(ToolAction.merge);
      expect(
        model.chosen(await load()).map((m) => m.group).toSet(),
        hasLength(1),
      );
      await act(ToolAction.split);
      expect(
        model.chosen(await load()).map((m) => m.group).toSet(),
        hasLength(3),
      );
      await act(ToolAction.lock);
      final locked = await pick(0);
      await editor.patch(k, '不能移动', {
        a.id: {'x': 80.0, 'y': 42.0},
      });
      expect((await pick(0)).toJson(), locked.toJson());
      await editor.music(
        await MusicStore(db).open(k),
        MusicEdit.pitch(a.id, 'G5'),
      );
      expect((await pick(0)).mismatch, isTrue);
      expect((await pick(0)).pitch, locked.pitch);
      await act(ToolAction.unlock);
      expect((await pick(0)).pitch, 'G5');
      expect((await pick(5)).toJson(), untouched);
    },
  );

  test(
    'P6.2 cascade, individual reset, preset, warning, protected reflow',
    () async {
      final m = initial.first;
      for (final scope in StyleScope.values) {
        await editor.style(k, scope, [m], {'color': 0xff000010 + scope.index});
        expect((await pick(0)).color(Palette.staff), 0xff000010 + scope.index);
      }
      await editor.style(
        k,
        StyleScope.project,
        [m],
        {'color': 0xff003333, 'opacity': .45},
      );
      await editor.style(
        k,
        StyleScope.note,
        [m],
        {'font': 'Georgia', 'bold': true, 'size': 9.0},
      );
      final styled = await pick(0);
      expect(styled.color(Palette.staff), 0xff000016);
      expect(styled.style['opacity'], .45);
      expect(styled.glyph.unit, 9);
      expect(styled.style['bold'], true);
      expect(styled.style['font'], 'Georgia');
      await editor.preset(k, 'warm', styled.style);
      final saved = (await editor.store.layers(k))['preset/warm']!;
      await editor.style(k, StyleScope.note, [initial[1]], saved);
      expect((await pick(1)).style, styled.style);
      await editor.style(k, StyleScope.note, [m], {'color': null});
      expect((await pick(0)).color(Palette.staff), 0xff000015);
      await editor.style(k, StyleScope.note, [m], {}, clear: true);
      expect((await pick(0)).glyph.unit, m.glyph.unit);
      await editor.style(k, StyleScope.group, [initial[18]], {'gap': 5.0});
      final chord = [await pick(18), await pick(19)]
        ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
      expect(
        chord.last.bounds.top - chord.first.bounds.bottom,
        closeTo(5, .00001),
      );
      final p = initial[1].center;
      await editor.patch(k, '冲突', {
        m.id: {'x': p.x, 'y': p.y},
      });
      expect(await editor.warnings(k, await load()), isNotEmpty);
      expect((await pick(0)).center, p);
      final result = await LayoutRepository(editor.store).reflow(
        score,
        k,
        LayoutScope.group,
        const LayoutOptions(),
        selected: await pick(0),
      );
      expect(result.protected, 1);
      expect((await pick(0)).center, p);
      await editor.patch(k, '恢复', {
        m.id: {'x': null, 'y': null},
      });
      expect((await pick(0)).center, m.center);
    },
  );

  test('P6.3 24 mixed commands, semantic corrections, complete undo and redo', () async {
    final h = editor.history;
    final old = await h.snapshot();
    final id = initial.first.id;
    await editor.patch(k, '仅改数字', {
      id: {'number': 4, 'dots': 2},
    });
    expect((await pick(0)).pitch, initial.first.pitch);
    expect((await pick(0)).glyph.digit.dots, 2);
    for (final edit in [
      MusicEdit.clef(id, 'F'),
      MusicEdit.key(id, 2),
      MusicEdit.pitch(id, 'F#4'),
      MusicEdit.pitch(id, 'F#5'),
    ]) {
      await editor.music(await MusicStore(db).open(k), edit);
    }
    final music = (await MusicStore(db).open(k)).notes.first;
    expect(music.clef, 'F');
    expect(music.fifths, 2);
    expect(music.pitch.toString(), 'F#5');
    expect((await pick(0)).glyph.digit.number, 4);
    final extra = await editor.add(k, const Pt(210, 205), 'Bb3');
    expect((await load()).singleWhere((m) => m.id == extra).pitch, 'Bb3');
    for (int i = 0; i < 18; i++) {
      await editor.patch(k, '混合编辑 $i', {
        initial[i].id: switch (i % 4) {
          0 => {'x': 40.0 + 20 * i, 'y': 180.0},
          1 => {'hand': 'right'},
          2 => {'number': 3},
          _ => {'deleted': true},
        },
      });
    }
    final end = await h.snapshot();
    expect(h.commands.length, 24);
    output('commands', [
      for (final c in h.commands)
        {
          'name': c.name,
          'revision': c.revision,
          'delta': [
            for (final d in c.changes)
              {'table': d.table, 'before': d.before, 'after': d.after},
          ],
        },
    ]);
    for (int i = 0; i < 24; i++) {
      await h.undo();
    }
    expect(await h.snapshot(), old);
    for (int i = 0; i < 24; i++) {
      await h.redo();
    }
    expect(await h.snapshot(), end);
    expect(await h.revision(), 73);
    debugPrint(
      'M4 24 commands + 24 undo + 24 redo. Revision 1 -> 73. Exact snapshots.',
    );
  });

  test('P6.4 changed IDs, ambiguity, missing head, chord split, cancel, stale preview, rebind and undo', () async {
    final h = editor.history;
    await editor.patch(k, '20 个对象', {
      for (int i = 0; i < 20; i++)
        initial[i].id: {
          'color': 0xff123400 + i,
          'x': initial[i].center.x + 1,
          'y': 163.0,
          if (i == 0) 'deleted': true,
          if (i == 1) 'number': 7,
          if (i == 2) 'hand': 'right',
        },
    });
    await editor.music(
      await MusicStore(db).open(k),
      MusicEdit.pitch(initial[3].id, 'G5'),
    );
    final add = await editor.add(k, const Pt(211, 190), 'D4');
    final after = [
      for (int i = 0; i < raw.length; i++)
        if (i != 17)
          {
            ...raw[i],
            'id': 'new-$i',
            'x': raw[i]['x'] + .25,
            'box': [raw[i]['box'][0] + .25, ...(raw[i]['box'] as List).skip(1)],
            'chord': null,
          },
      fixtureHead(55, const Pt(352.5, 120)),
    ];
    await seed(store, score, [after], job: 'fresh');
    final before = await h.snapshot();
    final plan = await editor.preview(1, 'fresh');
    expect(await h.snapshot(), before);
    expect(plan.bound, 16);
    expect(plan.pending, 4);
    await editor.patch(k, '预览后编辑', {
      initial[1].id: {'bold': true},
    });
    await expectLater(editor.confirm(plan), throwsStateError);
    expect((await pick(1)).style['bold'], true);
    final v = await editor.preview(1, 'fresh');
    final old = await h.snapshot();
    await editor.confirm(v);
    final newState = await h.snapshot();
    final fresh = await editor.marks(v.next);
    expect(fresh.any((m) => m.id == add), true);
    expect(fresh.any((m) => m.id == v.plan.matched[initial[0].id]), false);
    final stored = await editor.store.layers(v.next);
    for (int i = 0; i < 16; i++) {
      final uid = v.plan.matched[initial[i].id]!;
      expect(uid, isNot(initial[i].id));
      final changed = stored['note/$uid']!;
      expect(changed['color'], 0xff123400 + i);
      expect(changed['stable'], initial[i].id);
      if (i > 0) {
        final mark = fresh.singleWhere((m) => m.id == uid);
        expect(mark.anchor.x, closeTo(initial[i].anchor.x + .25, 1e-6));
        expect(mark.center.y, 163);
      }
    }
    expect(fresh.singleWhere((m) => m.stableId == initial[3].id).pitch, 'G5');
    final pending = await editor.pending().first;
    expect(pending, hasLength(4));
    for (final r in pending) {
      final data = jsonDecode(r.payload);
      expect(data, v.edits[data['old']['uid']]);
      expect(data['reason'], isNotNull);
    }
    output('matching', {
      'old': raw,
      'new': after,
      'decisions': v.plan.matched,
      'pending': [for (final r in pending) jsonDecode(r.payload)],
      'added': add,
      'migrated': stored,
    });
    await h.undo();
    expect(await h.snapshot(), old);
    await h.redo();
    expect(await h.snapshot(), newState);
    final target = fresh.firstWhere((m) => m.anchor.x > 430);
    await editor.resolve(v.next, pending.first, target: target, discard: false);
    expect(
      (await editor.marks(v.next))
          .singleWhere((m) => m.id == target.id)
          .style['color'],
      jsonDecode(pending.first.payload)['patch']['color'],
    );
    await editor.resolve(v.next, pending[1], discard: false);
    expect((await editor.marks(v.next)).length, fresh.length + 1);
    await editor.resolve(v.next, pending[2], discard: true);
    expect(await editor.pending().first, hasLength(1));
    for (int i = 0; i < 3; i++) {
      await h.undo();
    }
    expect(await h.snapshot(), newState);
    debugPrint(
      'M4 16/16 unique migrated, 4/4 ambiguous or missing retained, 1/1 manual retained. Wrong bindings 0.',
    );
  });
  test(
    'v5 to v7 migration preserves mask and markup and makes backup',
    () async {
      await db.close();
      final dir = await Directory.systemTemp.createTemp();
      final file = await File('test/fixtures/p5/workspace_v5.sqlite')
          .copy('${dir.path}/work.sqlite');
      final old = WorkspaceDatabase.file(file);
      addTearDown(() async {
        await old.close();
        await dir.delete(recursive: true);
      });
      expect(await old.select(old.pageMasks).get(), hasLength(1));
      expect(await old.select(old.annotations).get(), hasLength(216));
      expect(await old.select(old.editLayers).get(), isEmpty);
      expect(await old.select(old.pendingEdits).get(), isEmpty);
      expect(await old.customSelect('pragma foreign_key_check').get(), isEmpty);
      expect(await dir.list().where((f) => f.path.endsWith('.bak')).length, 1);
    },
  );
}
