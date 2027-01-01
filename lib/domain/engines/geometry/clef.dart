import '../../models/music.dart';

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

/// One cursor per physical staff, advanced in x order. Old projects only
/// have engine IDs. New batches also locate signs independently of measures.
class ClefTimeline {
  Object? _engine;
  String? _kind;
  double? _x, _superseded;

  ({String? clef, bool changed, bool corrected, bool conflict, bool positioned})
  advance(Head h) {
    final d = h.data;
    final engine = clefOf(d['clef']);
    final event = (engine, d['clefId']);
    final engineX = (d['clefX'] as num?)?.toDouble();
    final legacyChange = engine != null && _engine != event && engineX == null;
    if (engine != null) _engine = event;
    final raw = d['raw'] as List?;
    final box = d['box'] as List?;
    // Treat a small difference between glyph origins and bounding boxes
    // as one sign. Only the final decision can end a manual correction.
    final tolerance =
        raw == null || box == null || raw[3] == 0 || d['spacing'] == null
        ? 0.0
        : box[3] * d['spacing'] / raw[3] / 2 as double;
    if (legacyChange && _x != null) _superseded = _x;
    String? kind = legacyChange ? engine : _kind;
    double? x = legacyChange ? null : _x;
    if (engine != null &&
        engineX != null &&
        engineX <= h.x + .5 &&
        (x == null || engineX > x + tolerance)) {
      kind = engine;
      x = engineX;
    }
    var conflict = false;
    for (final (key, field) in [
      ('visualClef', 'visualX'),
      ('pdfClef', 'pdfClefX'),
    ]) {
      final sign = clefOf(d[key]);
      final at = (d[field] as num?)?.toDouble();
      if (sign == null || at != null && at > h.x + .5) continue;
      // Normal glyphs also appear as part of octave clefs.
      if (engine != null &&
          engine.length > 1 &&
          engine.startsWith(sign) &&
          (engineX == null || at == null || at <= engineX + tolerance)) {
        continue;
      }
      if (engine != sign) conflict = true;
      if (at != null && _superseded != null && at <= _superseded! + tolerance) {
        continue;
      }
      if (x != null && (at == null || at < x - tolerance)) continue;
      kind = sign;
      x = at;
    }
    final changed =
        legacyChange ||
        kind != _kind ||
        x != null && (_x == null || x > _x! + tolerance);
    // Two independent measurements of the same page sign can disagree
    // with the engine for a whole passage. Flag the switch once, keeping
    // per-note evidence and pitch correction throughout the passage.
    final confirmedRun =
        d['pdfClefSource'] == 'outline' &&
        kind != null &&
        kind == d['pdfClef'] &&
        kind == d['visualClef'] &&
        d['visualX'] is num &&
        d['pdfClefX'] is num &&
        (d['visualX'] - d['pdfClefX']).abs() <= tolerance;
    _kind = kind;
    _x = x;
    return (
      clef: kind,
      changed: changed,
      corrected: kind != null && kind != engine,
      conflict:
          (changed || !confirmedRun) &&
          (conflict || kind != engine && engine != null),
      positioned: x != null,
    );
  }
}
