import 'package:drift/drift.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/music_store.dart';
import '../../../data/repositories/editor.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/page_geometry.dart';
import '../../../domain/recognition.dart';
import '../../../domain/use_cases/edit_marks.dart';
import 'annotation_model.dart';
import '../../../app/providers.dart';
import 'reader_model.dart';
import 'page_mask.dart';
import '../../../data/database/annotation_store.dart' show Concern;

final editorProvider = Provider.family<Editor, String>(
  (ref, id) => Editor(ref.watch(annotationStoreProvider).db, id),
);
final unboundProvider = StreamProvider.autoDispose.family(
  (Ref ref, String id) => ref.watch(editorProvider(id)).pending(),
);
final editLayersProvider = StreamProvider.autoDispose.family((
  Ref ref,
  PageKey k,
) {
  final db = ref.watch(editorProvider(k.workspace)).db;
  return (db.select(db.editLayers)..where(
        (r) => r.workspaceId.equals(k.workspace) & r.number.isIn([0, k.page]),
      ))
      .watch();
});
final editMaskProvider = FutureProvider.autoDispose.family((
  Ref ref,
  PageKey k,
) async {
  final score = ref.watch(readerProvider).score!;
  final raster = ref.watch(rasterProvider(score.source));
  final store = ref.watch(annotationStoreProvider);
  return await store.mask(k) ?? await renderMask(k, score, raster);
});

final warningsProvider = FutureProvider.autoDispose.family((
  Ref ref,
  PageKey k,
) async {
  final page = ref.watch(sheetProvider((k.workspace, k.page))).value;
  if (page == null || page.job != k.job) return <String>{};
  final editor = ref.watch(editorProvider(k.workspace));
  final mask = await ref.watch(editMaskProvider(k).future);
  return editor.warnings(k, page.marks, source: mask);
});

typedef Submit = Future<void> Function(Future<void> Function() action);

class EditModel extends AnnotationModel {
  /// Full editing mode (drag, box-select, keyboard). Marks can also be
  /// dragged freely while simply reading; see [begin].
  bool editing = false, adding = false;

  /// Magnetic snapping to nearby noteheads/marks. Off by default so a
  /// dragged digit follows the pointer freely; it can still be enabled
  /// from the edit panel when precise alignment is wanted.
  bool snap = false;
  Set<String> multi = {};
  Pt? start, delta;
  Bounds? box;
  bool boxing = false;
  bool get additive =>
      HardwareKeyboard.instance.isControlPressed ||
      HardwareKeyboard.instance.isShiftPressed;
  bool get panning =>
      HardwareKeyboard.instance.isLogicalKeyPressed(LogicalKeyboardKey.space);
  Set<String> get selection => {...multi, ?selected};
  List<Mark> chosen(List<Mark> marks) => [
    for (final m in marks)
      if (m.aliases.any(selection.contains)) m,
  ];
  void clearGesture() {
    start = null;
    delta = null;
    box = null;
    boxing = false;
  }

  @override
  void resetPage() {
    multi = {};
    clearGesture();
    adding = false;
    super.resetPage();
  }

  @override
  void select(String? id) {
    multi = {};
    super.select(id);
  }

  @override
  void filter({int? staff, int? voice}) {
    multi = {};
    selected = null;
    super.filter(staff: staff, voice: voice);
  }

  @override
  void focus(Concern target) {
    multi = {};
    super.focus(target);
  }

  void selectSet(Set<String> ids) {
    final last = ids.lastOrNull;
    multi = {...ids}..remove(last);
    super.select(last);
  }

  void click(String? id) {
    if (!editing || !additive || id == null) {
      select(id);
      return;
    }
    final set = selection;
    if (!set.remove(id)) set.add(id);
    selectSet(set);
  }

  /// Starts a pointer drag on the canvas.
  ///
  /// In full [editing] mode a drag that misses every mark starts a box
  /// selection ([box] is true). Outside editing mode only a mark itself
  /// starts a drag ([box] is passed as false by the reader); dragging empty
  /// canvas leaves [start] null so the page pans as usual. Any visible mark
  /// can be moved this way without entering full editing mode.
  void begin(Pt p, List<Mark> visible, {bool box = true}) {
    if (panning || hidden) return;
    final hit = hitTestMarks(visible, p);
    if (!editing && hit == null) return;
    boxing = box && hit == null;
    start = p;
    if (hit != null && !selection.contains(hit.id)) click(hit.id);
  }

  void update(Pt p, List<Mark> visible, double zoom) {
    if (start == null) return;
    if (boxing) {
      box = Bounds.fromPoints(start!, p);
    } else {
      final rows = chosen(visible).where((m) => !m.locked).toList();
      // Locked marks stay fixed: consume the drag without moving anything.
      delta = rows.isEmpty
          ? null
          : snap
          ? snappedDelta(visible, rows, p - start!, 4 / zoom)
          : p - start!;
    }
    notifyListeners();
  }

  List<Mark> preview(List<Mark> visible) {
    if (delta == null) return visible;
    return [
      for (final m in visible)
        if (!m.locked && selection.contains(m.id))
          moveTo(m, m.center + delta!)
        else
          m,
    ];
  }

  void finish(List<Mark> visible, void Function(Pt) move) {
    if (box != null) {
      selectSet({
        if (additive) ...selection,
        for (final m in visible)
          if (box!.intersects(m.bounds)) m.id,
      });
    } else if (delta != null) {
      move(delta!);
    }
    clearGesture();
    notifyListeners();
  }

  Map<String, Json> moveChanges(List<Mark> rows, Pt offset) => {
    for (final m in rows)
      if (!m.locked)
        m.id: {'x': m.center.x + offset.x, 'y': m.center.y + offset.y},
  };
}
