// Release-only exercise of the production reader. Not linked by lib/main.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/data/services/pdf_export.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/services/process_tree.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/ui/features/editor/annotation_model.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import 'p2_cold.dart' as matrix;
import 'p2_offline.dart' as checks;

final frame = GlobalKey();
final clock = Stopwatch()..start();
late File log;
void record(String s) => log.writeAsStringSync(
  '${clock.elapsedMilliseconds} $s\n',
  mode: FileMode.append,
  flush: true,
);
void ensure(bool ok, String msg) {
  if (!ok) {
    throw StateError(msg);
  }
}

Future<void> pause(int ms) => Future<void>.delayed(Duration(milliseconds: ms));
int now() => DateTime.now().microsecondsSinceEpoch;

Iterable<T> find<T extends Widget>([Element? from]) sync* {
  final el = from ?? frame.currentContext! as Element;
  if (el.widget is T) {
    yield el.widget as T;
  }
  final children = <Element>[];
  el.visitChildren(children.add);
  for (final c in children) {
    yield* find<T>(c);
  }
}

bool readable([int? page]) {
  final viewport = find<PageViewport>().firstOrNull;
  if (viewport == null || page != null && viewport.index != page) {
    return false;
  }
  return find<RawImage>().any((i) => (i.image?.width ?? 0) > 300);
}

Future<void> until(bool Function() test) async {
  final watch = Stopwatch()..start();
  while (!test()) {
    if (watch.elapsedMilliseconds > 30000) {
      throw StateError(
        'Window timeout ${find<Text>().map((t) => t.data).take(18)}',
      );
    }
    await pause(12);
  }
  await WidgetsBinding.instance.endOfFrame;
}

Future<void> shot(String label) async {
  await WidgetsBinding.instance.endOfFrame;
  final boundary =
      frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File('$label.png').writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
}

void turn(bool forward) {
  final key = forward
      ? const SingleActivator(LogicalKeyboardKey.pageDown)
      : const SingleActivator(LogicalKeyboardKey.pageUp);
  final action = find<CallbackShortcuts>()
      .map((w) => w.bindings[key])
      .whereType<VoidCallback>()
      .first;
  action();
}

Future<void> exercise(ProviderContainer container) async {
  final nav = container.read(readerProvider.notifier);
  final opened = now();
  await nav.open(File('G.duoscore').absolute.path);
  await until(() => readable(0));
  final id = container.read(readerProvider).score!.id;
  await until(
    () =>
        container.read(sheetProvider((id, 1))).value?.marks.isNotEmpty == true,
  );
  record('replayReadyMs=${(now() - opened) / 1000}');
  await shot('start');
  final timing = <List<int>>[];
  final phases = <Json>[];
  var round = 0;
  var active = false;
  void collect(List<ui.FrameTiming> frames) {
    if (!active) return;
    for (final t in frames) {
      timing.add([
        round,
        now(),
        t.buildDuration.inMicroseconds,
        t.rasterDuration.inMicroseconds,
        t.totalSpan.inMicroseconds,
      ]);
    }
  }

  WidgetsBinding.instance.addTimingsCallback(collect);
  // Warm all thumbnails and visible page projections before the timed passes.
  for (var n = 1; n < 50; n++) {
    turn(true);
    await until(() => readable(n));
    await until(
      () =>
          container.read(sheetProvider((id, n + 1))).value?.marks.isNotEmpty ==
          true,
    );
    await shot('warm-${n.toString().padLeft(2, '0')}');
    record('recording page=${n + 1}');
  }
  await shot('last');
  for (var n = 48; n >= 0; n--) {
    turn(false);
    await until(() => readable(n));
  }
  await pause(1200);
  for (round = 1; round <= 3; round++) {
    final begin = now();
    record('round $round begin');
    final counts = <int>{};
    final watch = Stopwatch()..start();
    active = true;
    final list = find<ListView>()
        .firstWhere((v) => v.itemExtent == 166)
        .controller!;
    for (var leg = 0; leg < 2; leg++) {
      final direction = leg == 0;
      for (var j = 1; j <= 49; j++) {
        final target = direction ? j : 49 - j;
        turn(direction);
        await until(() => readable(target));
        await until(
          () =>
              container
                  .read(sheetProvider((id, target + 1)))
                  .value
                  ?.marks
                  .isNotEmpty ==
              true,
        );
        counts.add(target);
        // Exercise the real list and keep the selected page in view.
        final limit = list.position.maxScrollExtent;
        final due = ((49 * leg + j) * 120000 / 98).round();
        final remaining = due - watch.elapsedMilliseconds;
        if (remaining > 20) {
          await list.animateTo(
            limit * target / 49,
            duration: Duration(milliseconds: remaining),
            curve: Curves.linear,
          );
        }
      }
    }
    // The selected thumbnail may already be at the scroll limit.
    final wait = 120000 - watch.elapsedMilliseconds;
    if (wait > 0) await pause(wait);
    active = false;
    ensure(counts.length == 50, 'not all pages visible');
    final end = now();
    record('round $round idle');
    await pause(30000);
    phases.add({
      'round': round,
      'begin': begin,
      'end': end,
      'idle': now(),
      'pages': counts.length,
    });
    await File('phases.json').writeAsString(jsonEncode(phases));
    await File('frames.csv').writeAsString(
      'round,timeUs,buildUs,rasterUs,totalUs\n${timing.map((v) => v.join(",")).join("\n")}\n',
    );
  }
  WidgetsBinding.instance.removeTimingsCallback(collect);
  ensure(timing.isNotEmpty, 'missing frame timings');
}

