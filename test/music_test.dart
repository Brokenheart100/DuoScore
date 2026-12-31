import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/engines/notation/notation.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/p3/rules.dart';

String describe(MusicalNote n) {
  if (n.pitch == null) return '-';
  final digit = n.digit;
  if (digit == null) return '${n.pitch}:?';
  return '${n.pitch}:${digit.symbol}:${digit.dots}';
}

void main() {
  for (final (i, rule) in rules.indexed) {
    test('F${i + 1} ${rule.name}', () {
      final result = scoreMusic(rule.heads().reversed, rule.edits);
      expect(result.map(describe).join(' '), rule.expected);
      expect(
        {
          for (final n in result)
            if (n.issues.isNotEmpty)
              n.head.id: n.issues.map((p) => p.name).toSet(),
        },
        {
          for (final e in rule.issues.entries)
            'n${e.key}': e.value.split(' ').toSet(),
        },
      );
    });
  }
  test('key candidates and invalid changes', () {
    expect(tonics(null), isEmpty);
    expect(tonics(-1), ['F4', 'D4']);
    expect(tonics(1), ['G4', 'E4']);
    for (final e in [
      const MusicEdit.naming(2, Naming.fixed(), end: 2),
      const MusicEdit.clef('n0', '?'),
      const MusicEdit.key('n0', 8),
      const MusicEdit.pitch('n0', 'Z4'),
      const MusicEdit.pitch('missing', 'C4'),
    ]) {
      expect(() => scoreMusic(rules.first.heads(), [e]), throwsFormatException);
    }
  });
}
