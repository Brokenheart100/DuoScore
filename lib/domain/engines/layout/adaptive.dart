import 'dart:math';

import '../../models/layout.dart';
import '../../models/music.dart';
import '../../recognition.dart';
import '../collision/occupancy.dart';
import 'annotations.dart';

typedef _Choice = ({
  double score,
  String side,
  List<Bounds> boxes,
  List<Glyph> shapes,
});

// A stack uses one translation for every member. Its numeric axis excludes
// accidentals and octave dots, while collision checks include both.
class _Stack {
  _Stack(this.column, double unit) {
    final members = column.members;
    var y = 0.0;
    final gap = column.rule.gap;
    final sep =
        (members.first.style['gap'] as num?)?.toDouble() ??
        max(.16 * unit, 2 * gap + .02);
    for (final (i, m) in members.indexed) {
      final g = Glyph(
        m.glyph.digit,
        (m.style['size'] as num?)?.toDouble() ?? unit,
      );
      shapes.add(g);
      final x = column.axes[i];
      boxes.add(Bounds(x - g.axis, y, g.width, g.height));
      y += g.height + sep;
    }
    height = boxes.last.bottom;
    axis = (.55 + shapes.first.above) * shapes.first.unit;
  }
  final _Column column;
  final shapes = <Glyph>[];
  final boxes = <Bounds>[];
  late final double height, axis;
}

class _Column {
  _Column(
    this.members,
    this.rule,
    Map<String, Head> byId,
    List<Mark> neighbours,
  ) {
    rule.validate();
    spacing = members
        .map((m) => staffSpacing(byId[m.id]!))
        .reduce(min)
        .clamp(1.0, 40.0);
    target = rule.target == 0
        ? (1.15 * spacing).clamp(rule.minimum, max(18.0, rule.minimum))
        : rule.target;
    // Bound both the initial alignment of displaced heads and subsequent
    // whole-column movement by the midpoint to the next onset on either side.
    final xs = members.map((m) => m.anchor.x);
    final x = (xs.reduce(min) + xs.reduce(max)) / 2;
    west = east = rule.offset;
    for (final m in members) {
      var left = rule.offset, right = rule.offset;
      if (smart) {
        for (final other in neighbours) {
          final delta = other.anchor.x - m.anchor.x;
          if (delta.abs() < .01 || members.contains(other)) continue;
          if (delta < 0) {
            left = min(left, -delta * .48);
          } else {
            right = min(right, delta * .48);
          }
        }
      }
      final align = smart ? 2.0 : rule.offset;
      final move = (x - m.anchor.x).clamp(-min(left, align), min(right, align));
      axes.add(m.anchor.x + move);
      west = min(west, left + move);
      east = min(east, right - move);
    }
    top = roof = members.map((m) => m.head.top).reduce(min);
    bottom = floor = members.map((m) => m.head.bottom).reduce(max);
    if (rule.preference != Placement.close) {
      for (final m in members) {
        final h = byId[m.id]!;
        if (h.line == null) continue;
        final centre = m.anchor.y - h.line! * staffSpacing(h) / 2;
        roof = min(roof, centre - 2 * staffSpacing(h));
        floor = max(floor, centre + 2 * staffSpacing(h));
      }
    }
  }
  final List<Mark> members;
  final LayoutOptions rule;
  bool get smart => rule.preference == Placement.smart;
  final axes = <double>[];
  late final double spacing, target, top, bottom;
  late double west, east;
  late double roof, floor;
  Set<double> get sizes => {
    target,
    if (rule.shrink) ...[max(rule.minimum, target * .90), rule.minimum],
  };
  late final normal = _Stack(this, target);
  double lower = 0, upperLimit = double.infinity;
  double? baseline;
  int inkHits = 0, markHits = 0, edgeHits = 0, legal = 0;

