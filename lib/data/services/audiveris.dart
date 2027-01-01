import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../domain/recognition.dart';
import 'note_parser.dart';
import 'process_tree.dart';

String fingerprint(Object value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();
Future<String> digest(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();

class EnginePaths {
  const EnginePaths(this.home, this.jdk, this.python, {this.bundled = false});
  final String home, jdk, python;
  final bool bundled;

  // Resolve each launch from the executable. A moved installation must not
  // reuse an absolute path stored by a previous or developer installation.
  factory EnginePaths.defaults({String? executable}) {
    final root = p.dirname(executable ?? Platform.resolvedExecutable);
    final runtime = p.join(root, 'runtime');
    if (File(p.join(root, 'DuoScore.runtime.json')).existsSync() ||
        Directory(p.join(runtime, 'audiveris')).existsSync()) {
      return EnginePaths(
        p.join(runtime, 'audiveris'),
        p.join(runtime, 'jdk'),
        p.join(runtime, 'python', 'python.exe'),
        bundled: true,
      );
    }
    return EnginePaths(
      Platform.environment['AUDIVERIS_HOME'] ??
          const String.fromEnvironment('AUDIVERIS_HOME'),
      Platform.environment['JAVA_HOME'] ??
          const String.fromEnvironment('JAVA_HOME'),
      Platform.environment['DUOSCORE_PYTHON'] ??
          const String.fromEnvironment(
            'DUOSCORE_PYTHON',
            defaultValue: 'python.exe',
          ),
    );
  }
  Json toJson() => {'home': home, 'jdk': jdk, 'python': python};
  factory EnginePaths.fromJson(Json j) =>
      EnginePaths(j['home'], j['jdk'], j['python']);
}

typedef CacheReader = Future<String?> Function(String key);

abstract interface class PageEngine {
  Future<String> initialize(StopToken token);
  Future<Json> recognize({
    required String source,
    required String sha,
    required int page,
    required Directory folder,
    required RecognitionOptions options,
    required StopToken token,
    required void Function(String) progress,
    required CacheReader cached,
  });
}

// For the supported Audiveris 5.11 distribution, verify each requested
// resource independently of the template label returned by the engine.
Future<Map<String, String>> missingTemplates(File jar) async {
  const resources = {
    'Bravura': 'res/Bravura.otf',
    'Leland': 'res/Leland.otf',
    'Primus': 'res/Primus.ttf',
  };
  final input = InputFileStream(jar.path);
  try {
    final files = {
      for (final entry in ZipDirectory().headers(input, files: false))
        if (entry.uncompressedSize > 0) entry.filename,
    };
    return {
      for (final e in resources.entries)
        if (!files.contains(e.value)) e.key: e.value,
    };
  } catch (_) {
    throw const RecognitionFailure('setup', '无法读取 audiveris.jar，请检查安装文件');
  } finally {
    await input.close();
  }
}

class Audiveris implements PageEngine {
  Audiveris(this.paths, this.assets, this.work, {this.onStart});
  final EnginePaths paths;
  final Directory assets, work;
  final void Function(String, int)? onStart;
  late String identity;
  late Map<String, String> _missing;
  String get _java => p.join(paths.jdk, 'bin', 'java.exe');
  String get _cp => [
    p.join(work.absolute.path, 'classes'),
    p.join(paths.home, 'app', '*'),
  ].join(';');
  String get _script => p.join(assets.absolute.path, 'prepare_page.py');

  @override
  Future<String> initialize(StopToken token) async {
    final jar = File(p.join(paths.home, 'app', 'audiveris.jar'));
    final adapter = File(p.join(assets.absolute.path, 'DuoExtract.java'));
    final compiler = p.join(paths.jdk, 'bin', 'javac.exe');
    final release = File(p.join(paths.jdk, 'release'));
    for (final path in [
      jar.path,
      compiler,
      _java,
      release.path,
      _script,
      adapter.path,
      if (paths.bundled) paths.python,
    ]) {
      if (!await File(path).exists()) {
        throw RecognitionFailure(
          'missing',
          paths.bundled
              ? '内置引擎文件缺失，请重新完整解压 DuoScore。缺少 $path'
              : '缺少引擎或运行环境文件 $path',
        );
      }
    }
    _missing = await missingTemplates(jar);
    final manifest = {
      'audiveris': await digest(jar),
      'jdk': await digest(release),
      'adapter': await digest(adapter),
      'renderer': await digest(File(_script)),
      'parser': 5,
    };
    identity = fingerprint(manifest);
    await work.create(recursive: true);
    await File(p.join(work.path, 'engine.json'))
        .writeAsString(jsonEncode(manifest));
    final classes = p.join(work.absolute.path, 'classes');
    final stamp = File(p.join(work.path, 'compiled.txt'));
    if (!await stamp.exists() ||
        await stamp.readAsString() != identity ||
        !await File(p.join(classes, 'DuoExtract.class')).exists()) {
      await runChild(
        compiler,
        ['-encoding', 'UTF-8', '-cp', _cp, '-d', classes, adapter.path],
        work,
        'javac',
        token,
        const Duration(seconds: 45),
      );
      await stamp.writeAsString(identity);
    }
    return identity;
  }

  @override
  Future<Json> recognize({
    required String source,
    required String sha,
    required int page,
    required Directory folder,
    required RecognitionOptions options,
    required StopToken token,
    required void Function(String) progress,
    required CacheReader cached,
  }) async {
    final watch = Stopwatch()..start();
    await folder.create(recursive: true);
    progress('渲染页面');
    await runChild(
      paths.python,
      ['-I', _script, File(source).absolute.path, '$page', '${options.dpi}'],
      folder,
      'prepare',
      token,
      const Duration(seconds: 60),
    );
    final meta = jsonDecode(
      await File(p.join(folder.path, 'page.json')).readAsString(),
    ) as Json;
    meta['sha256'] = sha;
    final input = File(p.join(folder.path, 'input.png'));
    if (meta['page'] != page || await digest(input) != meta['image']) {
      throw const RecognitionFailure('output', '渲染文件不完整');
    }
    final base = fingerprint([
      sha,
      page,
      options.dpi,
      identity,
      meta['image'],
      meta['renderer'],
      meta['origin'],
      meta['rotation'],
    ]);
    final entries = <String, String>{};
    final boxes = <String, List<List<double>>>{};
    final keys = <String>[];
    final result = await selectTemplate(meta, options, token, (face) async {
      final resource = _missing[face];
      if (resource != null) {
        throw RecognitionFailure(
          'template',
          '$face 缺少 audiveris.jar 中的 $resource，请修复 Audiveris 安装',
        );
      }
      final key = fingerprint([base, face]);
      keys.add(key);
      final previous = await cached(key);
      token.check();
      if (previous != null) {
        try {
          final saved = parseNotes(
            previous,
            meta,
            hit: true,
            clefBoxes: boxes[face] = [],
          );
          if (saved.effective == face) return saved;
        } on RecognitionFailure {
          // Re-run a corrupt candidate without touching any published batch.
        }
      }
      final out = await Directory(p.join(folder.absolute.path, face)).create();
      final sheet = await input.copy(p.join(out.path, 'sheet.png'));
      final args = [
        '-Xmx1500m',
        '-XX:ActiveProcessorCount=4',
        if (isolatedWindows) '-Dsun.font.layout.ffm=false',
        '--enable-native-access=ALL-UNNAMED',
        '--add-exports=java.desktop/sun.awt.image=ALL-UNNAMED',
        if (isolatedWindows) '--add-opens=java.desktop/java.awt=ALL-UNNAMED',
        '-Dfile.encoding=UTF-8',
        '-cp',
        _cp,
        isolatedWindows ? r'DuoExtract$IsolatedBatch' : 'Audiveris',
        '-batch',
        '-transcribe',
        '-export',
        '-run',
        'DuoExtract',
        '-constant',
        'org.audiveris.omr.ui.symbol.MusicFont.defaultMusicFamily=$face',
        '-output',
        out.path,
        '--',
        sheet.path,
      ];
      await File(p.join(out.path, 'command.json'))
          .writeAsString(jsonEncode([_java, ...args]));
      await runChild(
        _java,
        args,
        out,
        'engine',
        token,
        Duration(seconds: options.timeout),
        started: (pid) => onStart?.call(face, pid),
      );
      token.check();
      final tsv = File('${sheet.path}.tsv');
      if (!await tsv.exists()) {
        throw const RecognitionFailure('output', '缺少符头结果文件');
      }
      try {
        final text = await tsv.readAsString();
        final trial = parseNotes(text, meta, clefBoxes: boxes[face] = []);
        if (trial.effective == face) entries[key] = text;
        return trial;
      } on FileSystemException {
        throw const RecognitionFailure('output', '结果文件无法读取');
      }
    }, progress: progress);
    token.check();
    result.addAll({
      'clefBoxes': boxes[result['selected']] ?? [],
      'candidateKeys': keys,
      'early': options.early,
      'meta': meta,
      'identity': identity,
      'seconds': watch.elapsedMilliseconds / 1000,
      'decisionKey': fingerprint([
        base,
        options.effective(page),
        meta['fonts'],
        options.early,
        'p0-v1',
      ]),
    });
    await File(p.join(folder.path, 'result.json'))
        .writeAsString(jsonEncode(result));
    return {
      ...result,
      'cache': entries,
      'foreground': await File(p.join(folder.path, 'ink.bin')).readAsBytes(),
    };
  }
}
