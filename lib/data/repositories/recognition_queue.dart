import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../domain/library_repository.dart';
import '../../domain/recognition.dart';
import '../../domain/recognition_status.dart';
import '../database/recognition_store.dart';
import '../services/audiveris.dart';

/// Owned by the app. Widgets can subscribe and leave without owning the job.
class RecognitionQueue {
  RecognitionQueue(this.store, this.root, this.createEngine);
  final RecognitionStore store;
  final Directory root;
  final PageEngine Function(EnginePaths, Directory) createEngine;
  final _changes = StreamController<JobProgress?>.broadcast();
  JobProgress? current;
  StopToken? _token;
  Future<void>? _task;
  bool _closing = false;
  Stream<JobProgress?> progress() async* {
    yield current;
    yield* _changes.stream;
  }

  void _publish(JobProgress? value) {
    current = value;
    _changes.add(value);
  }

  Future<void> run(
    Score score,
    List<int> numbers,
    RecognitionOptions options,
    EnginePaths paths, {
    bool resume = false,
  }) {
    if (_closing || _token != null) {
      throw const RecognitionFailure('busy', '另一个任务正在运行');
    }
    if (numbers.isEmpty ||
        numbers.any((n) => n < 1 || n > score.pages.length)) {
      throw ArgumentError('页码超出范围');
    }
    final stop = StopToken();
    _token = stop;
    return _task =
        _execute(
          score,
          numbers.toSet().toList()..sort(),
          options,
          paths,
          stop,
          resume,
        ).whenComplete(() {
          _token = null;
          _publish(null);
        });
  }

  Future<bool> _valid(
    RecognitionStatus? previous,
    Score score,
    int n,
    String identity,
    RecognitionOptions config,
  ) async {
    if (previous == null || previous.retryable || previous.active == null) {
      return false;
    }
    final d = previous.details;
    if (d['identity'] != identity ||
        d['meta']?['sha256'] != score.digest ||
        d['meta']?['scale'] != config.dpi / 72 ||
        d['early'] != config.early ||
        previous.mode != config.effective(n)) {
      return false;
    }
    for (final key in d['candidateKeys'] as List) {
      if (await store.cached(score.id, key) == null) return false;
    }
    return (await store.heads(score.id, n, previous.job)).length == d['count'];
  }

  Future<void> _execute(
    Score score,
    List<int> pages,
    RecognitionOptions options,
    EnginePaths paths,
    StopToken token,
    bool resume,
  ) async {
    final id = score.id;
    final job =
        '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 31)}';
    final work = Directory(p.join(root.path, 'recognition', id));
    final engine = createEngine(paths, Directory(p.join(work.path, 'runtime')));
    int completed = 0;
    void report(int number, String step) =>
        _publish(JobProgress(id, number, completed, pages.length, step));
    report(0, '检查引擎');
    String identity = 'unavailable';
    String? startupError;
    try {
      if (await digest(File(score.source)) != score.digest) {
        throw const RecognitionFailure('source', '受管原稿校验失败');
      }
      identity = await engine.initialize(token);
      if (resume) {
        final latest = {
          for (final item in await store.statuses(id).first) item.number: item,
        };
        final missing = <int>[];
        for (final n in pages) {
          if (!await _valid(latest[n], score, n, identity, options)) {
            missing.add(n);
          }
        }
        pages = missing;
        if (pages.isEmpty) return;
      }
    } catch (e) {
      if (token.cancelled) return;
      startupError = describe(e);
      if (resume) {
        final retryable = (await store.statuses(id).first)
            .where((r) => r.retryable)
            .map((r) => r.number)
            .toSet();
        pages = pages.where(retryable.contains).toList();
        if (pages.isEmpty) rethrow;
      }
    }
    if (token.cancelled) return;
    await store.begin(score, job, pages, options, identity);
    var state = 'interrupted';
    int failed = 0;
    try {
      for (final n in pages) {
        token.check();
        if (!await store.claim(id, job, n)) continue;
        report(n, '准备页面');
        try {
          if (startupError != null) {
            throw RecognitionFailure('setup', startupError);
          }
          final result = await engine.recognize(
            source: score.source,
            sha: score.digest,
            page: n,
            folder: Directory(p.join(work.path, job, 'page-$n')),
            options: options,
            token: token,
            progress: (step) => report(n, step),
            cached: (key) => store.cached(id, key),
          );
          token.check();
          final g = score.pages[n - 1], meta = result['meta'];
          if ((meta['size'][0] - g.width).abs() > .1 ||
              (meta['size'][1] - g.height).abs() > .1 ||
              meta['rotation'] != g.rotation ||
              meta['scale'] != options.dpi / 72) {
            throw const RecognitionFailure('geometry', '识别页与原稿的尺寸或方向不一致');
          }
          report(n, '提交识别结果');
          if (!await store.commit(score, job, n, result, token)) {
            throw const RecognitionFailure('stale', '任务已失效');
          }
          if (result['status'] == 'failed') failed++;
        } catch (e) {
          token.check();
          failed++;
          await store.fail(id, job, n, describe(e));
        }
        completed++;
      }
      state = failed > 0 ? 'partial' : 'done';
    } on RecognitionFailure {
      if (!token.cancelled) rethrow;
      state = _closing ? 'interrupted' : 'cancelled';
    } finally {
      await store.finish(id, job, state);
    }
  }

  static String describe(Object e) => switch (e) {
    RecognitionFailure() => e.toString(),
    FileSystemException() => '[io] 文件读写失败，请检查文件权限和磁盘空间',
    _ => '[internal] 识别失败 · $e',
  };
  Future<void> cancel() async {
    _token?.cancel();
    await _task;
  }

  Future<void> close() async {
    _closing = true;
    try {
      await cancel();
    } finally {
      // A paused Riverpod listener may resume only after the window closes.
      // Stop publishing synchronously without blocking shutdown on delivery.
      unawaited(_changes.close());
    }
  }
}
