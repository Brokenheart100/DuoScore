import 'dart:convert';
import 'dart:isolate';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../domain/engines/collision/occupancy.dart';
import '../../domain/engines/layout/annotations.dart';
import '../../domain/engines/matching/reconcile.dart';
import '../../domain/models/music.dart';
import '../../domain/page_geometry.dart';
import '../../domain/recognition.dart';
import '../../domain/use_cases/edit_marks.dart';
import '../database/annotation_store.dart';
import '../database/music_store.dart';
import '../database/workspace_database.dart';
import 'edit_history.dart';

part 'merge_edits.dart';

class Editor {
  Editor(this.db, this.id)
    : history = EditHistory(db, id),
      store = AnnotationStore(db);
  final WorkspaceDatabase db;
  final String id;
  final EditHistory history;
  final AnnotationStore store;
  Future<List<Mark>> marks(PageKey k) async =>
      projectMarks(await store.load(k), await store.layers(k));
  Future<void> _put(int page, String key, Json value) async {
    if (value.isEmpty) {
      await (db.delete(db.editLayers)..where(
            (r) =>
                r.workspaceId.equals(id) &
                r.number.equals(page) &
                r.element.equals(key),
          ))
          .go();
    } else {
      await db
          .into(db.editLayers)
          .insertOnConflictUpdate(
            EditLayer(
              workspaceId: id,
              number: page,
              element: key,
              payload: jsonEncode(value),
            ),
          );
    }
  }

  Future<void> patch(
    PageKey k,
    String name,
    Map<String, Json> changes, {
    int? expected,
    void Function(int)? checkpoint,
  }) => history.run(k, name, () async {
    final layers = await store.layers(k);
    final rows = {
      for (final m in projectMarks(await store.load(k), layers)) m.id: m,
    };
    int count = 0;
    for (final entry in changes.entries) {
      final m = rows[entry.key];
      if (m == null) throw StateError('所选标注已更新');
      if (m.locked &&
          !(entry.value.length == 1 &&
              entry.value.containsKey('frozen') &&
              entry.value['frozen'] == null)) {
        continue;
      }
      final key = 'note/${entry.key}';
      final next = merged(layers[key] ?? {}, entry.value);
      await _put(k.page, key, next);
      checkpoint?.call(++count);
    }
  }, expected: expected);

  Future<void> style(
    PageKey k,
    StyleScope scope,
    List<Mark> selection,
    Json patch, {
    bool clear = false,
  }) {
    if (selection.isEmpty) throw StateError('请先选择标注');
    if (!patch.keys.every(styleFields.contains)) {
      throw const FormatException('样式字段无效');
    }
    if (scope == StyleScope.note) {
      return this.patch(k, '单项样式', {
        for (final m in selection)
          m.id: clear ? {for (final f in styleFields) f: null} : patch,
      });
    }
    return history.run(k, '${scope.label}样式', () async {
      final layers = await store.layers(k);
      for (final key in selection.map(scope.key).toSet()) {
        if (key.endsWith('/null')) throw StateError('归属未知');
        await _put(
          scope.shared ? 0 : k.page,
          key,
          clear ? {} : merged(layers[key] ?? {}, patch),
        );
      }
    });
  }

  Future<void> preset(PageKey k, String name, Json style) =>
      history.run(k, '保存预设', () async {
        if (name.trim().isEmpty ||
            style.isEmpty ||
            !style.keys.every(styleFields.contains)) {
          throw const FormatException('请设置样式和预设名');
        }
        await _put(0, 'preset/${name.trim()}', style);
      });

  Future<void> _refresh(PageKey k) async {
    final page = await MusicStore(db).open(k);
    await MusicStore(db).writeNotes(k, page.notes, page.revision + 1);
    await store.write(k, page.notes, page.revision + 1);
  }

  Future<String> add(PageKey k, Pt p, String pitch, {int? staff, int? bar}) =>
      history.run(k, '补漏', () async {
        final note = Pitch.parse(pitch);
        final uid = 'added-${DateTime.now().microsecondsSinceEpoch}';
        final page = await MusicStore(db).open(k);
        final near = page.notes.map((n) => n.head).toList();
        double dist(Head a) =>
            p.squaredDistanceTo(Pt(a.x, a.data['y'])).toDouble();
        near.sort((a, b) => dist(a).compareTo(dist(b)));
        final h = near.firstOrNull;
        final raw = <String, dynamic>{
          'uid': uid,
          'id': uid,
          'system': h?.system ?? 1,
          'staff': staff ?? h?.staff ?? 1,
          'measure': '${bar ?? h?.bar ?? 1}',
          'voice': h?.voice ?? 1,
          'x': p.x,
          'y': p.y,
          'box': [p.x - 3, p.y - 3, 6.0, 6.0],
          'step': letters[note.step],
          'alter': note.alter,
          'octave': note.octave,
          'manualPitch': pitch,
          'pitch': pitch,
          'clef': h?.data['clef'] ?? 'G',
        };
        await _put(k.page, 'add/$uid', raw);
        await _put(k.page, 'note/$uid', {'x': p.x, 'y': p.y + 10});
        final all = (await MusicStore(db).open(k)).notes;
        final g =
            await (db.select(db.pages)..where(
                  (r) => r.workspaceId.equals(id) & r.number.equals(k.page),
                ))
                .getSingle();
        final added = layoutNotes(
          all.where((n) => n.head.id == uid),
          g.width,
          g.height,
        );
        await store.persist(k, [
          ...await store.load(k),
          ...added,
        ], page.revision + 1);
        return uid;
      }, only: {...EditHistory.layers, ...EditHistory.music});

  Future<Set<String>> music(
    MusicPage page,
    MusicEdit change, {
    bool remove = false,
  }) => history.run(
    page.key,
    '校正 ${change.kind.name}',
    () => MusicStore(db).save(page, change, remove: remove),
    expected: page.revision,
    only: EditHistory.music,
  );

  Future<Set<String>> warnings(
    PageKey k,
    List<Mark> rows, {
    PageMask? source,
  }) async {
    final mask = source ?? await store.mask(k);
    final g =
        await (db.select(
              db.pages,
            )..where((r) => r.workspaceId.equals(id) & r.number.equals(k.page)))
            .getSingle();
    return checkPage(mask, g, rows);
  }

  static Future<Set<String>> checkPage(
    PageMask? mask,
    Page g,
    List<Mark> rows,
  ) {
    return Isolate.run(() {
      final ink = mask == null
          ? null
          : Occupancy(
              Uint8List.fromList(zlib.decode(mask.compressed)),
              mask.pixelsWide,
              mask.pixelsHigh,
              mask.sx,
              mask.sy,
            );
      final occupied = Obstacles();
      final issues = <String>{};
      for (final m in rows.where((m) => m.conflict == null)) {
        final b = m.bounds;
        if (b.left < 0 ||
            b.top < 0 ||
            b.right > g.width ||
            b.bottom > g.height ||
            ink?.touches(b, m.clearance) == true ||
            occupied.touches(b, m.clearance)) {
          issues.add(m.id);
        }
        occupied.add(b, m.clearance);
      }
      return issues;
    });
  }
}
