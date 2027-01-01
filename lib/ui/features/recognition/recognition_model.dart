import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/recognition_queue.dart';
import '../../../data/services/audiveris.dart';
import '../../../domain/library_repository.dart';
import '../../../domain/recognition.dart';
import '../../../domain/recognition_status.dart';
import '../../../i18n/translations.g.dart';

final queueProvider = Provider<RecognitionQueue?>((_) => null);
final progressProvider = StreamProvider.autoDispose<JobProgress?>(
  (ref) => ref.watch(queueProvider)?.progress() ?? Stream.value(null),
);
final statusesProvider = StreamProvider.autoDispose
    .family<List<RecognitionStatus>, String>(
      (ref, id) => ref.watch(queueProvider)!.store.statuses(id),
    );
final recognitionOverlayProvider = FutureProvider.autoDispose
    .family<({List<Json> heads, Json details}), (String, int, String)>((
      ref,
      key,
    ) async {
      final store = ref.watch(queueProvider)!.store;
      return (
        heads: await store.heads(key.$1, key.$2, key.$3),
        details: await store.overlayDetails(key.$1, key.$2, key.$3),
      );
    });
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
  Future<void> _guard(String action, Future<void> Function() run) async {
    final log = ref.read(logProvider);
    state = null;
    try {
      await run();
    } catch (e, st) {
      final message = RecognitionQueue.describe(e);
      // Queue rejections and task failures are already logged with their job
      // or workspace context; only log errors that happen before the queue.
      if (!(action == 'start' && e is RecognitionFailure)) {
        log.warning(
          'recognition.action_failed',
          '识别操作失败',
          data: {
            'action': action,
            'reason': message,
            if (e is RecognitionFailure) 'error_code': e.code,
          },
          error: e,
          stackTrace: st,
        );
      }
      if (ref.mounted) state = message;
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
  }) => _guard('configure', () async {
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
      _guard('start', () async {
        final paths = await ref.read(enginePathsProvider.future);
        final options = await queue.store.options(score.id);
        await queue.run(score, pages, options, paths, resume: resume);
      });
  Future<void> accept(String id, int page, String batch) =>
      _guard('accept', () => queue.store.accept(id, page, batch));
  Future<void> cancel() => _guard('cancel', queue.cancel);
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
      throw FormatException(t.recognition.invalidPageRange);
    }
    for (int i = first; i <= last; i++) {
      pages.add(i);
    }
  }
  return pages.toList()..sort();
}
