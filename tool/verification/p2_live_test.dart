import 'dart:async';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('real Windows child processes, selected pages, whole book, cache and cancellation', () async {
    final root = await Directory('artifacts/verification/P2')
        .createTemp('live ');
    debugPrint(root.path);
    final file = File('${root.path}/workspace.sqlite');
    final db = WorkspaceDatabase.file(file);
    const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
    final library = LocalLibrary(
      db,
      root,
      (_) async => List.filled(3, const PageGeometry(box, box, 0)),
    );
    final book = await library.importPdf('test/fixtures/p0/mixed-book.pdf');
    final store = RecognitionStore(db);
    final calls = <String>[];
    Completer<int>? start;
    final queue = RecognitionQueue(
      store,
      root,
      (paths, dir) => Audiveris(
        paths,
        Directory('assets/omr'),
        dir,
        onStart: (face, pid) {
          calls.add('$face:$pid');
          if (start != null && !start.isCompleted) start.complete(pid);
        },
      ),
    );
    final paths = EnginePaths.defaults();
    addTearDown(() async {
      await queue.close();
      await db.close();
    });
    final stream = queue.progress().listen((p) {
      if (p != null) debugPrint('${p.number} ${p.stage}');
    });
    addTearDown(stream.cancel);
    const auto = RecognitionOptions();
    Future<void> check(
      List<int> numbers,
      RecognitionOptions options,
      int expected,
    ) async {
      final n = calls.length;
      await queue.run(book, numbers, options, paths);
      final rows = await store.statuses(book.id).first;
      debugPrint(
        '$numbers ${calls.skip(n)} ${rows.map((e) => [e.state, e.selected, e.failure, e.reason, e.details["count"]])}',
      );
      expect(rows.every((e) => !e.retryable), isTrue);
      expect(calls.length - n, expected);
    }

    await check([2], auto, 1);
    final one = (await store.statuses(book.id).first).single;
    expect(one.number, 2);
    final heads = await store.heads(book.id, 2, one.active!);
    expect(heads.length, 102);
    await check([1, 2, 3], auto, 2);
    await check([1, 2, 3], auto, 0);
    const override = RecognitionOptions(overrides: {2: 'Primus'});
    await check([2], override, 1);
    final pending = (await store.statuses(book.id).first)[1];
    expect(pending.pending, isNotNull);
    expect(pending.active, one.active);
    await check([2], auto, 0);
    await check([2], const RecognitionOptions(early: .93), 0);
    final changed = (await store.statuses(book.id).first)[1];
    expect(changed.details['decisionKey'], isNot(one.details['decisionKey']));
    await check([1], const RecognitionOptions(mode: 'Bravura', dpi: 360), 1);
    start = Completer<int>();
    final active = queue.run(
      book,
      [1, 2, 3],
      const RecognitionOptions(mode: 'Leland', dpi: 360),
      paths,
    );
    final pid = await start.future.timeout(const Duration(seconds: 40));
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final clock = Stopwatch()..start();
    await queue.cancel();
    await active;
    clock.stop();
    final after = await store.statuses(book.id).first;
    expect(after.map((p) => p.state), everyElement('cancelled'));
    final list = await Process.run('tasklist.exe', [
      '/FI',
      'PID eq $pid',
      '/FO',
      'CSV',
      '/NH',
    ]);
    expect(list.exitCode, 0);
    expect(list.stdout.toString(), isNot(contains('"$pid"')));
    debugPrint(
      'cancel pid=$pid elapsed=${clock.elapsedMilliseconds}ms, gone, all 3 cancelled, calls=$calls',
    );
    expect(clock.elapsedMilliseconds, lessThan(5000));
    expect(
      (await store.heads(book.id, 2, one.active!)).first['uid'],
      heads.first['uid'],
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await stream.cancel();
    await db.close();
    final reopened = WorkspaceDatabase.file(file);
    final stored = RecognitionStore(reopened);
    expect((await stored.options(book.id)).dpi, 360);
    expect((await stored.statuses(book.id).first)[1].active, one.active);
    expect((await stored.heads(book.id, 2, one.active!)).length, 102);
    await reopened.close();
  }, timeout: const Timeout(Duration(minutes: 10)));
}
