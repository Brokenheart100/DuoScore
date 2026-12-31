import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../domain/library_repository.dart';
import '../../domain/recognition.dart';
import '../../domain/recognition_status.dart';
import '../database/recognition_store.dart';
import '../services/app_log.dart';
import '../services/audiveris.dart';

/// Owned by the app. Widgets can subscribe and leave without owning the job.
class RecognitionQueue {
  RecognitionQueue(this.store, this.root, this.createEngine, {this.log});
  final RecognitionStore store;
  final Directory root;
  final PageEngine Function(EnginePaths, Directory) createEngine;
  final AppLog? log;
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
      log?.warning(
        'recognition.rejected',
        '无法启动识别任务',
        data: {
          'workspace': score.id,
          'reason': _closing ? 'closing' : 'busy',
          'pages': numbers,
        },
      );
      throw const RecognitionFailure('busy', '另一个任务正在运行');
    }
    if (numbers.isEmpty ||
        numbers.any((n) => n < 1 || n > score.pages.length)) {
      log?.warning(
        'recognition.rejected',
        '识别页码无效',
        data: {
          'workspace': score.id,
          'reason': 'invalid_pages',
          'pages': numbers,
          'page_count': score.pages.length,
        },
      );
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
    final requestedPages = List<int>.of(pages);
    final watch = Stopwatch()..start();
    int completed = 0;
    void report(int number, String step) =>
        _publish(JobProgress(id, number, completed, pages.length, step));
    report(0, '检查引擎');
    log?.info(
      'recognition.started',
      '开始识别任务',
      data: {
        'job': job,
        'workspace': id,
        'pages': requestedPages,
        'resume': resume,
        'mode': options.mode,
        'dpi': options.dpi,
        'early': options.early,
        'timeout': options.timeout,
        'overrides': options.overrides.length,
      },
    );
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
        log?.info(
          'recognition.resume_checked',
          '已检查可恢复页面',
          data: {
            'job': job,
            'workspace': id,
            'requested': requestedPages.length,
            'reused': requestedPages.length - missing.length,
            'pending': missing,
          },
        );
        pages = missing;
        if (pages.isEmpty) {
          log?.info(
            'recognition.finished',
            '识别任务已完成，没有待处理页面',
            data: {
              'job': job,
              'workspace': id,
              'state': 'up_to_date',
              'completed': 0,
              'failed': 0,
              'pages': 0,
              'duration_ms': watch.elapsedMilliseconds,
            },
          );
          return;
        }
      }
    } catch (e, st) {
      if (token.cancelled) {
        log?.info(
          'recognition.cancelled',
          _closing ? '识别任务因关闭而中断' : '识别任务已取消',
          data: {
            'job': job,
            'workspace': id,
            'phase': 'initialize',
            'duration_ms': watch.elapsedMilliseconds,
          },
        );
        return;
      }
      startupError = describe(e);
      final code = e is RecognitionFailure ? e.code : 'internal';
      log?.warning(
        'recognition.init_failed',
        '识别初始化失败',
        data: {
          'job': job,
          'workspace': id,
          'reason': startupError,
          'error_code': code,
          'resume': resume,
        },
        error: e,
        stackTrace: st,
      );
      if (resume) {
        final retryable = (await store.statuses(id).first)
            .where((r) => r.retryable)
            .map((r) => r.number)
            .toSet();
        pages = pages.where(retryable.contains).toList();
        if (pages.isEmpty) {
          log?.error(
            'recognition.failed',
            '识别任务失败',
            data: {
              'job': job,
              'workspace': id,
              'phase': 'initialize',
              'reason': startupError,
              'error_code': code,
              'duration_ms': watch.elapsedMilliseconds,
            },
            error: e,
            stackTrace: st,
          );
          rethrow;
        }
      }
    }
    if (token.cancelled) {
      log?.info(
        'recognition.cancelled',
        _closing ? '识别任务因关闭而中断' : '识别任务已取消',
        data: {
          'job': job,
          'workspace': id,
          'phase': 'initialize',
          'duration_ms': watch.elapsedMilliseconds,
        },
      );
      return;
    }
    try {
      await store.begin(score, job, pages, options, identity);
    } catch (e, st) {
      log?.error(
        'recognition.failed',
        '识别任务失败',
        data: {
          'job': job,
          'workspace': id,
          'phase': 'begin',
          'reason': describe(e),
          'duration_ms': watch.elapsedMilliseconds,
        },
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
    var state = 'interrupted';
    int failed = 0;
    var fatal = false;
    try {
      for (final n in pages) {
        token.check();
        if (!await store.claim(id, job, n)) {
          log?.debug(
            'recognition.page_skipped',
            '第 $n 页已在其他任务中处理',
            data: {'job': job, 'workspace': id, 'page': n},
          );
          continue;
        }
        report(n, '准备页面');
        final pageWatch = Stopwatch()..start();
        log?.debug(
          'recognition.page_started',
          '开始识别第 $n 页',
          data: {'job': job, 'workspace': id, 'page': n},
        );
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
          final trials = result['trials'] as List?;
          final trialErrors = <Map<String, Object?>>[
            for (final trial in trials ?? const [])
              if (trial is Map && trial['error'] != null)
                {'template': trial['request'], 'error': trial['error']},
          ];
          final data = <String, Object?>{
            'job': job,
            'workspace': id,
            'page': n,
            'status': result['status'],
            'template': result['selected'] ?? result['mode'],
            'reason': result['reason'],
            if (trials != null) 'trials': trials.length,
            if (trials != null)
              'cache_hits': trials.where((t) => t['hit'] == true).length,
            'duration_ms': pageWatch.elapsedMilliseconds,
          };
          if (result['status'] == 'failed') {
            failed++;
            log?.warning(
              'recognition.page_failed',
              '第 $n 页识别失败',
              data: {
                ...data,
                'error_code': 'no_valid_template',
                'reason': result['reason'] ?? 'failed',
                if (trialErrors.isNotEmpty) 'trial_errors': trialErrors,
              },
            );
          } else {
            log?.info('recognition.page_completed', '第 $n 页识别完成', data: data);
          }
        } catch (e, st) {
          token.check();
          failed++;
          final reason = describe(e);
          final code = e is RecognitionFailure ? e.code : 'internal';
          log?.warning(
            'recognition.page_failed',
            '第 $n 页识别失败',
            data: {
              'job': job,
              'workspace': id,
              'page': n,
              'reason': reason,
              'error_code': code,
              'duration_ms': pageWatch.elapsedMilliseconds,
            },
            error: e,
            stackTrace: st,
          );
          await store.fail(id, job, n, reason);
        }
        completed++;
      }
      state = failed > 0 ? 'partial' : 'done';
    } on RecognitionFailure catch (e, st) {
      if (!token.cancelled) {
        fatal = true;
        log?.error(
          'recognition.failed',
          '识别任务失败',
          data: {
            'job': job,
            'workspace': id,
            'phase': 'execute',
            'reason': describe(e),
            'error_code': e.code,
            'completed': completed,
            'failed': failed,
            'duration_ms': watch.elapsedMilliseconds,
          },
          error: e,
          stackTrace: st,
        );
        rethrow;
      }
      state = _closing ? 'interrupted' : 'cancelled';
    } catch (e, st) {
      fatal = true;
      log?.error(
        'recognition.failed',
        '识别任务失败',
        data: {
          'job': job,
          'workspace': id,
          'phase': 'execute',
          'reason': describe(e),
          'completed': completed,
          'failed': failed,
          'duration_ms': watch.elapsedMilliseconds,
        },
        error: e,
        stackTrace: st,
      );
      rethrow;
    } finally {
      await store.finish(id, job, state);
      if (!fatal) {
        log?.info(
          'recognition.finished',
          switch (state) {
            'done' => '识别任务完成',
            'partial' => '识别任务部分完成',
            'cancelled' => '识别任务已取消',
            _ => '识别任务已中断',
          },
          data: {
            'job': job,
            'workspace': id,
            'state': state,
            'completed': completed,
            'failed': failed,
            'pages': pages.length,
            'duration_ms': watch.elapsedMilliseconds,
          },
        );
      }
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
