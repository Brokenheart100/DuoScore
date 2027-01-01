import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/engines/collision/occupancy.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/engines/layout/adaptive.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:duoscore/ui/features/editor/painters/mark_painter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/annotation_fixture.dart';

Future<void> draw(String path, List<Mark> marks) async {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  MarkPainter(
    const PlaneTransform.view(4, Pt(0, 0)),
    marks,
    Palette.staff,
    null,
    null,
    null,
  ).paint(canvas, const ui.Size(2400, 3200));
  final pic = rec.endRecording();
  final im = await pic.toImage(2400, 3200);
  pic.dispose();
  final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
  File('$path.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  im.dispose();
}

void main() {
  const report = String.fromEnvironment(
    'P5_REPORT',
    defaultValue: 'artifacts/verification/P5',
  );
  const baseline = String.fromEnvironment(
    'P4_REPORT',
    defaultValue: 'artifacts/verification/P4',
  );
  const rules = LayoutOptions();
  for (final sample in [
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
    test('M3 $sample reference and actual', () async {
      final path = '$report/real/$sample';
      final data = jsonDecode(File('$path/result.json').readAsStringSync());
      final meta = data['meta'];
      final mask = Occupancy(
        Uint8List.fromList(
          zlib.decode(File('$path/ink.bin').readAsBytesSync()),
        ),
        meta['pixels'][0],
        meta['pixels'][1],
        meta['scale'],
        meta['scale'],
      );
      for (final real in [false, true]) {
        final input = real
            ? (data['notes'] as List).cast<Json>()
            : reference('.', sample);
        final notes = scoreMusic(input.map(Head.new), []);
        final base = layoutNotes(notes, 600, 800);
        if (!real) {
          final frozen = jsonDecode(
            File('$baseline/baseline/$sample.json').readAsStringSync(),
          );
          expect(jsonDecode(jsonEncode(base)), frozen['marks']);
        }
        final trace = <Json>[];
        List<Mark> run([List<Json>? log]) => adaptLayout(
          marks: base,
          notes: notes,
          ink: mask,
          width: 600,
          height: 800,
          options: rules,
          trace: log,
        );
        final marks = run(trace);
        expect(marks.length, input.length);
        for (int i = 0; i < 2; i++) {
          final next = <Json>[];
          expect(jsonEncode(run(next)), jsonEncode(marks));
          expect(next, trace);
        }
        for (final m in marks.where((m) => m.conflict == null)) {
          expect(
            hitTestMarks(marks, m.center)?.id,
            m.id,
            reason: '$sample ${m.id}',
          );
        }
        final dest = '$path/${real ? "engine" : "reference"}';
        File('$dest.json').writeAsStringSync(
          jsonEncode({
            'rules': rules,
            'marks': marks,
            'base': base,
            'trace': trace,
          }),
        );
        await draw(dest, marks);
        if (!real) await draw('$path/p4', base);
      }
    });
  }
}
