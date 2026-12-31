import 'dart:io';

import 'package:archive/archive.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/note_parser.dart';
import 'package:duoscore/data/services/process_tree.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const auto = RecognitionOptions();
const paths = EnginePaths('unused', 'unused', 'unused');
final raw = File('test/fixtures/p2/heads.tsv').readAsStringSync();

Json metadata(String sha, int n) => {
  'page': n,
  'sha256': sha,
  'size': [600, 800],
  'pixels': [2400, 3200],
  'rotation': 0,
  'origin': [0, 0],
  'fonts': {'Bravura': 112},
  'blank': false,
  'scale': 4.0,
};
final meta = metadata('a', 1);
final candidate = parseNotes(raw, meta);

class TestEngine implements PageEngine {
  final calls = <int>[];
  String version = 'v1';
  String? failure;
  @override
  Future<String> initialize(StopToken token) async => version;
  Json result(String sha, int page) {
    final data = metadata(sha, page);
    return {
      'meta': data,
      'status': 'ok',
      'reason': 'font-hint',
      'mode': 'auto',
      'identity': version,
      'early': .94,
      'decisionKey': '$version-$page',
      'selected': 'Bravura',
      'candidateKeys': ['$version-$page'],
      'trials': [
        {'request': 'Bravura', 'effective': 'Bravura', 'hit': false},
      ],
      'notes': parseNotes(raw, data).notes,
      'cache': <String, String>{'$version-$page': raw},
    };
  }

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
    calls.add(page);
    if (failure != null) throw RecognitionFailure(failure!, 'injected');
    return result(sha, page);
  }
}

