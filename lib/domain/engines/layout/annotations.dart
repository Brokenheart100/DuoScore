import 'dart:math';

import '../../models/music.dart';
import '../../page_geometry.dart';
import '../../recognition.dart';

typedef Bounds = Rectangle<double>;
List<double> _box(Bounds b) => [b.left, b.top, b.width, b.height];
Bounds _read(List b) => Bounds(
  (b[0] as num).toDouble(),
  (b[1] as num).toDouble(),
  (b[2] as num).toDouble(),
  (b[3] as num).toDouble(),
);

enum Palette { staff, hand, mono }

/// One unit is the height of a numeral, with its stroke included.
class Glyph {
  const Glyph(this.digit, this.unit);
  final Digit digit;
  final double unit;
  double get prefix => .55 * digit.alter.abs();
  double get above => .31 * max(0, digit.dots);
  double get width => (.8 + prefix) * unit;
  double get height => (1.1 + .31 * digit.dots.abs()) * unit;
  double get axis => (.4 + prefix) * unit;
}

class Mark {
  const Mark(
    this.id,
    this.group,
    this.ordinal,
    this.head,
    this.bounds,
    this.glyph,
    this.staff,
    this.voices,
    this.aliases,
    this.staffColor,
    this.hand,
    this.pitch,
    this.bar, {
    this.locked = false,
    this.manual = false,
    this.conflict,
    this.clearance = 0,
    this.side,
    this.cost,
    this.style = const {},
    this.stable,
    this.mismatch = false,
  });
  final Map<String, dynamic> style;
  final String? stable;
  String get stableId => stable ?? id;
  final bool locked, manual, mismatch;
  final Problem? conflict;
  final double clearance;
  final String? side;
  final double? cost;

  Mark placed(
    Bounds rect,
    Glyph shape, {
    required double safety,
    String? direction,
    double? score,
    Problem? failure,
  }) => Mark(
    id,
    group,
    ordinal,
    head,
    rect,
    shape,
    staff,
    voices,
    aliases,
    staffColor,
    hand,
    pitch,
    bar,
    style: style,
    stable: stable,
    mismatch: mismatch,
    locked: locked,
    manual: manual,
    conflict: failure,
    clearance: safety,
    side: direction,
    cost: score,
  );

  final String id, group, pitch;
  final int ordinal, staffColor;
  final int? staff, bar;
  final List<int> voices;
  final List<String> aliases;
  final String? hand;
  final Bounds head, bounds;
  final Glyph glyph;
  Pt get anchor => Pt(head.left + head.width / 2, head.top + head.height / 2);
  Pt get center => Pt(
    bounds.left + glyph.axis,
    bounds.top + (.55 + glyph.above) * glyph.unit,
  );
  int color(Palette mode) =>
      style['color'] ??
      switch (mode) {
        Palette.mono => 0xff253344,
        Palette.hand when hand == 'left' => 0xffad4616,
        Palette.hand when hand == 'right' => 0xff245ac5,
        _ => staffColor,
      };
  Json toJson() => {
    if (style.isNotEmpty) 'style': style,
    if (stable != null && stable != id) 'stable': stable,
    if (mismatch) 'mismatch': true,
    if (locked) 'locked': true,
    if (manual) 'manual': true,
    if (conflict != null) 'conflict': conflict!.name,
    if (clearance > 0) 'clearance': clearance,
    if (side != null) 'side': side,
    if (cost != null) 'cost': cost,
    'id': id,
    'group': group,
    'ordinal': ordinal,
    'head': _box(head),
    'bounds': _box(bounds),
    'unit': glyph.unit,
    'digit': glyph.digit.toJson(),
    'staff': staff,
    'voices': voices,
    'aliases': aliases,
    'color': staffColor,
    'hand': hand,
    'pitch': pitch,
    'bar': bar,
  };
  factory Mark.fromJson(Json j) {
    final d = j['digit'];
    return Mark(
      j['id'],
      j['group'],
      j['ordinal'],
      _read(j['head']),
      _read(j['bounds']),
      Glyph(Digit(d['number'], d['alter'], d['dots']), j['unit']),
      j['staff'],
      List<int>.from(j['voices']),
      List<String>.from(j['aliases']),
      j['color'],
      j['hand'],
      j['pitch'],
      j['bar'],
      style: j['style'] ?? const <String, dynamic>{},
      stable: j['stable'],
      mismatch: j['mismatch'] ?? false,
      locked: j['locked'] ?? false,
      manual: j['manual'] ?? false,
      side: j['side'],
      cost: j['cost'],
      clearance: (j['clearance'] as num?)?.toDouble() ?? 0,
      conflict: j['conflict'] == null
          ? null
          : Problem.values.byName(j['conflict']),
    );
  }
}