  void respectOrder(Iterable<Mark> others) {
    for (final prior in others) {
      if (prior.conflict != null ||
          (prior.anchor.x - members.first.anchor.x).abs() > .55 * spacing) {
        continue;
      }
      if (prior.anchor.y < top) lower = max(lower, prior.bounds.bottom);
      if (prior.anchor.y > bottom) {
        upperLimit = min(upperLimit, prior.bounds.top);
      }
    }
  }
}

class _Page {
  _Page(this.ink, this.width, this.height);
  final Occupancy ink;
  final double width, height;
  final fixed = Obstacles();
  final placed = <String, Mark>{};

  void reserve(Mark m) {
    placed[m.id] = m;
    if (m.conflict == null) fixed.add(m.bounds, m.clearance);
  }

  _Choice? test(
    _Stack stack,
    double dx,
    double y,
    String side,
    double score, {
    Obstacles? trial,
  }) {
    final c = stack.column;
    final gap = c.rule.gap;
    if (y < gap ||
        y + stack.height + gap > height ||
        stack.shapes.any((g) => g.unit < c.rule.minimum)) {
      c.edgeHits++;
      return null;
    }
    if (y < c.lower + gap || y + stack.height + gap > c.upperLimit) {
      c.markHits++;
      return null;
    }
    final boxes = <Bounds>[];
    for (final (i, local) in stack.boxes.indexed) {
      final b = Bounds(
        local.left + dx,
        local.top + y,
        local.width,
        local.height,
      );
      final delta = b.left + stack.shapes[i].axis - c.members[i].anchor.x;
      if (b.left < gap ||
          b.right + gap > width ||
          delta.abs() > c.rule.offset + .00001) {
        c.edgeHits++;
        return null;
      }
      if (ink.touches(b, gap)) {
        c.inkHits++;
        return null;
      }
      if (fixed.touches(b, gap) || trial?.touches(b, gap) == true) {
        c.markHits++;
        return null;
      }
      boxes.add(b);
    }
    c.legal++;
    return (score: score, side: side, boxes: boxes, shapes: stack.shapes);
  }

  void finish(_Column c, _Choice? best, List<Json>? trace, String phase) {
    final failure = best != null
        ? null
        : c.markHits > 0
        ? Problem.layoutSpace
        : c.inkHits > 0
        ? Problem.layoutInk
        : Problem.layoutLimit;
    trace?.add({
      'group': c.members.first.group,
      'ids': [for (final a in c.members) a.id],
      'phase': phase,
      'ink': c.inkHits,
      'occupied': c.markHits,
      'limits': c.edgeHits,
      'improvements': c.legal,
      'side': best?.side,
      'score': best?.score,
      'problem': failure?.name,
    });
    for (final (i, m) in c.members.indexed) {
      reserve(
        m.placed(
          best?.boxes[i] ?? m.bounds,
          best?.shapes[i] ?? m.glyph,
          safety: c.rule.gap,
          score: best?.score,
          direction: best?.side,
          failure: failure,
        ),
      );
    }
  }
}

