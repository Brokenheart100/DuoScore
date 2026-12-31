import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/domain/recognition.dart';

import 'p8_long.dart' show geometry, require;

/// Populate each page only from a real result with the same book, rendering,
/// source and geometry. Never insert this playback data in the cold OMR run.
Future<void> main(List<String> args) async {
  final root = Directory(args.first).absolute;
  final dir = root.createTempSync('replay-');
  final manifest = jsonDecode(
    await File('test/fixtures/p8/G.json').readAsString(),
  );
  final pages = (manifest['pages'] as List).cast<Json>();
  final inputs = <String, File>{};
  for (final arg in args.skip(1)) {
    for (final f
        in Directory(arg)
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('result.json'))) {
      final data = jsonDecode(await f.readAsString());
      final meta = data['meta'];
      if (meta['sha256'] != manifest['sha256'] || data['status'] == 'failed') {
        continue;
      }
      final page = pages[meta['page'] - 1];
      inputs[page['render']] = f;
    }
  }
  require(
    inputs.length == pages.map((e) => e['render']).toSet().length,
    'Incomplete playback set (${inputs.length})',
  );
  final db = WorkspaceDatabase.file(File('${dir.path}/data.sqlite'));
  try {
    final lib = LocalLibrary(
      db,
      dir,
      (_) async => [for (final p in pages) geometry(p['size'])],
    );
    final score = await lib.importPdf('test/fixtures/p8/G.pdf');
    require(score.digest == manifest['sha256'], 'wrong book');
    final store = RecognitionStore(db);
    final sample = jsonDecode(await inputs.values.first.readAsString());
    const job = 'playback';
    await store.begin(
      score,
      job,
      List.generate(50, (i) => i + 1),
      const RecognitionOptions(),
      sample['identity'],
    );
    final map = <Json>[];
    for (final p in pages) {
      final f = inputs[p['render']]!;
      final data = jsonDecode(await f.readAsString());
      final meta = data['meta'];
      final n = p['number'];
      require(
        pages[meta['page'] - 1]['sha256'] == p['sha256'],
        'Source differs',
      );
      map.add({
        'page': n,
        'replayFrom': meta['page'],
        'sha256': p['sha256'],
        'render': p['render'],
        'count': data['notes'].length,
      });
      meta['page'] = n;
      data['cache'] = <String, String>{};
      data['foreground'] = await File('${f.parent.path}/ink.bin').readAsBytes();
      await store.claim(score.id, job, n);
      require(await store.commit(score, job, n, data, StopToken()), 'commit');
    }
    await store.finish(score.id, job, 'done');
    await lib.archives.save(
      score.id,
      '${root.path}/G.duoscore',
      overwrite: true,
    );
    await File('${root.path}/replay.json').writeAsString(jsonEncode(map));
    stdout.writeln(
      '${inputs.length} distinct real OMR pages, ${map.length} playback pages.',
    );
  } finally {
    await db.close();
  }
}