Future<void> main(List<String> args) async {
  final phase = args.first;
  log = File('$phase.log');
  record('start pid=$pid time=${now()} isolated=$isolatedWindows');
  try {
    WidgetsFlutterBinding.ensureInitialized();
    final errors = <String>[];
    FlutterError.onError = (e) {
      errors.add(e.toString());
      record(e.toString());
    };
    await pdfrxFlutterInitialize();
    final dir = Directory('work-$phase')..createSync();
    final db = WorkspaceDatabase.file(File('${dir.path}/workspace.sqlite'));
    final store = RecognitionStore(db);
    final lib = LocalLibrary(db, dir, inspectPdf);
    final calls = <String>[];
    final queue = RecognitionQueue(
      store,
      dir,
      (p, d) => Audiveris(
        p,
        Directory('data/flutter_assets/assets/omr'),
        d,
        onStart: (face, pid) => calls.add(face),
      ),
    );
    final scope = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(lib),
        queueProvider.overrideWithValue(queue),
      ],
    );
    runApp(
      RepaintBoundary(
        key: frame,
        child: UncontrolledProviderScope(
          container: scope,
          child: const DuoScore(),
        ),
      ),
    );
    await WidgetsBinding.instance.endOfFrame;
    final nav = scope.read(readerProvider.notifier);
    final start = now();
    if (phase == 'portable') {
      final paths = await scope.read(enginePathsProvider.future);
      ensure(paths.bundled, 'External runtime');
      record(jsonEncode(paths.toJson()));
      await nav.open(File('mixed-book.pdf').absolute.path);
      await until(() => readable(0));
      final book = scope.read(readerProvider).score!;
      await scope.read(recognitionProvider.notifier).start(book, [1, 2, 3]);
      final rows = await store.statuses(book.id).first;
      ensure(
        rows.length == 3 && calls.join(',') == families.join(','),
        'Unexpected calls: $calls, ${rows.map((r) => r.failure)}',
      );
      for (final r in rows) {
        ensure(
          r.selected == families[r.number - 1] && r.active != null,
          'Recognition ${r.failure}',
        );
        record('page=${r.number} ${r.selected} ${r.state}');
      }
      await until(
        () =>
            scope.read(sheetProvider((book.id, 1))).value?.marks.length == 102,
      );
      final editor = Editor(db, book.id);
      final key = (workspace: book.id, page: 1, job: rows.first.active!);
      final mark = (await editor.marks(key)).first;
      await editor.patch(key, '字体', {
        mark.id: {'font': 'Georgia', 'bold': true},
      });
      final plan = await ExportPlan.prepare(db, book);
      ensure(plan.count == 306, 'Expected 306 marks, got ${plan.count}');
      final preview = await plan.render(paths.python);
      try {
        await preview.publish(File('portable-export.pdf').absolute.path);
      } finally {
        await preview.close();
      }
      record('exported=${plan.count}');
    } else if (phase == 'matrix') {
      await matrix.exerciseMatrix(['cold'], record);
    } else if (phase == 'queue' || phase == 'queueMissing') {
      await checks.exerciseQueue([phase], record);
    } else if (phase == 'migrate') {
      for (var version = 1; version <= 7; version++) {
        final migrated = WorkspaceDatabase.file(File('v$version.sqlite'));
        try {
          final projects = await migrated.select(migrated.projects).get();
          ensure(projects.isNotEmpty, 'empty fixture');
          ensure(
            (await migrated.customSelect('pragma foreign_key_check').get())
                .isEmpty,
            'fk',
          );
          record('v$version projects=${projects.length}');
        } finally {
          await migrated.close();
        }
      }
      for (final name in ['future', 'broken']) {
        final invalid = WorkspaceDatabase.file(File('$name.sqlite'));
        var refused = false;
        try {
          await invalid.select(invalid.projects).get();
        } catch (_) {
          refused = true;
        } finally {
          await invalid.close();
        }
        ensure(refused, 'bad migration');
      }
      for (var i = 0; i < 10; i++) {
        final file = File('cycle.sqlite');
        final child = WorkspaceDatabase.file(file);
        final repository = LocalLibrary(child, dir, inspectPdf);
        final worker = RecognitionQueue(
          RecognitionStore(child),
          dir,
          (_, _) => throw StateError('Unexpected engine'),
        );
        final life = ProviderContainer(
          overrides: [
            libraryProvider.overrideWithValue(repository),
            queueProvider.overrideWithValue(worker),
          ],
        );
        final id = i == 0
            ? (await repository.archives.open('H.duoscore'))!
            : (await repository.recent().first).single.id;
        final watch = sheetProvider((id, 1));
        final link = life.listen(watch, (_, _) {}, fireImmediately: true);
        final projection = await life.read(watch.future);
        final view = life.read(annotationStoreProvider);
        ensure(
          projection.marks.length == 102 && view.listeners == 1,
          'missing listeners',
        );
        link.close();
        await life.pump();
        await until(() => view.listeners == 0);
        ensure(!life.read(watch.exists), 'subscription remains');
        life.dispose();
        await worker.close();
        await child.close();
        final closed = await file.rename('closed.sqlite');
        await closed.rename(file.path);
        record('cycle=${i + 1} listeners=${view.listeners} rename=ok');
      }
    } else if (phase == 'check') {
      await nav.open(File('H.duoscore').absolute.path);
      await until(() => readable());
      final h = scope.read(readerProvider).score!;
      await until(
        () =>
            scope.read(sheetProvider((h.id, 1))).value?.marks.isNotEmpty ==
            true,
      );
      ensure(calls.isEmpty, 'unexpected recognition');
      await shot('reopened');
      await queue.run(
        h,
        [1],
        const RecognitionOptions(),
        const EnginePaths('missing', 'missing', 'missing'),
      );
      final failure = (await store.statuses(h.id).first).first.failure;
      ensure(failure?.contains('audiveris.jar') == true, 'missing engine');
      record('existing marks available, missing engine $failure');
      await nav.open(File('G.pdf').absolute.path);
      final score = scope.read(readerProvider).score!;
      final config = EnginePaths.defaults();
      await queue.run(score, [37], const RecognitionOptions(), config);
      final state = (await store.statuses(score.id).first).single;
      ensure(
        state.active != null && calls.isNotEmpty,
        'recognition: ${state.failure}',
      );
      record('configured page 37 ${state.selected} calls=$calls');
    } else if (phase == 'scroll') {
      await exercise(scope);
    } else {
      await nav.open(File('G.pdf').absolute.path);
      await until(() => readable(0));
      record('firstUs=${now() - start} ready=${now()}');
      await pause(450);
    }
    nav.home();
    await pause(300);
    ensure(
      scope.read(annotationStoreProvider).listeners == 0,
      'stale page subscriptions',
    );
    record('subscriptions released');
    await queue.close().timeout(const Duration(seconds: 4));
    record('queue closed');
    runApp(const SizedBox.shrink());
    await WidgetsBinding.instance.endOfFrame;
    record('unmounted');
    scope.dispose();
    await db.close().timeout(const Duration(seconds: 6));
    ensure(errors.isEmpty, 'Flutter error');
    record('done');
    exit(0);
  } catch (e, s) {
    record('failure $e\n$s');
    exit(1);
  }
}
