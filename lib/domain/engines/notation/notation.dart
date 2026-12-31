import '../../models/music.dart';

int keyAlter(int step, int fifths) {
  final order = fifths < 0 ? 'BEADGCF' : 'FCGDAEB';
  return order.indexOf(letters[step]) < fifths.abs() ? fifths.sign : 0;
}

/// The key signature alone cannot distinguish a major key from its relative minor.
List<String> tonics(int? fifths) {
  if (fifths == null || fifths.abs() > 7) return const [];
  const major = [
    'Cb',
    'Gb',
    'Db',
    'Ab',
    'Eb',
    'Bb',
    'F',
    'C',
    'G',
    'D',
    'A',
    'E',
    'B',
    'F#',
    'C#',
  ];
  const minor = [
    'Ab',
    'Eb',
    'Bb',
    'F',
    'C',
    'G',
    'D',
    'A',
    'E',
    'B',
    'F#',
    'C#',
    'G#',
    'D#',
    'A#',
  ];
  return ['${major[fifths + 7]}4', '${minor[fifths + 7]}4'];
}

Digit? convert(Pitch pitch, Naming naming) {
  if (naming.tonic == null) return null;
  final base = Pitch.parse(naming.tonic!);
  final distance = pitch.degree - base.degree;
  final index = distance % 7;
  final dots = (distance - index) ~/ 7;
  return Digit(
    index + 1,
    pitch.chromatic - base.chromatic - 12 * dots - semitones[index],
    dots,
  );
}
