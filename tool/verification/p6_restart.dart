import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/domain/page_geometry.dart';

import '../../test/support/annotation_fixture.dart';

void require(bool ok, String message) {
  if (!ok) throw StateError(message);
}

Future<void> main(List<String> args) async {
  final crash = args.first == 'crash';
  if (!crash && args.first != 'recover') throw ArgumentError('crash | recover');
  final root = Directory(args.last)..createSync(recursive: true);
  final file = File('${root.path}/edits.sqlite');
  require(crash != file.existsSync(), 'Use fresh folder');
  final db = WorkspaceDatabase.file(file);
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  final lib = LocalLibrary(
    db,
    root,
    (_) async => [const PageGeometry(box, box, 0)],
  );
  final score = crash
      ? await lib.importPdf('test/fixtures/p0/B-1.pdf')
      : await lib.reopen((await lib.recent().first).single.id);
  final e = Editor(db, score.id), h = e.history;
  final k = (workspace: score.id, page: 1, job: 'second');
  final expected = File('${root.path}/expected.json');
  final engine = RecognitionStore(db);
  if (crash) {
    final heads = [
      for (int i = 0; i <= 500; i++)
        fixtureHead(i, Pt(20 + 22.0 * (i % 25), 30 + 33.0 * (i ~/ 25))),
    ];
    await seed(engine, score, [heads]);
    final first = (workspace: score.id, page: 1, job: 'seed');
    final orphan = (await e.marks(first)).firstWhere((m) => m.anchor.y == 690);
    await e.patch(first, '移动', {
      orphan.id: {'x': 47.0, 'y': 681.0, 'color': 0xffac4030},
    });
    await seed(engine, score, [heads.take(500).toList()], job: 'second');
    final plan = await e.preview(1, 'second');
    await e.confirm(plan);
    require((await e.pending().first).length == 1, 'pending');
    final rows = await e.marks(k);
    require(rows.length == 500, '500 objects');
    final patch = {
      for (final m in rows) m.id: {'color': 0xff017660},
    };
    final events = <int>[];
    final ready = List.generate(4, (_) => Completer<void>());
    final sub = e.store.watch(score.id, 1).listen((s) {
      final changed = s.marks
          .where((m) => m.style['color'] == 0xff017660)
          .length;
      if (events.isEmpty || events.last != changed) events.add(changed);
      if (events.length <= 4 && !ready[events.length - 1].isCompleted) {
        ready[events.length - 1].complete();
      }
    });
    Future<void> observed(int i) =>
        ready[i].future.timeout(const Duration(seconds: 12));
    await observed(0);
    final old = await h.snapshot(),
        r = await h.revision(),
        n = h.commands.length;
    int writes = 0;
    try {
      await e.patch(
        k,
        '故障',
        patch,
        checkpoint: (i) {
          writes = i;
          if (i == 250) throw StateError('injected');
        },
      );
    } on StateError catch (error) {
      if (error.message != 'injected') rethrow;
    }
    require(
      writes == 250 &&
          jsonEncode(old) == jsonEncode(await h.snapshot()) &&
          h.commands.length == n &&
          await h.revision() == r,
      'rollback',
    );
    await e.patch(k, '500 项改色', patch);
    await observed(1);
    require(
      h.commands.length == n + 1 &&
          h.commands.last.changes.length == 500 &&
          await h.revision() == r + 1,
      'command',
    );
    await h.undo();
    await observed(2);
    require(await h.revision() == r + 2, 'undo');
    await h.redo();
    await observed(3);
    require(await h.revision() == r + 3, 'redo');
    await sub.cancel();
    require(events.join(',') == '0,500,0,500', 'partial reads $events');
    expected.writeAsStringSync(jsonEncode(await h.snapshot()), flush: true);
    stdout.writeln(
      'M6 250/500 failed unchanged. Revisions $r -> ${r + 3}, stream $events. Force exit.',
    );
    exit(73);
  }
  try {
    require(
      jsonEncode(await h.snapshot()) == expected.readAsStringSync(),
      'restart mismatch',
    );
    require(
      (await e.marks(k)).where((m) => m.style['color'] == 0xff017660).length ==
          500,
      '500 restored',
    );
    require(
      (await e.pending().first).length == 1 && !h.canUndo,
      'pending restored, session only',
    );
    require(
      (await db.customSelect('pragma foreign_key_check').get()).isEmpty,
      'foreign keys',
    );
    stdout.writeln(
      'M6 exact snapshot, 500 edited rows and one pending recovered. revision ${await h.revision()}',
    );
  } finally {
    await db.close();
  }
}
