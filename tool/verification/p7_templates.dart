import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/use_cases/edit_marks.dart';

Future<void> main(List<String> args) async {
  final root = Directory(args.last).absolute..createSync(recursive: true);
  final generate = args.first == 'generate';
  final work = root.createTempSync('run');
  final db = WorkspaceDatabase.file(File('${work.path}/work.sqlite'));
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  final lib = LocalLibrary(
    db,
    work,
    (_) async => List.filled(3, const PageGeometry(box, box, 0)),
  );
  final store = RecognitionStore(db);
  var calls = 0;
  final queue = RecognitionQueue(store, work, (paths, dir) {
    if (!generate) throw StateError('engine disabled');
    return Audiveris(
      paths,
      Directory('assets/omr'),
      dir,
      onStart: (_, _) => calls++,
    );
  });
  final target = '${root.path}/H.duoscore';
  final proof = File('${root.path}/decisions.json');
  try {
    final score = generate
        ? await lib.importPdf('test/fixtures/p0/mixed-book.pdf')
        : await lib.reopen((await lib.archives.open(target))!);
    if (generate) {
      await queue.run(
        score,
        [1, 2, 3],
        const RecognitionOptions(
          mode: 'Bravura',
          overrides: {2: 'Leland', 3: 'auto'},
        ),
        EnginePaths.defaults(),
      );
    }
    Future<String> decisions() async {
      final pages = await store.statuses(score.id).first;
      if (pages.length != 3 ||
          pages.any(
            (s) =>
                s.active == null ||
                s.selected != families[s.number - 1] ||
                s.reason == null,
          )) {
        throw StateError(pages.map((p) => p.failure ?? p.state).toString());
      }
      return jsonEncode({
        'settings': (await store.options(score.id)).toJson(),
        'pages': [
          for (final s in pages)
            {
              'page': s.number,
              'mode': s.mode,
              'selected': s.selected,
              'reason': s.reason,
              'notes': s.details['count'],
            },
        ],
      });
    }

    final value = await decisions();
    if (generate) {
      await lib.archives.save(score.id, target, overwrite: true);
      await proof.writeAsString(value);
    } else {
      final editor = Editor(db, score.id);
      final k = (
        workspace: score.id,
        page: 1,
        job: (await store.statuses(score.id).first).first.active!,
      );
      final before = await editor.marks(k);
      await editor.style(k, StyleScope.project, before, {'font': 'Georgia'});
      if ((await editor.marks(k)).first.style['font'] != 'Georgia' ||
          value != await proof.readAsString() ||
          value != await decisions() ||
          calls != 0) {
        throw StateError('template drift');
      }
    }
    stdout.writeln('$value, OMR calls=$calls');
  } finally {
    await queue.close();
    await db.close();
  }
}
