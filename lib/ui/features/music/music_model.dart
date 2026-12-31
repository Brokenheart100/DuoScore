import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/music_store.dart';
import '../../../domain/models/music.dart';
import '../recognition/recognition_model.dart';
import '../editor/edit_model.dart';

final musicStoreProvider = Provider(
  (ref) => MusicStore(ref.watch(queueProvider)!.store.db),
);
final musicProvider = FutureProvider.autoDispose.family<MusicPage, PageKey>(
  (ref, k) => ref.watch(musicStoreProvider).open(k),
);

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
