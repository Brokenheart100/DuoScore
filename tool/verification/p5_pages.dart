import 'dart:io';

import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/recognition.dart';

Future<void> main(List<String> args) async {
  final out = Directory(args.single).absolute;
  final engine = Audiveris(
    EnginePaths.defaults(),
    Directory('assets/omr'),
    Directory('${out.path}/runtime'),
  );
  await engine.initialize(StopToken());
  final samples = [
    'A1-1',
    'A1-2',
    'A2-1',
    'A2-2',
    'B-1',
    'B-2',
    'B-3',
    'C-1',
    'C-2',
  ];
  for (int start = 0; start < samples.length; start += 3) {
    await Future.wait(
      samples.skip(start).take(3).map((name) async {
        final file = File('test/fixtures/p0/$name.pdf');
        final folder = Directory('${out.path}/$name');
        if (await folder.exists()) throw StateError('Fresh directory required');
        final r = await engine.recognize(
          source: file.path,
          sha: await digest(file),
          page: 1,
          folder: folder,
          options: const RecognitionOptions(),
          token: StopToken(),
          progress: (_) {},
          cached: (_) async => null,
        );
        stdout.writeln(
          '$name ${r["status"]} ${r["selected"]} ${r["notes"].length} ${r["trials"].length} calls',
        );
        if (!['ok', 'review'].contains(r['status'])) {
          throw StateError('${r["trials"]}');
        }
      }),
    );
  }
}
