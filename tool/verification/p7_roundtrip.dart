import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/layout_repository.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/pdf_export.dart';
import 'package:duoscore/data/services/project_package.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

/// A, B, C are single-page fixtures with a known 600 x 800 pt media box.
Future<void> main(List<String> args) async {
  final root = Directory(args.single).absolute..createSync(recursive: true);
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  Future<List<PageGeometry>> inspect(String _) async => [
    const PageGeometry(box, box, 0),
  ];
  final python = EnginePaths.defaults().python;
  final report = <String, Json>{};
  for (final sample in ['A1-1', 'B-1', 'C-1']) {
    final work = root.createTempSync('detect');
    final db = WorkspaceDatabase.file(File('${work.path}/workspace.sqlite'));
    final lib = LocalLibrary(db, work, inspect);
    final store = RecognitionStore(db);
    var calls = 0;
    final queue = RecognitionQueue(
      store,
      work,
      (p, d) =>
          Audiveris(p, Directory('assets/omr'), d, onStart: (_, _) => calls++),
    );
    final path = '${root.path}/$sample.duoscore';
    late final ProjectPackage original;
    late final String job;
    try {
      final score = await lib.importPdf('test/fixtures/p0/$sample.pdf');
      await queue.run(
        score,
        [1],
        const RecognitionOptions(),
        EnginePaths.defaults(),
      );
      final page = (await store.statuses(score.id).first).single;
      if (page.active == null || calls == 0) {
        throw StateError(page.failure ?? page.state);
      }
      job = page.active!;
      final k = (workspace: score.id, page: 1, job: job);
      final editor = Editor(db, score.id);
      final marks = await editor.marks(k);
      final mark = marks.firstWhere((m) => m.conflict == null);
      await editor.music(
        await MusicStore(db).open(k),
        MusicEdit.pitch(mark.id, 'G5'),
      );
      final layout = await LayoutRepository(editor.store)
          .reflow(score, k, LayoutScope.page, const LayoutOptions());
      if (layout.pages != 1 || layout.placed == 0) {
        throw StateError('Reflow failed');
      }
      stdout.writeln('Reflow $sample: $layout');
      await editor.patch(k, '标注位置与字形', {
        mark.id: {
          'x': mark.center.x + 1,
          'y': mark.center.y,
          'font': 'Georgia',
          'bold': true,
          'opacity': .75,
        },
      });
      await editor.preset(k, '打印', {'bold': true, 'font': 'Georgia'});
      original = await lib.archives.snapshot(score.id);
      await lib.archives.save(score.id, path);
    } finally {
      await queue.close();
      await db.close();
    }
    final blank = root.createTempSync('empty');
    final fresh = WorkspaceDatabase.file(File('${blank.path}/restored.sqlite'));
    final receiver = LocalLibrary(fresh, blank, inspect);
    try {
      final score = await receiver.reopen(
        (await receiver.archives.open(path))!,
      );
      final restored = await receiver.archives.snapshot(score.id);
      final differences = [
        for (final t in portableTables)
          if (jsonEncode(original.tables[t]) != jsonEncode(restored.tables[t]))
            t,
      ];
      if (differences.isNotEmpty ||
          jsonEncode(original.header) != jsonEncode(restored.header)) {
        throw StateError('$sample differs $differences');
      }
      final export = await ExportPlan.prepare(fresh, score);
      final preview = await export.render(
        python,
        script: File('assets/omr/export_pdf.py').absolute.path,
      );
      try {
        await preview.publish('${root.path}/$sample.pdf');
      } finally {
        await preview.close();
      }
      if (await digest(File('test/fixtures/p0/$sample.pdf')) != score.digest ||
          restored.tables['corrections']!.isEmpty ||
          export.count == 0) {
        throw StateError('Original or edits lost');
      }
      report[sample] = {
        'sha256': score.digest,
        'recognitionCalls': calls,
        'engineOnRestore': false,
        'tables': portableTables.length,
        'differences': differences,
        'exported': export.count,
        'warnings': export.warnings,
        'edits': restored.tables['corrections']!.length,
      };
      stdout.writeln('$sample ${report[sample]}');
    } finally {
      await fresh.close();
    }
  }
  await File('${root.path}/roundtrip.json')
      .writeAsString(const JsonEncoder.withIndent('  ').convert(report));
}