/// A chord is moved as a unit. The optional target set leaves all other
/// groups in their original positions, including previously unresolved groups.
List<Mark> adaptLayout({
  required List<Mark> marks,
  required List<MusicalNote> notes,
  required Occupancy ink,
  required double width,
  required double height,
  required LayoutOptions options,
  Set<String>? targets,
  Map<String, LayoutOptions> overrides = const {},
  List<Json>? trace,
}) {
  options.validate();
  final byId = {for (final n in notes) n.head.id: n.head};
  final groups = <String, List<Mark>>{};
  final systems = <int, Set<int>>{};
  final bands = <(int, int), List<double>>{};
  final spaces = <(int, int), double>{};
  final page = _Page(ink, width, height);
  final neighbours = <(int, int?), List<Mark>>{};
  for (final m in marks) {
    (groups[m.group] ??= []).add(m);
    final h = byId[m.id]!;
    (neighbours[(h.system, h.staff)] ??= []).add(m);
    if (h.staff != null) {
      (systems[h.system] ??= <int>{}).add(h.staff!);
      final key = (h.system, h.staff!);
      spaces[key] = staffSpacing(h);
      (bands[key] ??= []).add(m.anchor.y - (h.line ?? 0) * staffSpacing(h) / 2);
    }
  }
  for (final values in bands.values) {
    values.sort();
  }
  double middle((int, int) key) {
    final values = bands[key]!;
    return values[values.length ~/ 2];
  }

  final movable = <List<Mark>>[];
  for (final e in groups.entries) {
    final group = e.value..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    if ((targets != null && !targets.contains(e.key)) ||
        group.any((m) => m.locked || m.manual)) {
      for (final m in group) {
        page.reserve(m);
      }
    } else {
      movable.add(group);
    }
  }
  final columns = voiceColumns(
    movable,
    (m) => byId[m.id]!,
    independent: (m) =>
        overrides.containsKey(m.group) ||
        m.group.startsWith('manual/') ||
        m.group.startsWith('single/'),
  );
  columns.sort((a, b) {
    final row = (a.first.staff ?? 0).compareTo(b.first.staff ?? 0);
    if (row != 0) return row;
    final x = a.first.anchor.x.compareTo(b.first.anchor.x);
    return x != 0 ? x : compareHeads(byId[a.first.id]!, byId[b.first.id]!);
  });
  final jobs = [
    for (final group in columns)
      _Column(
        group,
        overrides[group.first.group] ?? options,
        byId,
        neighbours[(byId[group.first.id]!.system, group.first.staff)]!,
      ),
  ];
  final rows = <(int, int), List<_Column>>{};
  for (final c in jobs) {
    final h = byId[c.members.first.id]!;
    if (!c.smart || h.staff == null) continue;
    (rows[(h.system, h.staff!)] ??= []).add(c);
  }
  for (final entry in rows.entries) {
    final centre = middle(entry.key);
    // Do not jump past another staff to reach a larger patch of white.
    var north = 0.0, south = height;
    for (final key in bands.keys) {
      if (key == entry.key) continue;
      final other = middle(key), halfHeight = 2 * spaces[key]!;
      if (other < centre) north = max(north, other + halfHeight);
      if (other > centre) south = min(south, other - halfHeight);
    }
    for (final column in entry.value) {
      column.lower = north;
      column.upperLimit = south;
    }
    _reserveBelow(page, entry.value, centre, trace);
  }

  // Keep the existing placement controls for explicit, non-smart layouts.
  // Pick the closest row with the largest number of clear, unshifted digits.
  final baselines = <((int, int), bool, double, double), double>{};
  final singles = <(int, int), List<Mark>>{};
  for (final group in columns) {
    if (group.length == 1 && group.first.staff != null) {
      final h = byId[group.first.id]!;
      (singles[(h.system, group.first.staff!)] ??= []).add(group.first);
    }
  }
  double row((int, int) staff, bool below, double s, double unit, double gap) {
    return baselines.putIfAbsent((staff, below, unit, gap), () {
      final sign = below ? 1 : -1;
      final start = middle(staff) + sign * (2 * s + .5 * s + unit * .55 + gap);
      final run = singles[staff] ?? [];
      var best = start, maximum = -1;
      for (int i = 0; i <= 18; i++) {
        final y = start + sign * s * i / 4;
        int count = 0;
        for (final m in run) {
          final g = Glyph(m.glyph.digit, unit);
          final b = Bounds(
            m.anchor.x - g.axis,
            y - (.55 + g.above) * unit,
            g.width,
            g.height,
          );
          if (!ink.touches(b, gap)) count++;
        }
        if (count > maximum) {
          maximum = count;
          best = y;
        }
        if (count == run.length) break;
      }
      return best;
    });
  }

  for (final c in jobs) {
    final group = c.members;
    final m = group.first;
    if (page.placed.containsKey(m.id)) continue;
    final h = byId[m.id]!;
    c.respectOrder(page.placed.values);
    if (c.smart) {
      final pick = _around(page, c);
      page.finish(c, pick, trace, 'surround');
      continue;
    }
    final s = c.spacing, rule = c.rule, target = c.target;
    final staff = m.staff;
    final system = (systems[h.system]?.toList() ?? [])
      ..sort((a, b) => middle((h.system, a)).compareTo(middle((h.system, b))));
    final preference = rule.preference;
    final upper = staff != null && system.indexOf(staff) < system.length / 2;
    final firstBelow = switch (preference) {
      Placement.above => false,
      Placement.inside when system.length > 1 => upper,
      Placement.outside when system.length > 1 => !upper,
      _ => true,
    };
    final minX = group.map((a) => a.anchor.x).reduce(max) - rule.offset;
    final maxX = group.map((a) => a.anchor.x).reduce(min) + rule.offset;
    final near = preference == Placement.close;
    final gap = rule.gap;
    _Choice? winner;
    final reach = max(0.0, (maxX - minX) / 2);
    final dxs = <double>{
      0,
      if (reach > 0) ...[-reach / 2, reach / 2, -reach, reach],
    };
    for (final below in [firstBelow, if (rule.flip) !firstBelow]) {
      final sideCost = below == firstBelow ? 0.0 : 100.0;
      if (winner != null && winner.score <= sideCost) continue;
      final sign = below ? 1 : -1;
      for (final u in c.sizes) {
        final baseCost = sideCost + (target - u) / target * 14;
        if (winner != null && winner.score <= baseCost) continue;
        final stack = u == target ? c.normal : _Stack(c, u);
        final shared = staff != null && group.length == 1 && !near
            ? row((h.system, staff), below, s, stack.shapes.first.unit, gap) -
                  stack.axis
            : null;
        final edge = below ? c.floor + gap : c.roof - gap - stack.height;
        final ys = <double>{
          ?shared,
          for (int i = 0; i <= 32; i++) edge + sign * (.15 + i * .25) * s,
        };
        for (final y in ys) {
          if ((y - edge) * sign < -.00001) continue;
          final distance =
              (below ? y - c.bottom : c.top - y - stack.height) / s;
          if (distance > 12) {
            c.edgeHits++;
            continue;
          }
          final alignment = shared == null
              ? 0.0
              : min(5.0, (y - shared).abs() / s) *
                    (preference == Placement.aligned ? 12 : 2);
          final cost = baseCost + distance * (near ? 1.4 : .42) + alignment;
          if (winner != null && cost >= winner.score) continue;
          for (final dx in dxs) {
            final score = cost + dx.abs() / s * 2;
            if (winner != null && score >= winner.score) continue;
            winner =
                page.test(stack, dx, y, below ? 'below' : 'above', score) ??
                winner;
          }
        }
      }
    }
    page.finish(c, winner, trace, 'preference');
  }
  return [for (final m in marks) page.placed[m.id]!];
}

