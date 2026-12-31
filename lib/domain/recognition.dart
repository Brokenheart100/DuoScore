typedef Json = Map<String, dynamic>;
const families = ['Bravura', 'Leland', 'Primus'];
const templates = ['auto', ...families];

class RecognitionOptions {
  const RecognitionOptions({
    this.mode = 'auto',
    this.overrides = const {},
    this.dpi = 288,
    this.early = .94,
    this.timeout = 135,
  });
  final String mode;
  final Map<int, String> overrides;
  final int dpi, timeout;
  final double early;
  String effective(int page) => overrides[page] ?? mode;
  Json toJson() => {
    'mode': mode,
    'overrides': {for (final e in overrides.entries) e.key.toString(): e.value},
    'dpi': dpi,
    'early': early,
    'timeout': timeout,
    'policy': 'p0-v1',
  };
  factory RecognitionOptions.fromJson(Json j) => RecognitionOptions(
    mode: j['mode'],
    dpi: j['dpi'],
    timeout: j['timeout'],
    early: (j['early'] as num).toDouble(),
    overrides: Map.unmodifiable(
      (j['overrides'] as Map).map(
        (k, v) => MapEntry(int.parse(k), v as String),
      ),
    ),
  );
}

class RecognitionFailure implements Exception {
  const RecognitionFailure(this.code, this.message);
  final String code, message;
  @override
  String toString() => '[$code] $message';
}

class StopToken {
  bool _cancelled = false;
  void Function()? terminate;
  bool get cancelled => _cancelled;
  void cancel() {
    _cancelled = true;
    terminate?.call();
  }

  void check() {
    if (_cancelled) throw const RecognitionFailure('cancelled', '已取消');
  }
}

typedef Candidate = ({String effective, List<Json> notes, bool hit});
typedef RunCandidate = Future<Candidate> Function(String face);

/// Frozen P0.v1 score. Missing evidence is excluded from its own denominator.
({double value, Json parts, bool enough}) quality(List<Json> notes) {
  if (notes.isEmpty) {
    return (value: 0, parts: <String, dynamic>{}, enough: false);
  }
  final grades = notes.map((n) => n['grade']).whereType<num>();
  final grid = notes
      .map((n) => n['line'])
      .whereType<num>()
      .map((v) => 1 - 2 * (v - v.round()).abs());
  final rhythm = notes.map((n) => n['rhythm']).whereType<num>();
  final stems = notes
      .where((n) => !(n['shape'] as String).contains('WHOLE'))
      .map((n) => n['stem'] == 1 && n['chord'] != null ? 1 : 0);
  final glyphs = notes
      .map((n) => n['glyph'])
      .whereType<String>()
      .where((s) => s.isNotEmpty);
  final count = notes.length;
  double? avg(Iterable<num> a) =>
      a.isEmpty ? null : a.fold<double>(0, (x, y) => x + y) / a.length;
  final parts = <String, dynamic>{
    'grade': avg(grades),
    'grid': avg(grid),
    'link': avg(stems),
    'rhythm': avg(rhythm),
    'duplicate': (glyphs.length - glyphs.toSet().length) / count,
    'orphan':
        notes.where((n) => n['pitch'] == null || n['staff'] == null).length /
        count,
    'gap': 1 - rhythm.length / count,
  };
  double base = 0, total = 0;
  const weights = {'grade': .45, 'grid': .2, 'link': .2, 'rhythm': .15};
  for (final w in weights.entries) {
    if (parts[w.key] != null) {
      base += w.value * parts[w.key];
      total += w.value;
    }
  }
  final double value =
      (total > 0 ? base / total : 0) -
      .35 * parts['duplicate'] -
      .25 * parts['orphan'] -
      .2 * parts['gap'];
  return (
    value: double.parse(value.toStringAsFixed(8)),
    parts: parts,
    enough:
        count >= 8 &&
        stems.isNotEmpty &&
        [
          grades.length,
          grid.length,
          rhythm.length,
        ].every((n) => n >= count * .95),
  );
}

Future<Json> selectTemplate(
  Json meta,
  RecognitionOptions options,
  StopToken stop,
  RunCandidate run, {
  void Function(String)? progress,
}) async {
  final mode = options.effective(meta['page']);
  if (!templates.contains(mode)) throw ArgumentError.value(mode);
  final trials = <Json>[];
  final result = <String, dynamic>{
    'mode': mode,
    'selected': null,
    'trials': trials,
    'notes': <Json>[],
    'status': 'failed',
    'reason': 'no-valid-template',
  };
  stop.check();
  if (meta['blank'] == true) {
    return {...result, 'status': 'blank', 'reason': 'no-music'};
  }
  final hints = (meta['fonts'] as Map).keys.where(families.contains);
  final hint = hints.length == 1 ? hints.single as String : null;
  final order = mode != 'auto'
      ? [mode]
      : [?hint, ...families.where((f) => f != hint)];
  final usable = <Json>[];
  for (final face in order) {
    stop.check();
    progress?.call(face);
    final watch = Stopwatch()..start();
    final trial = <String, dynamic>{
      'request': face,
      'effective': null,
      'hit': false,
      'score': 0.0,
      'error': null,
    };
    trials.add(trial);
    try {
      final c = await run(face);
      stop.check();
      final score = quality(c.notes);
      trial.addAll({
        'effective': c.effective,
        'hit': c.hit,
        'parts': score.parts,
        'score': score.value,
        'enough': score.enough,
        'count': c.notes.length,
      });
      if (c.effective != face) {
        throw const RecognitionFailure('mismatch', '实际模板不一致');
      }
      if (score.value < .62) {
        throw const RecognitionFailure('low', '模板得分过低或没有符头');
      }
      usable.add({...trial, 'notes': c.notes});
      if (hint == face &&
          score.value >= options.early &&
          score.enough &&
          score.parts['duplicate'] == 0 &&
          score.parts['orphan'] == 0) {
        break;
      }
    } on RecognitionFailure catch (e) {
      if (e.code == 'cancelled') rethrow;
      trial['error'] = e.toString();
      if (e.code == 'missing') break;
    } finally {
      trial['seconds'] = watch.elapsedMilliseconds / 1000;
    }
  }
  stop.check();
  if (usable.isEmpty) return result;
  usable.sort((a, b) {
    final cmp = (b['score'] as double).compareTo(a['score']);
    return cmp != 0
        ? cmp
        : order
              .indexOf(a['effective'])
              .compareTo(order.indexOf(b['effective']));
  });
  final top = usable.first;
  final reasons = [
    mode != 'auto'
        ? 'manual'
        : trials.length == 1
        ? 'font-hint'
        : 'ranked',
    if (usable.length > 1 && top['score'] - usable[1]['score'] <= .012) 'tie',
    if (usable.length != trials.length) 'partial',
    if (top['score'] < options.early || !top['enough']) 'weak',
  ];
  return {
    ...result,
    'status': reasons.length == 1 ? 'ok' : 'review',
    'reason': reasons.join('+'),
    'notes': top['notes'],
    'selected': top['effective'],
  };
}
