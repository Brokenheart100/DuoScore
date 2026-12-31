import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/services/project_package.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

Future<void> main(List<String> args) async {
  final stage = args[1];
  final root = Directory('${args.last}/$stage').absolute
    ..createSync(recursive: true);
  final file = File('${root.path}/work.sqlite');
  if (file.existsSync() == (args.first == 'crash')) {
    throw StateError('wrong folder');
  }
  final db = WorkspaceDatabase.file(file);
  const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
  final library = LocalLibrary(
    db,
    root,
    (_) async => [const PageGeometry(box, box, 0)],
  );
  final path = '${root.path}/saved.duoscore';
  final store = RecognitionStore(db);
  if (args.first == 'crash') {
    final score = await library.importPdf('test/fixtures/p0/B-1.pdf');
    await library.archives.save(score.id, path);
    await store.configure(score.id, const RecognitionOptions(mode: 'Leland'));
    await library.archives.save(
      score.id,
      path,
      hook: (point) async {
        if (point == 'snapshot') {
          await store.configure(
            score.id,
            const RecognitionOptions(mode: 'Primus'),
          );
        }
        if (point == stage) exit(73);
      },
    );
    throw StateError('did not terminate');
  }
  final score = await library.reopen((await library.recent().first).single.id);
  final saved = await ProjectPackage.read(path);
  final row = await db.byId(score.id).getSingle();
  final revision = stage == 'beforeReplace' ? 0 : 1;
  if (saved.package.revision != revision ||
      row.archivedRevision != revision ||
      row.revision != 2 ||
      (await store.options(score.id)).mode != 'Primus') {
    throw StateError('Invalid recovery');
  }
  await db.close();
  final blank = root.createTempSync('empty');
  final clean = WorkspaceDatabase.file(File('${blank.path}/restored.sqlite'));
  final fresh = LocalLibrary(clean, blank, library.inspect);
  final other = await fresh.archives.open(path);
  final options = await RecognitionStore(clean).options(other!);
  if (options.mode != (revision == 0 ? 'auto' : 'Leland')) {
    throw StateError('Invalid file');
  }
  stdout.writeln(
    '$stage file=$revision (${options.mode}) local=${row.revision} (Primus) archived=${row.archivedRevision} dirty=true',
  );
  await clean.close();
}
