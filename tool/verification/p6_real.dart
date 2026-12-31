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

/// Re-detect one fixed 600 x 800 pt page with a different raster scale.
/// Preserve every decision and the resulting database for inspection.
Future<void> main(List<String> args) async {
  final root = Directory(args.single).absolute;
  if (root.existsSync()) throw StateError('Use a fresh output directory');
  root.createSync(recursive: true);
  final db = WorkspaceDatabase.file(File('${root.path}/work.sqlite'));
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  final lib = LocalLibrary(
    db,
    root,
    (_) async => [const PageGeometry(box, box, 0)],
  );
  final score = await lib.importPdf('test/fixtures/p0/B-1.pdf');
  final store = RecognitionStore(db);
  int calls = 0;
  final queue = RecognitionQueue(
    store,
    root,
    (paths, work) => Audiveris(
      paths,
      Directory('assets/omr'),
      work,
      onStart: (_, _) => calls++,
    ),
  );
  final editor = Editor(db, score.id);
  try {
    final paths = EnginePaths.defaults();
    await queue.run(score, [1], const RecognitionOptions(), paths);
    final first = (await store.statuses(score.id).first).single;
    final k = (workspace: score.id, page: 1, job: first.active!);
    final marks = await editor.marks(k);
    final changes = <String, Json>{
      for (final (i, m) in marks.indexed)
        m.id: {'color': 0xff000000 + i, 'hand': i.isEven ? 'left' : 'right'},
    };
    await editor.patch(k, '逐符头改色', changes);
    await queue.run(
      score,
      [1],
      const RecognitionOptions(dpi: 320, mode: 'Bravura'),
      paths,
    );
    final next = (await store.statuses(score.id).first).single;
    final preview = await editor.preview(1, next.pending!);
    if (calls != 2 ||
        preview.edits.length != marks.length ||
        preview.bound == 0) {
      throw StateError('Missing real detections');
    }
    await editor.confirm(preview);
    final newMarks = await editor.marks(preview.next);
    final pending = await editor.pending().first;
    final saved = {
      for (final row in pending)
        jsonDecode(row.payload)['old']['uid']: jsonDecode(row.payload)['patch'],
    };
    for (final m in marks) {
      final fresh = newMarks.where((a) => a.stableId == m.id).firstOrNull;
      final expected = changes[m.id]!;
      if (fresh == null) {
        if (jsonEncode(saved[m.id]) != jsonEncode(expected)) {
          throw StateError('Missing ${m.id}');
        }
      } else if (fresh.style['color'] != expected['color'] ||
          fresh.hand != expected['hand'] ||
          saved.containsKey(m.id)) {
        throw StateError('Wrong payload ${m.id}');
      }
    }
    File('${root.path}/decisions.json').writeAsStringSync(
      jsonEncode({
        'old': marks,
        'new': newMarks,
        'candidates': preview.plan.matched,
        'pending': saved,
        'reasons': preview.plan.unresolved,
      }),
    );
    stdout.writeln(
      'Real B-1 288 -> 320 dpi, $calls calls. ${marks.length} -> ${newMarks.length} marks. ${marks.length - pending.length} transferred, ${pending.length} pending, lost 0.',
    );
  } finally {
    await queue.close();
    await db.close();
  }
}