const staffColors = [0xff155bb1, 0xffac4030, 0xff6842ab, 0xff087461];

double staffSpacing(Head h) {
  final raw = h.data['raw'] as List?;
  final height = (h.data['box'][3] as num).toDouble();
  final s = h.data['spacing'];
  if (raw != null && raw[3] > 0 && s != null && s > 0) {
    return height * s / raw[3];
  }
  return height;
}

int compareHeads(Head a, Head b) {
  final y = (a.data['y'] as num).compareTo(b.data['y']);
  if (y != 0) return y;
  final x = a.x.compareTo(b.x);
  return x != 0 ? x : a.id.compareTo(b.id);
}

/// Temporary columns only. Never rewrite chord membership, voice or edit IDs.
/// Audiveris offsets are relative to the measure. Displaced seconds may be
/// one head apart, but without timing evidence only accept a close x match.
List<List<T>> voiceColumns<T>(
  Iterable<List<T>> groups,
  Head Function(T) head, {
  bool Function(T)? independent,
}) {
  final ordered = groups.toList()
    ..sort((a, b) {
      final ah = head(a.first), bh = head(b.first);
      final x = ah.x.compareTo(bh.x);
      return x != 0 ? x : compareHeads(ah, bh);
    });
  final columns = <List<T>>[];
  final last = <(int, int, int?), List<T>>{};
  for (final group in ordered) {
    final h = head(group.first);
    final staff = h.staff;
    if (staff == null ||
        independent?.call(group.first) == true ||
        group.any((a) => head(a).staff != staff)) {
      columns.add(group);
      continue;
    }
    final key = (h.system, staff, h.bar);
    final prior = last[key];
    if (prior != null) {
      final a = head(prior.first);
      final t1 = a.data['onset'], t2 = h.data['onset'];
      final timed =
          h.bar != null && t1 != null && t1 != '' && t2 != null && t2 != '';
      final s = min(staffSpacing(a), staffSpacing(h));
      if ((!timed || t1 == t2) && (a.x - h.x).abs() <= s * (timed ? 1.5 : .5)) {
        prior.addAll(group);
        continue;
      }
    }
    final column = List<T>.of(group);
    last[key] = column;
    columns.add(column);
  }
  for (final column in columns) {
    if (column.length > 1 && !(independent?.call(column.first) ?? false)) {
      column.sort((a, b) => compareHeads(head(a), head(b)));
    }
  }
  return columns;
}