/// Plan a full staff before filling any gaps. A trial has its own obstacle
/// index, so a rejected row never occupies space in a later trial.
void _reserveBelow(
  _Page page,
  List<_Column> row,
  double centre,
  List<Json>? trace,
) {
  final s = row.first.spacing;
  final start = centre + 2.5 * s + row.first.target * .55 + row.first.rule.gap;
  var baseline = start;
  var best = <_Column, _Choice>{};
  for (final c in row) {
    c.respectOrder(page.placed.values);
  }
  for (int step = 0; step <= 18; step++) {
    final axis = start + step * s / 4;
    final trial = Obstacles();
    final picks = <_Column, _Choice>{};
    for (final c in row) {
      final stack = c.normal;
      final y = axis - stack.axis;
      if (y < c.floor + c.rule.gap || y - c.bottom > 12 * c.spacing) continue;
      final candidate = page.test(stack, 0, y, 'below', 0, trial: trial);
      if (candidate == null) continue;
      picks[c] = candidate;
      for (final box in candidate.boxes) {
        trial.add(box, c.rule.gap);
      }
    }
    if (picks.length > best.length) {
      best = picks;
      baseline = axis;
    }
    if (best.length == row.length) break;
  }
  for (final c in row) {
    c.baseline = baseline;
    final choice = best[c];
    if (choice != null) page.finish(c, choice, trace, 'baseline');
  }
}

