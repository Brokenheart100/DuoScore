import 'package:duoscore/data/services/note_parser.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const header = '$columns clefId keyId tieFrom clefX visualClef visualX onset';
  String row(int id, int staff, int x) {
    final g = staff == 1;
    return [
      id,
      1,
      staff,
      1,
      1,
      id,
      x - 5,
      g ? 46 : 146,
      10,
      8,
      g ? 'B' : 'D',
      g ? 4 : 3,
      0,
      'NOTEHEAD_BLACK',
      .9,
      0,
      10,
      1,
      1,
      id,
      g ? 'G_CLEF' : 'F_CLEF',
      0,
      '',
      '',
      staff,
      '',
      '',
      10,
      '',
      '',
      '',
    ].join('\t');
  }

  final text = [
    'Bravura\t1',
    header.replaceAll(' ', '\t'),
    'CLEF\t10\t14\t26\t73',
    'CLEF\t10\t130\t24\t35',
    for (final i in [1, 2, 3, 4]) row(i, 2, i * 50),
    row(5, 1, 60),
    'END\t5',
  ].join('\n');
  final boxes = <List<double>>[];
  final meta = <String, dynamic>{
    'scale': 1,
    'rotation': 0,
    'origin': [0, 0],
    'page': 1,
    'pixels': [300, 220],
    'outlineGroups': [
      [
        [10, 14, 26, 73],
        [80, 125, 19, 55],
        [240, 125, 19, 55],
      ],
      [
        [10, 130, 24, 35],
        [160, 133, 18, 26],
      ],
      // An unlabelled symbol and an off-staff copy cannot affect pitch.
      [
        [40, 120, 19, 55],
        [180, 125, 19, 55],
      ],
      [
        [10, 14, 26, 73],
        [180, 75, 19, 55],
      ],
    ],
  };
  test(
    'same-page outlines switch staves locally and include terminal signs',
    () {
      final result = parseNotes(text, meta, clefBoxes: boxes, hit: true);
      final notes = scoreMusic(result.notes.map(Head.new), []);
      expect(notes.where((n) => n.head.staff == 2).map((n) => n.clef), [
        'F',
        'G',
        'G',
        'F',
      ]);
      expect(notes.where((n) => n.head.staff == 1).single.clef, 'G');
      expect(boxes, hasLength(5));
      expect(boxes.where((b) => b.first == 240), hasLength(1));
      expect(result.notes[1]['pdfClefSource'], 'outline');
      expect(result.notes[1]['clef'], 'F_CLEF');
    },
  );
  test('agreement on a switch flags only its first note and corrects both', () {
    final parsed = parseNotes(text, meta);
    for (final n in parsed.notes.where((n) => n['staff'] == 2)) {
      n['visualClef'] = n['pdfClef'];
      n['visualX'] = n['pdfClefX'];
    }
    final notes = scoreMusic(
      parsed.notes.map(Head.new),
      [],
    ).where((n) => n.head.staff == 2).toList();
    expect(notes.map((n) => n.pitch.toString()), ['D3', 'B4', 'B4', 'D3']);
    expect(notes.map((n) => n.issues.contains(Problem.clefConflict)), [
      false,
      true,
      false,
      false,
    ]);
  });
  test('a rotated or legacy page never inherits another page’s shapes', () {
    for (final data in [
      {...meta, 'rotation': 90},
      {...meta}..remove('outlineGroups'),
    ]) {
      final parsed = parseNotes(text, data);
      expect(parsed.notes.every((n) => n['pdfClef'] == null), isTrue);
    }
  });
}
