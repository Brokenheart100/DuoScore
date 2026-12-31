import 'dart:convert';
import 'dart:io';

import 'package:duoscore/app/logging.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/app_log.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

List<Map<String, dynamic>> _records(File file) => [
  for (final line in file.readAsLinesSync())
    if (line.trim().isNotEmpty) jsonDecode(line) as Map<String, dynamic>,
];

class _FakeLibrary implements LibraryRepository {
  _FakeLibrary(this.score);
  final Score score;
  @override
  Future<Score> importPdf(String path) async => score;
  @override
  Future<Score> reopen(String id) async => score;
  @override
  Stream<List<Recent>> recent() => const Stream.empty();
  @override
  Stream<int> watchRevision(String id) => const Stream.empty();
}

class _MissingLibrary extends _FakeLibrary {
  _MissingLibrary() : super(const Score('x', 'x', 'x', 'x', []));
  @override
  Future<Score> importPdf(String path) async =>
      throw const LibraryError('找不到 PDF 文件，请检查路径。');
}

class _FailingEngine implements PageEngine {
  @override
  Future<String> initialize(StopToken token) async => 'test-identity';
  @override
  Future<Json> recognize({
    required String source,
    required String sha,
    required int page,
    required Directory folder,
    required RecognitionOptions options,
    required StopToken token,
    required void Function(String) progress,
    required CacheReader cached,
  }) async {
    throw const RecognitionFailure('engine', '模拟引擎失败');
  }
}

