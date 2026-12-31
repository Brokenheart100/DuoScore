import 'dart:io';
import 'dart:async';
import 'dart:convert';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/process_tree.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

void ensure(bool ok, String message) {
  if (!ok) throw StateError(message);
}

Future<void> main(List<String> args) async {
  ensure(isolatedWindows, 'Requires an isolated Windows token');
  await exerciseQueue(args, stdout.writeln);
}

/// Shared with the standalone offline test kit. The caller records whether
/// isolation is provided by the OS token or by the physical test environment.
Future<void> exerciseQueue(
  List<String> args,
  void Function(String) report,
) async {
  final root = Directory(args.single);
  ensure(!await root.exists(), 'Fresh directory required');
  await root.create();
  final file = File('${root.path}/workspace.sqlite');
  final db = WorkspaceDatabase.file(file);
  final pages = jsonDecode(await File('book.json').readAsString()) as List;
  ensure(pages.length == 3, 'Expected three pages');
  final library = LocalLibrary(
    db,
    root,
    (_) async => pages.map((page) {
      final box = (
        left: 0.0,
        top: (page[1] as num).toDouble(),
        bottom: 0.0,
        right: (page[0] as num).toDouble(),
      );
      return PageGeometry(box, box, page[2]);
    }).toList(),
  );
  final book = await library.importPdf('test/fixtures/p0/mixed-book.pdf');
  final store = RecognitionStore(db);
  final calls = <String>[];
  final started = Completer<int>();
  bool cancelling = false;
  final queue = RecognitionQueue(
    store,
    root,
    (paths, dir) => Audiveris(
      paths,
      Directory('assets/omr'),
      dir,
      onStart: (face, pid) {
        calls.add(face);
        report('$face pid=$pid');
        if (cancelling && !started.isCompleted) started.complete(pid);
      },
    ),
  );
  final paths = EnginePaths.defaults();
  Future<void> check(
    List<int> pages,
    RecognitionOptions options,
    String expected,
  ) async {
    final timer = Stopwatch()..start();
    final first = calls.length;
    await queue.run(book, pages, options, paths);
    final rows = await store.statuses(book.id).first;
    final actual = calls.skip(first).join(',');
    report(
      'durationMs=${timer.elapsedMilliseconds} pages=$pages new=$actual states=${rows.map((r) => [r.number, r.selected, r.state, r.reason, r.failure])}',
    );
    ensure(
      rows.every((r) => r.state == 'ok' || r.state == 'review'),
      'Engine error',
    );
    ensure(actual == expected, 'Expected $expected, got $actual');
  }

  const auto = RecognitionOptions();
  String original = '';
  String active = '';
  try {
    if (args.single == 'queueMissing') {
      await queue.run(
        book,
        [3],
        const RecognitionOptions(mode: 'Primus'),
        paths,
      );
      final failure = (await store.statuses(book.id).first).single;
      report('missing template: ${failure.failure}');
      ensure(
        failure.state == 'failed' &&
            failure.failure!.contains('res/Primus.ttf') &&
            calls.isEmpty,
        'Silent template substitution',
      );
      await check([3], auto, 'Bravura,Leland');
      final fallback = (await store.statuses(book.id).first).single;
      ensure(
        fallback.selected != 'Primus' && fallback.reason!.contains('partial'),
        'Missing fallback evidence',
      );
      return;
    }
    await check([2], auto, 'Leland');
    final lone = (await store.statuses(book.id).first).single;
    ensure(lone.number == 2, 'Unrequested page scheduled');
    active = lone.active!;
    final heads = await store.heads(book.id, 2, active);
    ensure(heads.length == 102, 'Incorrect count');
    original = heads.first['uid'];
    await check([1, 2, 3], auto, 'Bravura,Primus');
    await check([1, 2, 3], auto, '');
    await check(
      [2],
      const RecognitionOptions(overrides: {2: 'Primus'}),
      'Primus',
    );
    final pending = (await store.statuses(book.id).first)[1];
    ensure(
      pending.active == active && pending.pending != null,
      'Staged page overwritten',
    );
    await check([2], auto, '');
    await check([2], const RecognitionOptions(early: .93), '');
    final changed = (await store.statuses(book.id).first)[1];
    ensure(
      lone.details['decisionKey'] != changed.details['decisionKey'],
      'Stale scoring',
    );
    final before = calls.length;
    cancelling = true;
    final running = queue.run(
      book,
      [1, 2, 3],
      const RecognitionOptions(dpi: 360),
      paths,
    );
    final pid = await started.future.timeout(const Duration(seconds: 50));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final watch = Stopwatch()..start();
    await queue.cancel();
    await running;
    final elapsed = watch.elapsedMilliseconds;
    ensure(elapsed < 5000 && calls.length == before + 1, 'Cancellation failed');
    report('Cancelled pid=$pid in $elapsed ms');
    final after = await store.statuses(book.id).first;
    ensure(after.every((r) => r.state == 'cancelled'), 'Late result');
  } finally {
    await queue.close();
    await db.close();
  }
  final reopened = WorkspaceDatabase.file(file);
  try {
    final saved = RecognitionStore(reopened);
    ensure((await saved.options(book.id)).dpi == 360, 'Settings lost');
    ensure(
      (await saved.statuses(book.id).first)[1].active == active,
      'Active batch changed',
    );
    ensure(
      (await saved.heads(book.id, 2, active)).first['uid'] == original,
      'Stable ID changed',
    );
    ensure(
      (await reopened.customSelect('pragma foreign_key_check').get()).isEmpty,
      'Broken foreign key',
    );
    for (final row in await reopened.select(reopened.pagePublications).get()) {
      final page = (await reopened.select(reopened.recognitionPages).get())
          .singleWhere((p) => p.job == row.active && p.number == row.number);
      ensure(page.reason == 'font-hint', 'Decision reason lost');
      report(
        'Restored ${row.number} ${page.selected} ${page.reason} ${row.active}',
      );
    }
  } finally {
    await reopened.close();
  }
  report('Offline queue passed.');
}
