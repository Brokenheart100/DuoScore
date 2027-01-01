import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:duoscore/domain/engines/collision/occupancy.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/engines/layout/adaptive.dart';
import 'package:duoscore/domain/models/layout.dart';

import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';

// Re-run with a fresh output directory to exercise Java and both PDF paths.
Future<void> main(List<String> args) async {
  final dir = Directory(args.single).absolute;
  final paths = EnginePaths.defaults();
  final engine = Audiveris(
    paths,
    Directory('assets/omr'),
    Directory('${dir.path}/engine'),
  );
  await engine.initialize(StopToken());
  const root = 'test/fixtures/p0';
  final scan = File('${dir.path}/scan.pdf');
  final prep = await Process.run(paths.python, [
    '-I',
    '-c',
    '''
import pymupdf as pdf, sys
src = pdf.open(sys.argv[1])
dst = pdf.open()
page = dst.new_page(width=600, height=800)
page.insert_image(page.rect, pixmap=src[0].get_pixmap(matrix=pdf.Matrix(4,4), colorspace=pdf.csGRAY))
dst.save(sys.argv[2], deflate=True)
''',
    '$root/B-1.pdf',
    scan.path,
  ]);
  if (prep.exitCode != 0) throw StateError(prep.stderr);
  for (final name in ['B-1', 'B-2', 'B-3', 'scan']) {
    final raster = name == 'scan';
    final sample = raster ? 'B-1' : name;
    final pdf = raster ? scan : File('$root/$sample.pdf');
    final folder = Directory('${dir.path}/$name');
    final result = await engine.recognize(
      source: pdf.path,
      sha: await digest(pdf),
      page: 1,
      folder: folder,
      options: RecognitionOptions(mode: name == 'B-2' ? 'Leland' : 'Bravura'),
      token: StopToken(),
      progress: (_) {},
      cached: (_) async => null,
    );
    final boxes = result['clefBoxes'] as List;
    if (boxes.length != 16) throw StateError('$name expected 16 clefs');
    for (final top in [65, 250, 435, 620]) {
      for (final (x, y) in [(47, 12), (47, 95), (333, 99), (455, 94)]) {
        final inside = boxes.where(
          (b) =>
              x >= b[0] &&
              x <= b[0] + b[2] &&
              top + y >= b[1] &&
              top + y <= b[1] + b[3],
        );
        if (inside.length != 1) {
          throw StateError('$name clef at $x, ${top + y}');
        }
      }
    }
    final raw = (result['notes'] as List).cast<Json>();
    if (raster && raw.any((n) => n['pdfClef'] != null)) {
      throw StateError('Unexpected PDF glyph');
    }
    final notes = scoreMusic(raw.map(Head.new), []);
    final reference =
        (jsonDecode(File('$root/$sample.json').readAsStringSync())['notes']
                as List)
            .cast<Json>();
    int found = 0, correct = 0, changed = 0;
    final seen = <int>{};
    for (final item in reference) {
      final matches = notes.where(
        (n) =>
            n.head.staff == item['staff'] &&
            (n.head.x - item['x']).abs() < 2 &&
            (n.head.data['y'] - item['y']).abs() < 2,
      );
      if (matches.isEmpty) continue;
      final n = matches.first;
      found++;
      if (n.clef == item['clef'] && n.pitch.toString() == item['pitch']) {
        correct++;
        if (item['tag'] == 'clef') {
          changed++;
          seen.add(n.head.staff!);
        }
      } else {
        stdout.writeln(
          '$name mismatch staff ${item["staff"]} x=${item["x"]} expected ${item["pitch"]}, got ${n.pitch} ${n.clef}',
        );
      }
    }
    stdout.writeln(
      '$name matched=$found correct=$correct afterChange=$changed staves=$seen',
    );
    if (changed != 16 ||
        seen.length != 4 ||
        correct != reference.length ||
        raw.length != reference.length) {
      throw StateError('$name regression');
    }
    final mask = Uint8List.fromList(zlib.decode(result['foreground']));
    final marks = adaptLayout(
      marks: layoutNotes(notes, 600, 800),
      notes: notes,
      ink: Occupancy(mask, 2400, 3200, 4, 4),
      width: 600,
      height: 800,
      options: const LayoutOptions(),
    );
    int pairs = 0;
    for (final a in marks) {
      for (final b in marks) {
        if (a.staff != b.staff ||
            a.anchor.y >= b.anchor.y ||
            (a.anchor.x - b.anchor.x).abs() > 1) {
          continue;
        }
        if (a.conflict != null ||
            b.conflict != null ||
            a.bounds.bottom >= b.bounds.top) {
          throw StateError(
            '$name column ${a.id} ${b.id} ${a.conflict} ${b.conflict}',
          );
        }
        pairs++;
      }
    }
    stdout.writeln(
      '$name ordered pairs=$pairs, pending=${marks.where((m) => m.conflict != null).length}',
    );
    if (pairs < 104) throw StateError('Missing chords or voices');
  }
}
