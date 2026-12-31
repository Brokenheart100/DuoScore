const centres = {
  'G': 34,
  'F': 22,
  'C': 28,
  'G8va': 41,
  'G8vb': 27,
  'F8va': 29,
  'F8vb': 15,
};
String? clefOf(String? source) => switch (source) {
  'G_CLEF' || 'G_CLEF_SMALL' || 'G' => 'G',
  'F_CLEF' || 'F_CLEF_SMALL' || 'F' => 'F',
  'G_CLEF_8VA' => 'G8va',
  'G_CLEF_8VB' => 'G8vb',
  'F_CLEF_8VA' => 'F8va',
  'F_CLEF_8VB' => 'F8vb',
  'C' => 'C',
  _ => null,
};

/// Audiveris line is the local vertical displacement in half-spaces,
/// positive downwards from the centre line.
int? geometricDegree(String? clef, double? line) {
  final centre = centres[clef];
  return centre == null || line == null ? null : centre - line.round();
}
