import 'dart:io';

import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/recognition.dart';

Future<void> main(List<String> args) => exerciseMatrix(args, stdout.writeln);

Future<void> exerciseMatrix(
  List<String> args,
  void Function(String) report,
) async {
  final out = Directory(args.single);
  final engine = Audiveris(
    EnginePaths.defaults(),
    Directory('assets/omr'),
    Directory('${out.path}/runtime'),
  );
  await engine.initialize(StopToken());
  final tasks = <({String key, int page, String mode, String run})>[];
  void add(
    String key, {
    String mode = 'auto',
    String run = 'auto1',
    int page = 1,
  }) {
    tasks.add((key: key, mode: mode, run: run, page: page));
  }

  for (final k in [
    'A1-1',
    'A1-2',
    'A2-1',
    'A2-2',
    'B-1',
    'B-2',
    'B-3',
    'C-1',
    'C-2',
  ]) {
    add(k);
  }
  for (final f in [...families, 'auto1', 'auto2', 'auto3']) {
    for (final i in [1, 2, 3]) {
      for (final v in ['1', '2', 'scan']) {
        add('H$i-$v', run: f, mode: families.contains(f) ? f : 'auto');
      }
    }
  }
  for (int i = 1; i <= 3; i++) {
    add('mixed-book', page: i);
  }
  for (final k in ['mixed-page', 'text-only', 'empty', 'outline']) {
    add(k);
  }
  add('empty', page: 2);
  int current = 0;
  Future<void> worker() async {
    while (current < tasks.length) {
      final t = tasks[current++];
      final label = t.page == 1 ? t.key : '${t.key}_${t.page}';
      final folder = Directory('${out.path}/${t.run}/$label');
      if (await File('${folder.path}/result.json').exists()) {
        throw StateError('Use a fresh output folder');
      }
      final file = File('test/fixtures/p0/${t.key}.pdf');
      final result = await engine.recognize(
        source: file.path,
        sha: await digest(file),
        page: t.page,
        folder: folder,
        options: RecognitionOptions(mode: t.mode),
        token: StopToken(),
        progress: (_) {},
        cached: (_) async => null,
      );
      report(
        '${t.run} $label ${result["status"]} ${result["selected"]} ${result["notes"].length} ${result["seconds"]}s',
      );
      if (result['status'] == 'failed') report(result['trials'].toString());
    }
  }

  await Future.wait(List.generate(4, (_) => worker()));
}
