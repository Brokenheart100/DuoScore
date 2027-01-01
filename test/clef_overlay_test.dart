import 'dart:ui';

import 'package:duoscore/data/services/note_parser.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/ui/features/recognition/heads_overlay.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cached TSV retains a courtesy clef beyond the last head', () {
    final header =
        '$columns clefId keyId tieFrom clefX visualClef visualX onset';
    final row = [
      1,
      1,
      1,
      1,
      1,
      1,
      100,
      50,
      10,
      8,
      'D',
      3,
      0,
      'NOTEHEAD_BLACK',
      .9,
      0,
      12,
      1,
      1,
      2,
      'F_CLEF',
      0,
      '',
      '',
      3,
      '',
      '',
      4,
      'F',
      4,
      0,
    ];
    final text = [
      'Bravura\t1',
      header.replaceAll(' ', '\t'),
      row.join('\t'),
      'CLEF\t4\t28\t30\t40',
      'CLEF\t160\t26\t20\t44',
      'END\t1',
    ].join('\n');
    final boxes = <List<double>>[];
    final meta = <String, dynamic>{
      'scale': 2,
      'origin': [0, 0],
      'page': 1,
      'pixels': [200, 100],
    };
    final result = parseNotes(text, meta, hit: true, clefBoxes: boxes);
    expect(result.notes, hasLength(1));
    expect(boxes, [
      [2, 14, 15, 20],
      [80, 13, 10, 22],
    ]);
    expect(
      () => parseNotes(text.replaceFirst('160', '190'), meta),
      throwsA(isA<RecognitionFailure>()),
    );
  });

  test('legacy repeated references, two staves and terminal PDF clef', () {
    final details = <String, dynamic>{
      'meta': {
        'scale': 4,
        'clefs': [
          ['F', 10, 44],
          ['G', 130, 56],
        ],
      },
    };
    final heads = <Json>[
      for (final y in [50, 50, 120])
        {
          'system': 1,
          'staff': y == 50 ? 1 : 2,
          'visualClef': 'F',
          'visualX': 10,
          'y': y,
          'line': 0,
          'spacing': 24,
        },
    ];
    final boxes = clefBounds(details, heads);
    expect(boxes, hasLength(3));
    expect(boxes.where((r) => r.left == 130), hasLength(1));
    details['clefBoxes'] = [
      [10, 36, 17, 22],
      [10, 106, 17, 22],
      [130, 32, 14, 37],
    ];
    expect(clefBounds(details, heads), hasLength(3));
    expect(clefBounds({}, []), isEmpty);
  });

  test(
    'purple clef outline follows the transformed page and stays hollow',
    () async {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      final painter = RecognitionBoxes(
        const PlaneTransform.view(2, Pt(10, 8)),
        const [],
        const [Rect.fromLTWH(10, 10, 12, 24)],
      );
      painter.paint(canvas, const Size(100, 100));
      final picture = recorder.endRecording();
      final image = await picture.toImage(100, 100);
      final data = (await image.toByteData())!;
      expect(data.getUint32((40 * 100 + 28) * 4), 0x783ac5ff);
      expect(data.getUint32((40 * 100 + 42) * 4), 0);
      expect(data.getUint32((40 * 100 + 10) * 4), 0);
      image.dispose();
      picture.dispose();
    },
  );
}
