import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

/// Launch twice in a fresh test directory. Pass "crash", then "recover".
Future<void> main(List<String> args) async {
  final crash = args.first == 'crash';
  if (!crash && args.first != 'recover') {
    throw ArgumentError('Expected crash or recover');
  }
  final root = Directory(args[1]);
  final file = File('${root.path}/restart.sqlite');
  if (crash == await file.exists()) {
    throw StateError('Use a new directory on the first invocation');
  }
  await root.create(recursive: true);
  final db = WorkspaceDatabase.file(file);
  final store = RecognitionStore(
    db,
    beforeCheckpoint: (n) {
      if (crash && n == 2) {
        stdout.writeln('Page 2 inserted, force exit before checkpoint');
        exit(73);
      }
    },
  );
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  final library = LocalLibrary(
    db,
    root,
    (_) async => List.filled(3, const PageGeometry(box, box, 0)),
  );
  final score = crash
      ? await library.importPdf('test/fixtures/p0/mixed-book.pdf')
      : await library.reopen((await library.recent().first).single.id);
  await store.recover();
  final before = await store.statuses(score.id).first;
  final calls = <String>[];
  final queue = RecognitionQueue(
    store,
    root,
    (paths, work) => Audiveris(
      paths,
      Directory('assets/omr'),
      work,
      onStart: (face, pid) {
        calls.add(face);
        stdout.writeln('engine $face PID $pid');
      },
    ),
  );
  Future<void> verify(List<String> expected, List<int> counts) async {
    final rows = await store.statuses(score.id).first;
    if (rows.length != 3) throw StateError('Unexpected checkpoint count');
    for (final (i, page) in rows.indexed) {
      final length = (await store.heads(
        score.id,
        page.number,
        page.job,
      )).length;
      stdout.writeln(
        '${page.job} page=${page.number} state=${page.state} rows=$length',
      );
      if (expected[i] != page.state || length != counts[i]) {
        throw StateError('Checkpoint mismatch');
      }
    }
  }

  if (!crash) await verify(['ok', 'interrupted', 'interrupted'], [102, 0, 0]);
  await queue.run(
    score,
    [1, 2, 3],
    const RecognitionOptions(),
    EnginePaths.defaults(),
    resume: !crash,
  );
  if (crash) throw StateError('Did not reach crash point');
  await verify(['ok', 'ok', 'ok'], [102, 102, 102]);
  final after = await store.statuses(score.id).first;
  if (before.first.job != after.first.job ||
      calls.join(',') != 'Leland,Primus') {
    throw StateError('Unexpected retry');
  }
  if ((await db.customSelect('pragma foreign_key_check').get()).isNotEmpty) {
    throw StateError('Foreign key violation');
  }
  await queue.close();
  await db.close();
}
