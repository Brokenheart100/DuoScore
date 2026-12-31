import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/process_tree.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

void require(bool ok, String message) {
  if (!ok) {
    throw StateError(message);
  }
}

Future<void> main(List<String> args) async {
  final phase = args.first;
  require(isolatedWindows, 'AppContainer required');
  final dir = Directory('g-work')..createSync(recursive: true);
  final db = WorkspaceDatabase.file(File('g-work/run.sqlite'));
  final store = RecognitionStore(db);
  await store.recover();
  final manifest = jsonDecode(await File('G.json').readAsString());
  final lib = LocalLibrary(
    db,
    dir,
    (_) async => [for (final row in manifest['pages']) geometry(row['size'])],
  );
  final score = phase == 'cancel'
      ? await lib.importPdf('G.pdf')
      : await lib.reopen((await lib.recent().first).single.id);
  require(
    score.digest == manifest['sha256'] && score.pages.length == 50,
    'Invalid G',
  );
  final attempts = <int>[], calls = <int>[];
  final interrupted = Completer<void>();
  final started = Stopwatch()..start();
  final before = await store.statuses(score.id).first;
  final saved = {
    for (final s in before)
      if (s.active != null) s.number: s.active!,
  };
  late RecognitionQueue queue;
  queue = RecognitionQueue(
    store,
    dir,
    (paths, d) => Audiveris(
      paths,
      Directory('assets/omr'),
      d,
      onStart: (face, pid) {
        final n = queue.current!.number;
        calls.add(n);
        stdout.writeln('$phase OMR page=$n $face pid=$pid');
        if ((phase == 'cancel' && n == 2 || phase == 'close' && n == 3) &&
            !interrupted.isCompleted) {
          interrupted.complete();
        }
      },
    ),
  );
  final sub = queue.progress().listen((event) {
    if (event?.stage == '准备页面') {
      attempts.add(event!.number);
    }
  });
  try {
    const options = RecognitionOptions();
    final engine = EnginePaths.defaults();
    if (phase == 'cancel') {
      final missing = EnginePaths('missing', engine.jdk, engine.python);
      await queue.run(score, [1], options, missing);
      final failed = (await store.statuses(score.id).first).single;
      require(
        failed.failure!.contains('audiveris.jar') && failed.state == 'failed',
        'missing engine',
      );
      stdout.writeln('missing engine: ${failed.failure}');
      attempts.clear();
    }
    final all = List.generate(50, (i) => i + 1);
    final task = queue.run(
      score,
      all,
      options,
      engine,
      resume: phase != 'cancel',
    );
    int? cancelMs;
    if (phase == 'cancel' || phase == 'close') {
      await Future.any([task, interrupted.future]);
      require(interrupted.isCompleted, 'No child to interrupt');
      final timer = Stopwatch()..start();
      if (phase == 'cancel') {
        await queue.cancel();
      } else {
        await queue.close();
      }
      cancelMs = timer.elapsedMilliseconds;
    }
    await task;
    final elapsed = started.elapsedMilliseconds;
    final after = await store.statuses(score.id).first;
    final active = {
      for (final s in after)
        if (s.active != null) s.number: s.active!,
    };
    final errors = [
      for (final s in after)
        if (s.state == 'failed') '${s.number} ${s.failure}',
    ];
    final report = {
      'elapsedMs': elapsed,
      'stopMs': cancelMs,
      'calls': calls,
      'attempts': attempts,
      'prior': saved.keys.toList(),
      'published': active.length,
      'failed': errors,
      'statuses': [for (final s in after) s.state],
    };
    await File('$phase.json').writeAsString(jsonEncode(report));
    stdout.writeln(report);
    require(
      errors.isEmpty &&
          saved.entries.every(
            (e) =>
                active[e.key] == e.value &&
                !attempts.contains(e.key) &&
                !calls.contains(e.key),
          ),
      'failed or repeated page',
    );
    if (phase == 'cancel' || phase == 'close') {
      final n = phase == 'cancel' ? 2 : 3;
      require(
        active.length == n - 1 &&
            after[n - 1].state == (n == 2 ? 'cancelled' : 'interrupted') &&
            cancelMs! < 5000,
        'interrupt',
      );
      return;
    }
    require(
      active.length == 50 && attempts.length == 50 - saved.length,
      'pages',
    );
    final editor = Editor(db, score.id);
    final samples = <String, List<Json>>{};
    for (final n in [1, 25, 50]) {
      final k = (workspace: score.id, page: n, job: active[n]!);
      final rows = (await editor.marks(k))
          .where((m) => m.conflict == null)
          .take(10)
          .toList();
      require(rows.length == 10, 'sample');
      await editor.patch(k, 'G', {
        for (final m in rows)
          m.id: {'x': m.center.x + 1, 'y': m.center.y, 'color': 0xff207174},
      });
      final projected = {for (final m in await editor.marks(k)) m.id: m};
      for (final m in rows) {
        final a = projected[m.id]!;
        require(
          (a.center.x - m.center.x - 1).abs() < .0001 &&
              (a.center.y - m.center.y).abs() < .0001 &&
              a.manual &&
              a.style['color'] == 0xff207174,
          'edit',
        );
      }
      samples['$n'] = [for (final m in rows) projected[m.id]!.toJson()];
    }
    await lib.archives.save(score.id, 'G.duoscore');
    final blank = Directory('restored')..createSync();
    final fresh = WorkspaceDatabase.file(File('restored/verify.sqlite'));
    try {
      final copy = LocalLibrary(fresh, blank, lib.inspect);
      final id = (await copy.archives.open('G.duoscore'))!;
      final e = Editor(fresh, id);
      for (final n in [1, 25, 50]) {
        final marks = {
          for (final m in await e.marks((
            workspace: id,
            page: n,
            job: active[n]!,
          )))
            m.id: m,
        };
        for (final row in samples['$n']!) {
          require(
            jsonEncode(marks[row['id']]?.toJson()) == jsonEncode(row),
            'reopen',
          );
        }
      }
      await File('samples.json').writeAsString(jsonEncode(samples));
    } finally {
      await fresh.close();
    }
  } finally {
    await sub.cancel();
    if (phase != 'close') {
      await queue.close();
    }
    await db.close();
  }
}

PageGeometry geometry(List size) {
  final box = (
    left: 0.0,
    bottom: 0.0,
    right: (size[0] as num).toDouble(),
    top: (size[1] as num).toDouble(),
  );
  return PageGeometry(box, box, 0);
}
