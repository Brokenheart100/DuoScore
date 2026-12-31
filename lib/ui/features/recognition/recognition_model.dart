import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/recognition_queue.dart';
import '../../../data/services/audiveris.dart';
import '../../../domain/library_repository.dart';
import '../../../domain/recognition.dart';
import '../../../domain/recognition_status.dart';

final queueProvider = Provider<RecognitionQueue?>((_) => null);
final progressProvider = StreamProvider.autoDispose<JobProgress?>(
  (ref) => ref.watch(queueProvider)?.progress() ?? Stream.value(null),
);
final statusesProvider = StreamProvider.autoDispose
    .family<List<RecognitionStatus>, String>(
      (ref, id) => ref.watch(queueProvider)!.store.statuses(id),
    );
final headsProvider = FutureProvider.autoDispose
    .family<List<Json>, (String, int, String)>(
      (ref, key) =>
          ref.watch(queueProvider)!.store.heads(key.$1, key.$2, key.$3),
    );
final settingsProvider = FutureProvider.autoDispose
    .family<RecognitionOptions, String>(
      (ref, id) => ref.watch(queueProvider)!.store.options(id),
    );

final enginePathsProvider = AsyncNotifierProvider<EngineSettings, EnginePaths>(
  EngineSettings.new,
);

class EngineSettings extends AsyncNotifier<EnginePaths> {
  @override
  Future<EnginePaths> build() async {
    final defaults = EnginePaths.defaults();
    if (defaults.bundled) return defaults;
    final saved = await SharedPreferencesAsync().getString('omrPaths');
    return saved == null ? defaults : EnginePaths.fromJson(jsonDecode(saved));
  }

  Future<void> save(EnginePaths paths) async {
    await SharedPreferencesAsync().setString(
      'omrPaths',
      jsonEncode(paths.toJson()),
    );
    state = AsyncData(paths);
  }
}

final recognitionProvider = NotifierProvider<RecognitionModel, String?>(
  RecognitionModel.new,
);

class RecognitionModel extends Notifier<String?> {
  @override
  String? build() => null;
  RecognitionQueue get queue => ref.read(queueProvider)!;
  void dismiss() => state = null;
  Future<void> _guard(Future<void> Function() action) async {
    state = null;
    try {
      await action();
    } catch (e) {
      if (ref.mounted) state = RecognitionQueue.describe(e);
    }
  }

  Future<void> configure(
    String id,
    RecognitionOptions current, {
    String? mode,
    int? page,
    String? override,
    int? dpi,
    double? early,
    int? timeout,
  }) => _guard(() async {
    final changed = Map.of(current.overrides);
    if (page != null) {
      if (override == 'inherit') {
        changed.remove(page);
      } else {
        changed[page] = override!;
      }
    }
    final next = RecognitionOptions(
      mode: mode ?? current.mode,
      overrides: Map.unmodifiable(changed),
      dpi: dpi ?? current.dpi,
      early: early ?? current.early,
      timeout: timeout ?? current.timeout,
    );
    await queue.store.configure(id, next);
    ref.invalidate(settingsProvider(id));
  });
  Future<void> start(Score score, List<int> pages, {bool resume = false}) =>
      _guard(() async {
        final paths = await ref.read(enginePathsProvider.future);
        final options = await queue.store.options(score.id);
        await queue.run(score, pages, options, paths, resume: resume);
      });
  Future<void> accept(String id, int page, String batch) =>
      _guard(() => queue.store.accept(id, page, batch));
  Future<void> cancel() => _guard(queue.cancel);
}

List<int> parsePageRange(String text, int count) {
  final pages = <int>{};
  for (final chunk in text.replaceAll('，', ',').split(',')) {
    final pair = chunk.trim().split('-');
    final first = int.tryParse(pair.first.trim()),
        last = int.tryParse(pair.last.trim());
    if (pair.length > 2 ||
        first == null ||
        last == null ||
        first < 1 ||
        last > count ||
        first > last) {
      throw const FormatException('请输入有效页码，例如 1,3-5');
    }
    for (int i = first; i <= last; i++) {
      pages.add(i);
    }
  }
  return pages.toList()..sort();
}
