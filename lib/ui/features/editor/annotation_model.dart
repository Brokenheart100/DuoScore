import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/annotation_store.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../recognition/recognition_model.dart';

final annotationStoreProvider = Provider(
  (ref) => AnnotationStore(ref.watch(queueProvider)!.store.db),
);
final prepareMarksProvider = StreamProvider.autoDispose.family<void, String>(
  (ref, id) => ref.watch(annotationStoreProvider).prepare(id),
);
final sheetProvider = StreamProvider.autoDispose
    .family<SheetMarks, (String, int)>(
      (ref, key) => ref.watch(annotationStoreProvider).watch(key.$1, key.$2),
    );
final concernsProvider = StreamProvider.autoDispose
    .family<List<Concern>, String>(
      (ref, id) => ref.watch(annotationStoreProvider).issues(id),
    );

class AnnotationModel extends ChangeNotifier {
  int? staff, voice;
  bool hidden = false;
  String? selected;
  Concern? issue;

  List<Mark> visible(List<Mark> marks) => hidden
      ? const []
      : marks
            .where(
              (m) =>
                  m.conflict == null &&
                  (staff == null || m.staff == staff) &&
                  (voice == null || m.voices.contains(voice)),
            )
            .toList();

  void filter({int? staff, int? voice}) {
    this.staff = staff;
    this.voice = voice;
    issue = null;
    notifyListeners();
  }

  void compare(bool hold) {
    if (hidden == hold) return;
    hidden = hold;
    notifyListeners();
  }

  void resetPage() {
    selected = null;
    issue = null;
    staff = null;
    voice = null;
    notifyListeners();
  }

  void select(String? id) {
    selected = id;
    issue = null;
    notifyListeners();
  }

  void focus(Concern target) {
    staff = null;
    voice = null;
    selected = target.uid;
    issue = target;
    notifyListeners();
  }

  Concern? next(List<Concern> rows, int page, int delta) {
    if (rows.isEmpty) return null;
    final i = rows.indexWhere((e) => e == issue);
    if (i >= 0) return rows[(i + delta) % rows.length];
    return delta > 0
        ? rows.where((e) => e.key.page >= page).firstOrNull ?? rows.first
        : rows.reversed.where((e) => e.key.page <= page).firstOrNull ??
              rows.last;
  }
}