/// Same physical glyph can belong to two voices. Never merge by time or pitch.
List<Mark> layoutNotes(
  Iterable<MusicalNote> input,
  double width,
  double height,
) {
  final physical = <String, List<MusicalNote>>{};
  final staves = <int, Set<int>>{};
  for (final n in input) {
    final h = n.head;
    if (h.staff != null) (staves[h.system] ??= <int>{}).add(h.staff!);
    final glyph = h.data['glyph'];
    final key = glyph == null || glyph == '' || glyph == '0'
        ? h.id
        : '${h.system}:$glyph:${h.data["box"]}';
    (physical[key] ??= []).add(n);
  }
  final groups = <String, List<MusicalNote>>{};
  final aliases = <String, List<MusicalNote>>{};
  for (final same in physical.values) {
    same.sort((a, b) => a.head.id.compareTo(b.head.id));
    final member = same.where((n) => n.digit != null).firstOrNull;
    if (member == null) continue;
    final h = member.head, chord = h.data['chord'];
    aliases[h.id] = same;
    final group = chord == null || chord == ''
        ? 'note/${h.id}'
        : 'chord/${h.system}/$chord';
    (groups[group] ??= []).add(member);
  }
  final result = <Mark>[];
  final membership = <String, (String, int)>{};
  for (final entry in groups.entries) {
    entry.value.sort((a, b) => compareHeads(a.head, b.head));
    for (final (i, n) in entry.value.indexed) {
      membership[n.head.id] = (entry.key, i);
    }
  }
  final lanes = <Bounds>[];
  for (final notes in voiceColumns(groups.values, (n) => n.head)) {
    final s = notes.map((n) => staffSpacing(n.head)).reduce(min);
    final u = (s * 1.15).clamp(5.0, 18.0);
    final glyphs = [for (final n in notes) Glyph(n.digit!, u)];
    final gap = .16 * u;
    final total = glyphs.fold(-gap, (v, g) => v + g.height + gap);
    final left = glyphs.map((g) => g.axis).reduce(max);
    final xs = notes.map((n) => n.head.x).toList()..sort();
    final x = xs[xs.length ~/ 2].clamp(left, max(left, width - .4 * u));
    double top = 0;
    for (final n in notes) {
      final h = n.head;
      final y = (h.data['y'] as num).toDouble();
      final spacing = staffSpacing(h);
      final floor = y + (2 - (h.line ?? 4) / 2) * spacing;
      top = max(top, max(y + .7 * spacing, floor) + .85 * spacing);
    }
    lanes.removeWhere((box) => box.right < x - 6 * u);
    final prior =
        lanes
            .where((box) => box.left < x + .4 * u && box.right > x - left)
            .toList()
          ..sort((a, b) => a.top.compareTo(b.top));
    for (final box in prior) {
      if (top + total + gap > box.top && top < box.bottom + gap) {
        top = box.bottom + gap;
      }
    }
    if (top + total > height) {
      top =
          notes
              .map((n) => (n.head.data['box'][1] as num).toDouble())
              .reduce(min) -
          total -
          s;
    }
    top = top.clamp(0.0, max(0.0, height - total));
    lanes.add(Bounds(x - left, top, left + .4 * u, total));
    for (final (i, n) in notes.indexed) {
      final h = n.head, g = glyphs[i], same = aliases[h.id]!;
      final row = (staves[h.system]?.toList() ?? [])..sort();
      final color = h.staff == null
          ? 0xff465568
          : staffColors[row.indexOf(h.staff!) % staffColors.length];
      result.add(
        Mark(
          h.id,
          membership[h.id]!.$1,
          membership[h.id]!.$2,
          _read(h.data['box']),
          Bounds(x - g.axis, top, g.width, g.height),
          g,
          h.staff,
          same.map((a) => a.head.voice).whereType<int>().toSet().toList()
            ..sort(),
          [for (final a in same) a.head.id],
          color,
          h.data['hand'],
          n.pitch.toString(),
          h.bar,
        ),
      );
      top += g.height + gap;
    }
  }
  return result;
}

Mark? hitTestMarks(List<Mark> marks, Pt p) {
  Mark? hit;
  double best = double.infinity;
  for (final m in marks) {
    if (m.head.containsPoint(p)) {
      final d = m.anchor.squaredDistanceTo(p).toDouble();
      if (d < best) {
        hit = m;
        best = d;
      }
    }
  }
  if (hit != null) return hit;
  for (final m in marks.reversed) {
    if (m.conflict == null && m.bounds.containsPoint(p)) return m;
  }
  return null;
}