void main() {
  test('P8 missing Primus has a resource-specific error and no silent substitution', () async {
    final dir = await Directory.systemTemp.createTemp('p8-jar');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/audiveris.jar');
    final jar = Archive()
      ..addFile(ArchiveFile.bytes('res/Bravura.otf', [1]))
      ..addFile(ArchiveFile.bytes('res/Leland.otf', [1]))
      ..addFile(ArchiveFile.bytes('res/Primus.ttf', []));
    await file.writeAsBytes(ZipEncoder().encode(jar));
    expect(await missingTemplates(file), {'Primus': 'res/Primus.ttf'});
    jar.addFile(ArchiveFile.bytes('res/Primus.ttf', [2]));
    await file.writeAsBytes(ZipEncoder().encode(jar));
    expect(await missingTemplates(file), isEmpty);
  });
  test('range validation, ordering, duplicates and rejection', () {
    expect(parsePageRange('3，1-2,2', 3), [1, 2, 3]);
    for (final value in ['', '0', '4', '3-1', '1.2', '1,', '1-2-3']) {
      expect(() => parsePageRange(value, 3), throwsFormatException);
    }
  });
  test(
    'real TSV, optional fields, truncated, corrupt and invalid geometry',
    () {
      expect(candidate.notes.length, 112);
      expect(candidate.notes.first['clef'], 'G_CLEF');
      expect(candidate.notes.first['unknown'], contains('fifths'));
      for (final invalid in [
        'garbage',
        raw.replaceFirst('voice', ''),
        raw.replaceFirst('END', 'end'),
        raw.replaceFirst('1145', '-50'),
        raw.replaceFirst('0.939', 'NaN'),
        raw.replaceFirst('1145\t', ''),
      ]) {
        expect(
          () => parseNotes(invalid, meta),
          throwsA(
            isA<RecognitionFailure>().having((e) => e.code, 'code', 'output'),
          ),
        );
      }
    },
  );
  test(
    'auto single hint, weak first, tie, failure, no music and cancellation',
    () async {
      final calls = <String>[];
      Future<Candidate> run(String face) async {
        calls.add(face);
        return (effective: face, hit: false, notes: candidate.notes);
      }

      final one = await selectTemplate(meta, auto, StopToken(), run);
      expect(one['selected'], 'Bravura');
      expect(calls, ['Bravura']);
      calls.clear();
      final weak = await selectTemplate(meta, auto, StopToken(), (face) async {
        final trial = await run(face);
        if (face == 'Bravura') {
          return (
            effective: face,
            hit: false,
            notes: [
              for (final n in trial.notes) {...n, 'grade': .5},
            ],
          );
        }
        return trial;
      });
      expect(calls, families);
      expect(weak['selected'], 'Leland');
      expect(weak['reason'], contains('tie'));
      final partial = await selectTemplate(
        {...meta, 'fonts': {}},
        auto,
        StopToken(),
        (face) async {
          if (face == 'Leland') throw const RecognitionFailure('output', 'bad');
          return run(face);
        },
      );
      expect(partial['reason'], contains('partial'));
      expect(partial['selected'], 'Bravura');
      const forced = RecognitionOptions(
        mode: 'Leland',
        overrides: {1: 'Primus'},
      );
      final failed = await selectTemplate(
        meta,
        forced,
        StopToken(),
        (face) async => candidate,
      );
      expect(failed['status'], 'failed');
      expect(failed['trials'].single['request'], 'Primus');
      final blank = await selectTemplate(
        {...meta, 'blank': true},
        auto,
        StopToken(),
        run,
      );
      expect(blank['trials'], isEmpty);
      final token = StopToken();
      calls.clear();
      await expectLater(
        selectTemplate({...meta, 'fonts': {}}, auto, token, (face) {
          token.cancel();
          return run(face);
        }),
        throwsA(isA<RecognitionFailure>()),
      );
      expect(calls.length, 1);
    },
  );

  test('Windows job timeout is distinct from missing engine', () async {
    final dir = await Directory.systemTemp.createTemp('p2proc');
    addTearDown(() => dir.delete(recursive: true));
    await expectLater(
      runChild(
        '${Platform.environment["SystemRoot"]}\\System32\\ping.exe',
        ['-n', '12', '127.0.0.1'],
        dir,
        'wait',
        StopToken(),
        const Duration(milliseconds: 150),
      ),
      throwsA(
        isA<RecognitionFailure>().having(
          (e) => e.code,
          'diagnostic',
          'timeout',
        ),
      ),
    );
    await expectLater(
      Audiveris(paths, dir, dir).initialize(StopToken()),
      throwsA(
        isA<RecognitionFailure>().having(
          (e) => e.code,
          'diagnostic',
          'missing',
        ),
      ),
    );
  }, skip: !Platform.isWindows);

  group('Drift v2 recognition transactions', () {
    late Directory dir;
    late WorkspaceDatabase db;
    late RecognitionStore store;
    late TestEngine engine;
    late RecognitionQueue queue;
    late Score score;
    late LocalLibrary library;
    bool inject = false;
    void connect() {
      db = WorkspaceDatabase.file(File('${dir.path}/db.sqlite'));
      store = RecognitionStore(
        db,
        beforeCheckpoint: (page) {
          if (inject && page == 2) {
            throw StateError('interrupted between notes and checkpoint');
          }
        },
      );
      queue = RecognitionQueue(store, dir, (_, _) => engine);
      const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
      library = LocalLibrary(
        db,
        dir,
        (_) async => List.filled(3, const PageGeometry(box, box, 0)),
      );
    }

    Future<void> close() async {
      await queue.close();
      await db.close();
    }

    Future<void> restart() async {
      await close();
      connect();
      await store.recover();
      score = await library.reopen(score.id);
    }

    setUp(() async {
      inject = false;
      dir = await Directory.systemTemp.createTemp('p2');
      engine = TestEngine();
      connect();
      score = await library.importPdf('test/fixtures/p0/mixed-book.pdf');
    });
    tearDown(() async {
      await close();
      await dir.delete(recursive: true);
    });
    test('P8 close does not wait for a paused progress subscriber', () async {
      final listener = queue.progress().listen((_) {});
      await Future<void>.delayed(Duration.zero);
      listener.pause();
      try {
        await queue.close().timeout(const Duration(seconds: 2));
      } finally {
        await listener.cancel();
      }
    });
    test('M6 rollback, retry only failed page, stable ID, duplicate delivery', () async {
      inject = true;
      await queue.run(score, [1, 2, 3], auto, paths);
      final rows = await store.statuses(score.id).first;
      expect(rows.map((r) => r.state), ['ok', 'failed', 'ok']);
      final batch = rows.first.job;
      expect(await store.heads(score.id, 2, batch), isEmpty);
      expect((await db.select(db.recognitionFontTrials).get()).length, 2);
      expect(await store.cached(score.id, 'v1-2'), isNull);
      final first = await store.heads(score.id, 1, batch);
      expect(first.length, 112);
      expect((await store.heads(score.id, 3, batch)).length, 112);
      expect(
        await store.commit(
          score,
          batch,
          1,
          engine.result(score.digest, 1),
          StopToken(),
        ),
        isFalse,
      );
      inject = false;
      await restart();
      expect(
        (await store.heads(score.id, 1, batch)).first['uid'],
        first.first['uid'],
      );
      await queue.run(score, [1, 2, 3], auto, paths, resume: true);
      expect(engine.calls, [1, 2, 3, 2]);
      expect((await db.select(db.notes).get()).length, 336);
      expect(
        (await store.statuses(score.id).first).map((r) => r.state),
        everyElement('ok'),
      );
      expect(await db.customSelect('pragma foreign_key_check').get(), isEmpty);
      debugPrint(
        'M6 pages before=112/0/112 after=112/112/112 calls=${engine.calls} batch=$batch',
      );
    });
    test('interruption, invalid cache, changed version, stale and cancelled callback', () async {
      await queue.run(score, [1], auto, paths);
      await store.begin(score, 'broken', [2, 3], auto, engine.version);
      await store.claim(score.id, 'broken', 2);
      await restart();
      final rows = await store.statuses(score.id).first;
      expect(rows.map((e) => e.state), ['ok', 'interrupted', 'interrupted']);
      expect(
        await store.commit(
          score,
          'broken',
          2,
          engine.result(score.digest, 2),
          StopToken(),
        ),
        isFalse,
      );
      await queue.run(score, [1, 2, 3], auto, paths, resume: true);
      expect(engine.calls, [1, 2, 3]);
      await db.customStatement(
        "UPDATE recognition_cache SET checksum='invalid' WHERE fingerprint='v1-2'",
      );
      await queue.run(score, [1, 2, 3], auto, paths, resume: true);
      expect(engine.calls, [1, 2, 3, 2]);
      engine.version = 'v2';
      await queue.run(score, [1], auto, paths, resume: true);
      expect(engine.calls, [1, 2, 3, 2, 1]);
      final pending = (await store.statuses(score.id).first).first;
      expect(pending.active, rows.first.active);
      expect(pending.pending, isNotNull);
      await store.accept(score.id, 1, pending.pending!);
      await store.begin(score, 'cancel', [1], auto, engine.version);
      await store.claim(score.id, 'cancel', 1);
      await store.finish(score.id, 'cancel', 'cancelled');
      expect(
        await store.commit(
          score,
          'cancel',
          1,
          engine.result(score.digest, 1),
          StopToken(),
        ),
        isFalse,
      );
      expect(await store.heads(score.id, 1, 'cancel'), isEmpty);
      expect(
        (await store.statuses(score.id).first).first.active,
        pending.pending,
      );
      debugPrint(
        'M6 restart ${rows.map((r) => r.state)}, engine calls ${engine.calls}, late rows=0',
      );
    });
    test(
      'failure preserves publication and same filename isolates workspace',
      () async {
        final path = '${dir.path}/same.pdf';
        await File('test/fixtures/p0/A1-1.pdf').copy(path);
        final a = await library.importPdf(path);
        await File('test/fixtures/p0/A1-2.pdf').copy(path);
        final b = await library.importPdf(path);
        await queue.run(a, [1], auto, paths);
        expect(await store.cached(b.id, 'v1-1'), isNull);
        expect(await store.statuses(b.id).first, isEmpty);
        expect(a.digest, isNot(b.digest));
        final batch = (await store.statuses(a.id).first).single.active;
        for (final code in ['output', 'timeout', 'missing']) {
          engine.failure = code;
          await queue.run(a, [1], auto, paths);
          final latest = (await store.statuses(a.id).first).single;
          expect(latest.failure, contains(code));
          expect(latest.active, batch);
        }
      },
    );
  });
}
