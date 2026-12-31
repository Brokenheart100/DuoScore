import '../recognition.dart' show Json;

const letters = 'CDEFGAB';
const semitones = [0, 2, 4, 5, 7, 9, 11];

class Pitch {
  const Pitch(this.degree, this.alter);
  final int degree, alter;
  int get step => degree % 7;
  int get octave => (degree - step) ~/ 7;
  int get chromatic => 12 * octave + semitones[step] + alter;
  Pitch shift(int count) => Pitch(degree + 7 * count, alter);

  static Pitch parse(String value) {
    final m = RegExp(r'^([A-G])(#{1,2}|b{1,2})?(-?\d)$')
        .firstMatch(value.trim().replaceAll('♯', '#').replaceAll('♭', 'b'));
    if (m == null) throw const FormatException('请填写音名及八度，例如 G4、Bb3 或 F#4');
    final a = m[2] ?? '';
    return Pitch(
      letters.indexOf(m[1]!) + 7 * int.parse(m[3]!),
      a.startsWith('b') ? -a.length : a.length,
    );
  }

  @override
  String toString() =>
      '${letters[step]}${(alter < 0 ? "b" : "#") * alter.abs()}$octave';
}

enum Singing { fixed, movable, custom }

enum Problem {
  clefConflict('谱号与 PDF 字形冲突'),
  unknownClef('谱号未知'),
  geometry('符头位置与音高不符'),
  offGrid('符头偏离线间位置'),
  unknownVoice('声部未知'),
  unknownStaff('谱表未知'),
  unknownMeasure('小节未知'),
  accidental('变音存在歧义'),
  shift('八度移位不明确'),
  tie('延音起点待核对'),
  ambiguousStaff('跨谱表关系待核对'),
  ambiguousVoice('跨声部关系待核对'),
  tonality('请确认调性'),
  unknownPitch('音高未知'),
  complexAlter('重升降需校对'),
  weak('符头可信度偏低'),
  layoutInk('原谱附近没有足够空白'),
  layoutSpace('邻近标注或保护区占用空间'),
  layoutLimit('页面边界或偏移限制内无解');

  const Problem(this.label);
  final String label;
}

class Digit {
  const Digit(this.number, this.alter, this.dots);
  final int number, alter, dots;
  String get symbol => '${(alter < 0 ? "♭" : "♯") * alter.abs()}$number';
  String get description =>
      dots == 0 ? symbol : '$symbol · ${dots > 0 ? "上" : "下"}${dots.abs()}点';
  Json toJson() => {'number': number, 'alter': alter, 'dots': dots};
}

class Naming {
  const Naming.fixed() : mode = Singing.fixed, tonic = 'C4';
  const Naming.movable([this.tonic]) : mode = Singing.movable;
  const Naming.custom(String this.tonic) : mode = Singing.custom;
  final Singing mode;
  final String? tonic;
  Json toJson() => {'mode': mode.name, 'tonic': tonic};
  factory Naming.fromJson(Json j) => switch (Singing.values.byName(j['mode'])) {
    Singing.fixed => const Naming.fixed(),
    Singing.movable => Naming.movable(j['tonic']),
    Singing.custom => Naming.custom(j['tonic']),
  };
}

/// A physical staff is unique within a page. Engine ids only link source facts.
class Head {
  Head(Json raw) : data = Map.unmodifiable(raw);
  final Json data;
  String get id => data['uid'];
  String get source => data['id'].toString();
  int? get staff => data['staff'];
  int? get voice => data['voice'];
  int? get bar => int.tryParse('${data["measure"]}');
  double get x => (data['x'] as num).toDouble();
  int get system => data['system'] ?? 1;
  int? get fifths => data['fifths'];
  double? get line => (data['line'] as num?)?.toDouble();
  int? get degree {
    final i = letters.indexOf(data['step'] ?? '');
    if (data['step'] == null ||
        data['step'] == '' ||
        i < 0 ||
        data['octave'] == null) {
      return null;
    }
    return (data['octave'] as int) * 7 + i;
  }
}

enum EditKind { clef, key, pitch, naming }

/// Clef and key edits start at a head. Naming uses [start, end) measures.
class MusicEdit {
  const MusicEdit.clef(String anchor, String value)
    : this._(EditKind.clef, anchor: anchor, value: value);
  const MusicEdit.key(String anchor, int fifths)
    : this._(EditKind.key, anchor: anchor, fifths: fifths);
  const MusicEdit.pitch(String anchor, String value)
    : this._(EditKind.pitch, anchor: anchor, value: value);
  const MusicEdit.naming(int start, Naming naming, {int? end, int? staff})
    : this._(
        EditKind.naming,
        start: start,
        end: end,
        staff: staff,
        naming: naming,
      );
  const MusicEdit._(
    this.kind, {
    this.anchor,
    this.value,
    this.start,
    this.end,
    this.staff,
    this.fifths,
    this.naming,
  });
  final EditKind kind;
  final String? anchor, value;
  final int? start, end, staff, fifths;
  final Naming? naming;
  String get id => '${kind.name}:${anchor ?? "${staff ?? '*'}:$start"}';
  Json toJson() => {
    'kind': kind.name,
    'anchor': anchor,
    'value': value,
    'start': start,
    'end': end,
    'staff': staff,
    'fifths': fifths,
    'naming': naming?.toJson(),
  };
  factory MusicEdit.fromJson(Json j) => MusicEdit._(
    EditKind.values.byName(j['kind']),
    anchor: j['anchor'],
    value: j['value'],
    start: j['start'],
    end: j['end'],
    staff: j['staff'],
    fifths: j['fifths'],
    naming: j['naming'] == null ? null : Naming.fromJson(j['naming']),
  );
}

class MusicalNote {
  MusicalNote(
    this.head,
    this.pitch,
    this.digit,
    this.clef,
    this.fifths,
    this.naming,
    Set<Problem> problems,
    Iterable<String> applied,
  ) : issues = Set.unmodifiable(problems),
      sources = List.unmodifiable(applied);
  final Head head;
  final Pitch? pitch;
  final Digit? digit;
  final String? clef;
  final int? fifths;
  final Naming naming;
  final Set<Problem> issues;
  final List<String> sources;
  Json toJson() => {
    'uid': head.id,
    'pitch': pitch?.toString(),
    'digit': digit?.toJson(),
    'clef': clef,
    'fifths': fifths,
    'naming': naming.toJson(),
    'issues': [for (final i in issues) i.name],
    'sources': sources,
  };
}