/// Only unplaced columns enter this pass. The next onset on each side
/// bounds the digit's travel, even when its ink would fit farther away.
_Choice? _around(_Page page, _Column c) {
  final s = c.spacing, rule = c.rule, gap = rule.gap;
  final group = c.members;
  final left = group.map((m) => m.head.left).reduce(min);
  final right = group.map((m) => m.head.right).reduce(max);
  _Choice? best;
  for (final u in c.sizes) {
    final stack = u == c.target ? c.normal : _Stack(c, u);
    final baseCost = (c.target - u) / c.target * 14;
    if (best != null && best!.score <= baseCost) continue;
    final onRow = c.baseline == null ? null : c.baseline! - stack.axis;
    void consider(double dx, double y, String direction, double cost) {
      final score = baseCost + cost;
      if (best != null && best!.score <= score) return;
      final pick = page.test(stack, dx, y, direction, score);
      if (pick != null) best = pick;
    }

    // Prefer small corrections around the shared line. Include the exact
    // horizontal limit, not only integer multiples of a sampling interval.
    final dxs = <double>{0};
    for (final sign in [-1.0, 1.0]) {
      final reach = sign < 0 ? c.west : c.east;
      if (reach <= 0) continue;
      for (final step in {
        1.0,
        2.0,
        .5 * s,
        .75 * s,
        s,
        1.25 * s,
        1.5 * s,
        reach,
      }) {
        if (step <= reach) dxs.add(sign * step);
      }
    }
    for (final below in [true, if (rule.flip) false]) {
      final sign = below ? 1 : -1;
      final edge = below ? c.floor + gap : c.roof - gap - stack.height;
      final ys = <double>{
        if (below && onRow != null) onRow,
        for (int i = 0; i <= 32; i++) edge + sign * (.15 + i * .25) * s,
      };
      for (final y in ys) {
        if ((y - edge) * sign < -.00001) continue;
        final distance = (below ? y - c.bottom : c.top - y - stack.height) / s;
        if (distance > 12) continue;
        final deviation = below && onRow != null
            ? min(4.0, (onRow - y).abs() / s)
            : 0.0;
        final cost = (below ? 0 : 4.0) + .45 * distance + 1.65 * deviation;
        if (best != null && best!.score <= baseCost + cost) continue;
        for (final dx in dxs) {
          final direction = below ? 'below' : 'above';
          final suffix = dx == 0
              ? ''
              : dx < 0
              ? 'Left'
              : 'Right';
          consider(dx, y, '$direction$suffix', cost + dx.abs() / s * 1.35);
        }
      }
    }
    if (!rule.flip) continue;
    // Lateral placements must clear the entire source chord. In particular,
    // a sharp on the right-hand candidate must not touch the source head.
    final mid = (c.top + c.bottom - stack.height) / 2;
    for (final sign in [-1.0, 1.0]) {
      final reach = sign < 0 ? c.west : c.east;
      final first = sign < 0
          ? stack.boxes.map((b) => b.right).reduce(max) - left + gap
          : right - stack.boxes.map((b) => b.left).reduce(min) + gap;
      if (reach < first) continue;
      for (final shift in {
        for (int i = 0; i < 6; i++) min(reach, first + s * i / 4),
        reach,
      }) {
        consider(
          shift * sign,
          mid,
          sign < 0 ? 'left' : 'right',
          4.4 + shift / s,
        );
      }
    }
  }
  return best;
}
