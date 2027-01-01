import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/music_store.dart';
import '../../../domain/models/music.dart';
import '../../../domain/recognition.dart';
import '../recognition/recognition_model.dart';
import '../editor/edit_model.dart';

final musicStoreProvider = Provider(
  (ref) => MusicStore(ref.watch(queueProvider)!.store.db),
);
final musicProvider = FutureProvider.autoDispose.family<MusicPage, PageKey>(
  (ref, k) => ref.watch(musicStoreProvider).open(k),
);

/// Raw recognition heads of the page's active batch. The derived music notes
/// drop engine metadata (template, grade, box, batch); the right bar's review
/// tab reads it from here to show notehead details inline.
final musicHeadsProvider = FutureProvider.autoDispose
    .family<List<Json>, PageKey>((ref, k) {
      final queue = ref.watch(queueProvider);
      if (queue == null || k.job.isEmpty) return const <Json>[];
      return queue.store.heads(k.workspace, k.page, k.job);
    });

class MusicModel extends Notifier<bool> {
  @override
  bool build() => false;
  Future<int> apply(
    MusicPage page,
    MusicEdit change, {
    bool remove = false,
  }) async {
    if (state) throw StateError('正在保存修改');
    state = true;
    try {
      final changed = await ref
          .read(editorProvider(page.key.workspace))
          .music(page, change, remove: remove);
      return changed.length;
    } finally {
      if (ref.mounted) {
        ref.invalidate(musicProvider(page.key));
        state = false;
      }
    }
  }
}

final musicModelProvider = NotifierProvider<MusicModel, bool>(MusicModel.new);
