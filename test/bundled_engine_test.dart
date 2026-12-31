import 'dart:io';

import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  setUp(() {
    root = Directory.systemTemp.createTempSync('内置引擎 test ');
  });
  tearDown(() => root.deleteSync(recursive: true));

  EnginePaths resolve() =>
      EnginePaths.defaults(executable: p.join(root.path, 'duoscore.exe'));

  test('loose development builds keep external settings', () {
    expect(resolve().bundled, isFalse);
    expect(resolve().toJson(), EnginePaths.defaults().toJson());
  });

  test('bundled paths follow the exe after moving into a Chinese path', () {
    Directory(p.join(root.path, 'runtime', 'audiveris'))
        .createSync(recursive: true);
    final initial = resolve();
    expect(initial.bundled, isTrue);
    root = root.renameSync('${root.path} 已移动');
    final paths = resolve();
    expect(paths.bundled, isTrue);
    expect(paths.home, p.join(root.path, 'runtime', 'audiveris'));
    expect(paths.jdk, p.join(root.path, 'runtime', 'jdk'));
    expect(paths.python, p.join(root.path, 'runtime', 'python', 'python.exe'));
    expect(paths.home, isNot(initial.home));
  });

  test(
    'incomplete ZIP fails explicitly instead of using the host JDK',
    () async {
      File(p.join(root.path, 'DuoScore.runtime.json')).writeAsStringSync('{}');
      final paths = resolve();
      expect(paths.bundled, isTrue);
      await expectLater(
        Audiveris(paths, root, root).initialize(StopToken()),
        throwsA(
          isA<RecognitionFailure>().having(
            (e) => e.toString(),
            'recovery hint',
            allOf(contains('完整解压'), contains('audiveris.jar')),
          ),
        ),
      );
    },
  );
}