void main() {
  test(
    'writes structured JSONL records with session, fields and error',
    () async {
      final dir = await Directory.systemTemp.createTemp('duoscore-logs-');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final log = AppLog.open(
        directory: dir,
        console: false,
        session: 's-test',
      );
      log.info(
        'recognition.page_completed',
        '第 3 页识别完成',
        data: {
          'job': 'job-1',
          'page': 3,
          'template': 'Bravura',
          'duration_ms': 12,
          'cached': true,
          'skipped': null,
        },
      );
      log.warning(
        'render.failed',
        '页面渲染失败',
        data: {'page': 2},
        error: StateError('boom'),
        stackTrace: StackTrace.current,
      );
      log.error(
        'library.open_failed',
        '打开 PDF 失败',
        data: {'op': 'open-1', 'path': r'C:\乐谱\a.pdf', 'reason': '找不到文件'},
      );
      await log.close();

      expect(log.logFile, p.join(dir.path, 'duoscore.log'));
      final records = _records(File(log.logFile!));
      expect(records, hasLength(3));
      expect(records[0], {
        'ts': isA<String>(),
        'seq': 1,
        'level': 'info',
        'event': 'recognition.page_completed',
        'category': 'recognition',
        'session': 's-test',
        'message': '第 3 页识别完成',
        'job': 'job-1',
        'page': 3,
        'template': 'Bravura',
        'duration_ms': 12,
        'cached': true,
      });
      expect(records[1]['level'], 'warning');
      expect(records[1]['event'], 'render.failed');
      expect(records[1]['category'], 'render');
      expect(records[1]['error_type'], 'StateError');
      expect(records[1]['error'], contains('boom'));
      expect(records[1]['stack'], isNotEmpty);
      expect(records[2]['path'], r'C:\乐谱\a.pdf');
      expect(records[2]['seq'], 3);
      expect(log.talker.history, hasLength(3));
      final shown = log.talker.history.first as AppEventLog;
      expect(shown.message, contains('recognition.page_completed'));
      expect(shown.message, contains('job=job-1'));
      expect(shown.message, contains('page=3'));
    },
  );

  test('in-memory logger keeps history and correlation ids', () {
    final log = AppLog.inMemory(session: 's-mem');
    expect(log.nextId('open'), 'open-1');
    expect(log.nextId('open'), 'open-2');
    expect(log.nextId('save'), 'save-1');
    log.debug('app.probe', '调试事件');
    expect(log.logFile, isNull);
    expect(log.talker.history.single.message, contains('app.probe'));
  });

  test(
    'appends across sessions instead of truncating the active log',
    () async {
      final dir = await Directory.systemTemp.createTemp('duoscore-append-');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final first = AppLog.open(directory: dir, console: false, session: 's-1');
      first.info('app.started', 'first');
      await first.close();
      final second = AppLog.open(
        directory: dir,
        console: false,
        session: 's-2',
      );
      second.info('app.started', 'second');
      await second.close();
      final records = _records(File(p.join(dir.path, 'duoscore.log')));
      expect(records.map((r) => r['session']), ['s-1', 's-2']);
      expect(records.map((r) => r['seq']), [1, 1]);
    },
  );

  test('rotates by size and keeps only the newest rotated files', () async {
    final dir = await Directory.systemTemp.createTemp('duoscore-rotate-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final log = AppLog.open(
      directory: dir,
      console: false,
      session: 's-rotate',
      maxBytes: 300,
      maxRotatedFiles: 2,
    );
    for (var i = 1; i <= 8; i++) {
      log.info('app.tick', 'tick $i', data: {'n': i, 'padding': 'x' * 80});
    }
    await log.close();
    final current = File(p.join(dir.path, 'duoscore.log'));
    final one = File(p.join(dir.path, 'duoscore.log.1'));
    final two = File(p.join(dir.path, 'duoscore.log.2'));
    expect(current.existsSync(), isTrue);
    expect(one.existsSync(), isTrue);
    expect(two.existsSync(), isTrue);
    expect(File(p.join(dir.path, 'duoscore.log.3')).existsSync(), isFalse);
    expect(_records(two).map((r) => r['seq']), [6]);
    expect(_records(one).map((r) => r['seq']), [7]);
    expect(_records(current).map((r) => r['seq']), [8]);
  });

  test('logging survives an unwritable log directory', () async {
    final dir = await Directory.systemTemp.createTemp('duoscore-badlog-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final blocker = File(p.join(dir.path, 'not-a-directory'));
    await blocker.writeAsString('x');
    final log = AppLog.open(directory: Directory(blocker.path), console: false);
    expect(() => log.info('app.tick', 'still works'), returnsNormally);
    await log.close();
    expect(log.talker.history, hasLength(1));
  });

  test('error hooks record Flutter and platform errors and chain handlers', () {
    final log = AppLog.inMemory(session: 's-hooks');
    final oldFlutter = FlutterError.onError;
    final oldPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = oldFlutter;
      PlatformDispatcher.instance.onError = oldPlatform;
    });
    FlutterErrorDetails? chained;
    FlutterError.onError = (details) => chained = details;
    PlatformDispatcher.instance.onError = (error, stack) => true;
    installErrorHooks(log);

    final details = FlutterErrorDetails(
      exception: StateError('framework boom'),
      stack: StackTrace.current,
      library: 'test',
    );
    FlutterError.onError!(details);
    expect(chained, same(details));
    expect(
      PlatformDispatcher.instance.onError!(
        ArgumentError('async boom'),
        StackTrace.current,
      ),
      isTrue,
    );
    final entries = log.talker.history.cast<AppEventLog>().toList();
    expect(entries.map((e) => e.event), [
      'app.flutter_error',
      'app.platform_error',
    ]);
    expect(entries[0].data['library'], 'test');
    expect(entries[0].exception, isA<StateError>());
    expect(entries[1].exception, isA<ArgumentError>());
    expect(entries[1].stackTrace, isNotNull);
  });

  test('Riverpod observer records provider failures only', () {
    final log = AppLog.inMemory(session: 's-riverpod');
    final failing = Provider<int>((ref) => throw StateError('provider boom'));
    final healthy = Provider<int>((ref) => 7);
    final container = ProviderContainer(
      observers: [LoggingProviderObserver(log)],
    );
    addTearDown(container.dispose);

    expect(container.read(healthy), 7);
    // Riverpod wraps the original error; the observer must still see the cause.
    expect(() => container.read(failing), throwsA(anything));
    final entries = log.talker.history.cast<AppEventLog>().toList();
    expect(entries, hasLength(1));
    expect(entries.single.event, 'riverpod.provider_failed');
    expect(entries.single.category, 'riverpod');
    expect(entries.single.data['provider'], isNotEmpty);
    expect(entries.single.exception, isA<StateError>());
    expect(entries.single.stackTrace, isNotNull);
  });

  test('ReaderModel logs correlated open success at the UI boundary', () async {
    final log = AppLog.inMemory(session: 's-open');
    const score = Score('ws-1', '乐谱.pdf', '/tmp/乐谱.pdf', 'abc', []);
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(_FakeLibrary(score)),
        logProvider.overrideWithValue(log),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(readerProvider.notifier)
        .open('/tmp/乐谱.pdf', entry: 'cli');
    final entries = log.talker.history.cast<AppEventLog>().toList();
    expect(entries.map((e) => e.event), [
      'library.open_started',
      'library.open_succeeded',
    ]);
    expect(entries.map((e) => e.data['op']), ['open-1', 'open-1']);
    expect(entries[0].data['entry'], 'cli');
    expect(entries[0].data['kind'], 'pdf');
    expect(entries[1].data['workspace'], 'ws-1');
    expect(entries[1].data['pages'], 0);
    expect(container.read(readerProvider).score?.id, 'ws-1');
    expect(container.read(readerProvider).error, isNull);
  });

  test('ReaderModel logs open failure with cause and shown message', () async {
    final log = AppLog.inMemory(session: 's-open-fail');
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(_MissingLibrary()),
        logProvider.overrideWithValue(log),
      ],
    );
    addTearDown(container.dispose);

    await container.read(readerProvider.notifier).open('/tmp/missing.pdf');
    final state = container.read(readerProvider);
    expect(state.error, '找不到 PDF 文件，请检查路径。');
    final entries = log.talker.history.cast<AppEventLog>().toList();
    expect(entries.map((e) => e.event), [
      'library.open_started',
      'library.open_failed',
    ]);
    final failed = entries.last;
    expect(failed.data['reason'], '找不到 PDF 文件，请检查路径。');
    expect(failed.exception, isA<LibraryError>());
    expect(failed.stackTrace, isNotNull);
  });

  test(
    'RecognitionQueue logs task and page lifecycle with job correlation',
    () async {
      final root = await Directory.systemTemp.createTemp('duoscore-rec-log-');
      final db = WorkspaceDatabase.file(
        File(p.join(root.path, 'workspace.sqlite')),
      );
      addTearDown(() async {
        await db.close();
        if (await root.exists()) await root.delete(recursive: true);
      });
      final pdf = File(p.join(root.path, '乐谱.pdf'));
      await pdf.writeAsString('fake');
      const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
      final repo = LocalLibrary(
        db,
        root,
        (_) async => [PageGeometry(box, box, 0)],
      );
      final score = await repo.importPdf(pdf.path);
      final log = AppLog.inMemory(session: 's-rec');
      final queue = RecognitionQueue(
        RecognitionStore(db),
        root,
        (_, _) => _FailingEngine(),
        log: log,
      );

      await queue.run(
        score,
        [1],
        const RecognitionOptions(),
        const EnginePaths('h', 'j', 'p'),
      );
      final entries = log.talker.history.cast<AppEventLog>().toList();
      expect(entries.map((e) => e.event), [
        'recognition.started',
        'recognition.page_started',
        'recognition.page_failed',
        'recognition.finished',
      ]);
      final started = entries[0], failed = entries[2], finished = entries[3];
      final job = started.data['job'];
      expect(job, isA<String>());
      expect(started.data['workspace'], score.id);
      expect(started.data['pages'], [1]);
      expect(failed.data['job'], job);
      expect(failed.data['page'], 1);
      expect(failed.data['error_code'], 'engine');
      expect(failed.data['reason'], contains('模拟引擎失败'));
      expect(failed.exception, isA<RecognitionFailure>());
      expect(failed.stackTrace, isNotNull);
      expect(finished.data['job'], job);
      expect(finished.data['state'], 'partial');
      expect(finished.data['completed'], 1);
      expect(finished.data['failed'], 1);
    },
  );
}
