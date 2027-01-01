import 'dart:typed_data';

import 'package:duoscore/domain/engines/collision/occupancy.dart';
import 'package:duoscore/domain/engines/layout/adaptive.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/layout.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

void main() {
  const size = 200;
  const rule = LayoutOptions(target: 6, shrink: false);
  final single = Head(fixtureHead(1, const Pt(100, 100)));
  final trace = <Json>[];
  List<Mark> solve(
    List<Head> heads,
    Uint8List mask, {
    LayoutOptions options = rule,
  }) {
    final notes = scoreMusic(heads, []);
    trace.clear();
    return adaptLayout(
      marks: layoutNotes(notes, size.toDouble(), size.toDouble()),
      notes: notes,
      ink: Occupancy(mask, size, size, 1, 1),
      width: size.toDouble(),
      height: size.toDouble(),
      options: options,
      trace: trace,
    );
  }

  Uint8List window(int x, int y) {
    final pixels = Uint8List(size * size)..fillRange(0, size * size, 1);
    for (int row = y - 5; row < y + 5; row++) {
      pixels.fillRange(row * size + x - 4, row * size + x + 4, 0);
    }
    return pixels;
  }

  test('both staves align below, including stacked notes and octave dots', () {
    final heads = [
      Head(fixtureHead(1, const Pt(30, 50))),
      Head(fixtureHead(2, const Pt(60, 44), pitch: 'D5', line: -2, chord: 8)),
      Head(fixtureHead(3, const Pt(60, 56), pitch: 'G4', line: 2, chord: 8)),
      Head(fixtureHead(4, const Pt(90, 50), pitch: 'B3')),
      Head(fixtureHead(5, const Pt(60, 150), staff: 2)),
    ];
    final marks = solve(heads, Uint8List(size * size));
    expect(trace.map((e) => e['phase']), everyElement('baseline'));
    expect(marks.every((m) => m.side == 'below' && m.conflict == null), isTrue);
    final byId = {for (final mark in marks) mark.id: mark};
    final row = byId['n1']!.center.y;
    expect(row, greaterThan(62));
    expect(byId['n2']!.center.y, closeTo(row, 1e-6));
    expect(byId['n3']!.bounds.top, greaterThan(byId['n2']!.bounds.bottom));
    expect(byId['n4']!.center.y, closeTo(row, 1e-6));
    expect(byId['n5']!.center.y, greaterThan(162));
  });

  test('reused staff numbers have independent rows across systems', () {
    final result = solve([
      Head(fixtureHead(1, const Pt(30, 50))),
      Head({...fixtureHead(2, const Pt(90, 150)), 'system': 2}),
    ], Uint8List(size * size));
    expect(trace.map((e) => e['phase']), everyElement('baseline'));
    for (final m in result) {
      expect(m.center.y - m.anchor.y, closeTo(18.95, .01));
    }
  });

  test('a free area beyond another staff cannot steal a column', () {
    final lower = Head(fixtureHead(2, const Pt(150, 130), staff: 2));
    final result = solve([single, lower], window(100, 148));
    expect(result.singleWhere((m) => m.id == 'n1').conflict, isNotNull);
  });

  test('displaced chord heads stay on their side of a nearby onset', () {
    final result = solve([
      Head({
        ...fixtureHead(1, const Pt(100, 94), line: -2, chord: 8),
        'onset': '0',
      }),
      Head({
        ...fixtureHead(2, const Pt(106, 106), line: 2, chord: 8),
        'onset': '0',
      }),
      Head({...fixtureHead(3, const Pt(103, 100)), 'onset': '1/4'}),
    ], Uint8List(size * size));
    final chord = result.where((m) => m.id != 'n3');
    expect(chord, hasLength(2));
    for (final m in chord) {
      expect(m.conflict, isNull);
      expect((m.center.x - m.anchor.x).abs(), lessThan(1.5));
    }
  });

  test('reserve unblocked positions before a blocked left column can move', () {
    final pixels = Uint8List(size * size);
    for (int y = 110; y < 190; y++) {
      pixels.fillRange(y * size + 96, y * size + 104, 1);
    }
    final next = Head(fixtureHead(2, const Pt(112, 100)));
    final result = solve([single, next], pixels);
    expect(trace.map((t) => t['phase']), ['baseline', 'surround']);
    expect(trace.first['ids'], ['n2']);
    expect(result[1].center.x, 112);
    expect(result.first.side, 'belowLeft');
    expect(result.first.center.y, closeTo(result.last.center.y, 1e-6));
  });

  for (final (direction, x, y) in [
    ('below', 100, 118),
    ('above', 100, 82),
    ('belowLeft', 91, 118),
    ('belowRight', 109, 118),
    ('aboveLeft', 91, 82),
    ('aboveRight', 109, 82),
    ('left', 92, 100),
    ('right', 108, 100),
  ]) {
    test('only the $direction opening is free', () {
      final pixels = window(x, y);
      final mark = solve([single], pixels).single;
      expect(mark.conflict, isNull);
      expect(mark.side, direction);
      expect(mark.center.x, closeTo(x, 1));
      expect(mark.center.y, closeTo(y, 1.1));
      expect(
        Occupancy(pixels, size, size, 1, 1).touches(mark.bounds, rule.gap),
        isFalse,
      );
    });
  }

  test(
    'nearby notes, explicit limits and disabled flipping restrict fallback',
    () {
      final next = Head(fixtureHead(2, const Pt(112, 100)));
      expect(solve([single, next], window(108, 100)).first.conflict, isNotNull);
      for (final settings in [
        const LayoutOptions(offset: 2),
        const LayoutOptions(flip: false),
      ]) {
        expect(
          solve([single], window(108, 100), options: settings).single.conflict,
          isNotNull,
        );
      }
      expect(
        LayoutOptions.fromJson(const LayoutOptions(offset: 2).toJson()).offset,
        2,
      );
    },
  );
}
