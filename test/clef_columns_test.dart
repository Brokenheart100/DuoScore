import 'dart:typed_data';

import 'package:duoscore/domain/engines/collision/occupancy.dart';
import 'package:duoscore/domain/engines/layout/adaptive.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

Head sign(int id, Map<String, dynamic> facts) => Head({
  ...fixtureHead(id, Pt(10.0 * id, 100), pitch: 'D3'),
  'clef': 'F_CLEF',
  'clefX': 1.0,
  'clefId': 'bass',
  'fifths': 0,
  ...facts,
});

void main() {
  test(
    'F G F G in one measure, missing readings, next system and other staff',
    () {
      final notes = scoreMusic(
        [
          sign(1, {}),
          sign(2, {
            'visualClef': 'G',
            'visualX': 17,
            'pdfClef': 'F',
            'pdfClefX': 1,
          }),
          sign(3, {'staff': 2}),
          sign(4, {'clef': null, 'clefX': null}),
          sign(5, {
            'visualClef': 'G',
            'visualX': 17,
            'pdfClef': 'F',
            'pdfClefX': 46,
          }),
          sign(6, {
            'clef': 'G_CLEF_SMALL',
            'clefX': 54,
            'pdfClef': 'F',
            'pdfClefX': 46,
          }),
          sign(7, {'system': 2}),
        ].reversed,
        [],
      );
      expect(notes.map((n) => n.clef), ['F', 'G', 'F', 'G', 'F', 'G', 'F']);
      expect(notes.map((n) => n.pitch.toString()), [
        'D3',
        'B4',
        'D3',
        'B4',
        'D3',
        'B4',
        'D3',
      ]);
      expect(notes[1].issues, contains(Problem.clefConflict));
    },
  );
  test('new clef reapplies key, then explicit accidental and manual pitch', () {
    final notes = scoreMusic(
      [
        for (int i = 1; i <= 4; i++)
          sign(i, {
            'line': 3,
            'fifths': 2,
            'visualClef': 'G',
            'visualX': 6,
            if (i == 2) 'accidental': 'NATURAL',
          }),
      ],
      [const MusicEdit.pitch('n4', 'C4')],
    );
    expect(notes.map((n) => n.pitch.toString()), ['F#4', 'F4', 'F4', 'C4']);
  });
  test(
    'same sign is one event, next printed sign ends a manual correction',
    () {
      final notes = scoreMusic(
        [
          for (int i = 1; i <= 4; i++)
            sign(i, {
              'visualClef': 'G',
              'visualX': i < 4 ? 1.2 : 35,
              'pdfClef': 'G',
              'pdfClefX': i < 4 ? 1 : 35,
            }),
        ],
        [const MusicEdit.clef('n2', 'F')],
      );
      expect(notes.map((n) => n.clef), ['G', 'F', 'F', 'G']);
    },
  );
  test('older glyph cannot return after a new legacy engine event', () {
    final notes = scoreMusic([
      for (int i = 1; i <= 3; i++)
        sign(i, {
          'clefX': null,
          'clef': i == 1 ? 'G' : 'F',
          'pdfClef': 'G',
          'pdfClefX': 1,
        }),
    ], []);
    expect(notes.map((n) => n.clef), ['G', 'F', 'F']);
  });

  final notes = scoreMusic([
    for (final (id, x, y, voice, chord) in [
      (1, 106.0, 90.0, 3, 8),
      (2, 100.0, 96.0, 1, 9),
      (3, 106.0, 102.0, 3, 8),
      (4, 100.0, 108.0, 2, 10),
    ])
      Head({
        ...fixtureHead(
          id,
          Pt(x, y),
          voice: voice,
          chord: chord,
          line: (y - 99) / 3,
        ),
        'onset': '1/4',
        'manualPitch': 'C${id + 2}',
      }),
  ], []);
  test('displaced voices interleave by source y despite reversed pitch and chord IDs', () {
    final base = layoutNotes(notes.reversed, 200, 240);
    final pixels = Uint8List(200 * 240)..fillRange(114 * 200, 240 * 200, 1);
    final result = adaptLayout(
      marks: base,
      notes: notes,
      ink: Occupancy(pixels, 200, 240, 1, 1),
      width: 200,
      height: 240,
      options: const LayoutOptions(),
    );
    for (final column in [base, result]) {
      expect(column.map((m) => m.id), ['n1', 'n2', 'n3', 'n4']);
      expect(column.map((m) => m.group).toSet(), hasLength(3));
      expect(column[0].group, column[2].group);
      for (int i = 1; i < 4; i++) {
        expect(column[i].bounds.top, greaterThan(column[i - 1].bounds.bottom));
      }
    }
    for (final m in result) {
      expect(m.conflict, isNull);
      expect(m.side, 'above');
      expect((m.center.x - m.anchor.x).abs(), lessThanOrEqualTo(2));
    }
  });
  test('separate beats and staves never get combined by x alone', () {
    final heads = [
      for (int i = 1; i <= 3; i++)
        Head({
          ...fixtureHead(i, Pt(100.0 + i, 80), staff: i == 3 ? 2 : 1),
          'onset': i == 1 ? '0' : '1/4',
        }),
    ];
    expect(voiceColumns(heads.map((h) => [h]), (h) => h), hasLength(3));
  });
}
