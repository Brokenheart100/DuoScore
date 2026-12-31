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
  final bands = <int, List<double>>{};
  final placed = <String, Mark>{};
  final fixed = Obstacles();
  for (final m in marks) {
    (groups[m.group] ??= []).add(m);
    final h = byId[m.id]!;
    if (h.staff != null) {
      (systems[h.system] ??= <int>{}).add(h.staff!);
      (bands[h.staff!] ??= []).add(
        m.anchor.y - (h.line ?? 0) * staffSpacing(h) / 2,
      );
    }
  }
  for (final values in bands.values) {
    values.sort();
  }
  double middle(int staff) => bands[staff]![bands[staff]!.length ~/ 2];
  final movable = <List<Mark>>[];
  for (final e in groups.entries) {
    final group = e.value..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    if ((targets != null && !targets.contains(e.key)) ||
        group.any((m) => m.locked || m.manual)) {
      for (final m in group) {
        placed[m.id] = m;
        if (m.conflict == null) fixed.add(m.bounds, m.clearance);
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
  // Estimate shared numeric baselines on a whole staff before placing notes.
  // Pick the closest row with the largest number of clear, unshifted digits.
  final baselines = <(int, bool, double, double), double>{};
  final singles = <int, List<Mark>>{};
  for (final group in columns) {
    if (group.length == 1 && group.first.staff != null) {
      (singles[group.first.staff!] ??= []).add(group.first);
    }
  }
  double row(int staff, bool below, double s, double unit, double gap) {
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

  for (final group in columns) {
    final m = group.first;
    final rule = overrides[m.group] ?? options;
    rule.validate();
    final h = byId[m.id]!;
    final s = group
        .map((a) => staffSpacing(byId[a.id]!))
        .reduce(min)
        .clamp(1.0, 40.0)
        .toDouble();
    final target = rule.target == 0
        ? (1.15 * s).clamp(rule.minimum, max(18.0, rule.minimum)).toDouble()
        : rule.target;
    final staff = m.staff;
    final system = (systems[h.system]?.toList() ?? [])
      ..sort((a, b) => middle(a).compareTo(middle(b)));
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
    final top = group.map((a) => a.head.top).reduce(min);
    final bottom = group.map((a) => a.head.bottom).reduce(max);
    // Local reflow can leave another voice fixed. Also keep aligned marks
    // on adjacent staves in reading order when one side runs out of room.
    double lower = 0, upperLimit = height;
    for (final prior in placed.values) {
      if (prior.conflict != null ||
          (prior.anchor.x - m.anchor.x).abs() > .55 * s) {
        continue;
      }
      if (prior.anchor.y < top) lower = max(lower, prior.bounds.bottom);
      if (prior.anchor.y > bottom) {
        upperLimit = min(upperLimit, prior.bounds.top);
      }
    }
    final near = preference == Placement.close;
    final gap = rule.gap;
    var rejectedInk = 0, rejectedMarks = 0, rejectedEdge = 0, legal = 0;
    _Choice? winner;
    final sizes = <double>{
      target,
      if (rule.shrink) ...[max(rule.minimum, target * .90), rule.minimum],
    };
    final x = (minX + maxX) / 2;
    final reach = max(0.0, (maxX - minX) / 2);
    final dxs = <double>{
      0,
      if (reach > 0) ...[-reach / 2, reach / 2, -reach, reach],
    };
    for (final below in [firstBelow, if (rule.flip) !firstBelow]) {
      final sideCost = below == firstBelow
          ? 0.0
          : preference == Placement.smart
          ? 4.0
          : 100.0;
      if (winner != null && winner.score <= sideCost) continue;
      final sign = below ? 1 : -1;
      for (final u in sizes) {
        final baseCost = sideCost + (target - u) / target * 14;
        if (winner != null && winner.score <= baseCost) continue;
        final shapes = [
          for (final a in group)
            Glyph(a.glyph.digit, (a.style['size'] as num?)?.toDouble() ?? u),
        ];
        if (shapes.any((g) => g.unit < rule.minimum)) {
          rejectedEdge++;
          continue;
        }
        final sep =
            (m.style['gap'] as num?)?.toDouble() ?? max(.16 * u, 2 * gap + .02);
        final block = shapes.fold(-sep, (v, g) => v + g.height + sep);
        final axis = (.55 + shapes.first.above) * shapes.first.unit;
        final shared = staff != null && group.length == 1 && !near
            ? row(staff, below, s, shapes.first.unit, gap) - axis
            : null;
        var edge = below ? bottom + gap : top - gap - block;
        if (!near) {
          for (final a in group) {
            final n = byId[a.id]!;
            if (n.line == null) continue;
            final staffEdge =
                a.anchor.y + (sign * 2 - n.line! / 2) * staffSpacing(n);
            edge = below
                ? max(edge, staffEdge + gap)
                : min(edge, staffEdge - gap - block);
          }
        }
        final ys = <double>{
          ?shared,
          for (int i = 0; i <= 32; i++) edge + sign * (.15 + i * .25) * s,
        };
        for (final y in ys) {
          if ((y - edge) * sign < -.00001 ||
              y < gap ||
              y + block + gap > height) {
            rejectedEdge++;
            continue;
          }
          if (y < lower + gap || y + block + gap > upperLimit) {
            rejectedMarks++;
            continue;
          }
          final distance = (below ? y - bottom : top - y - block) / s;
          if (distance > 12) {
            rejectedEdge++;
            continue;
          }
          final alignment = shared == null
              ? 0.0
              : min(5.0, (y - shared).abs() / s) *
                    (preference == Placement.aligned ? 12 : 2);
          final cost = baseCost + distance * (near ? 1.4 : .42) + alignment;
          if (winner != null && cost >= winner.score) continue;
          candidate:
          for (final dx in dxs) {
            final score = cost + dx.abs() / s * 2;
            if (winner != null && score >= winner.score) continue;
            final boxes = <Bounds>[];
            double cursor = y;
            for (final (i, shape) in shapes.indexed) {
              // Staggered heads may not share a legal x. Keep each mark
              // inside its horizontal limit while preserving vertical order.
              final anchor = group[i].anchor.x;
              final axisX = (x + dx).clamp(
                anchor - rule.offset,
                anchor + rule.offset,
              );
              final b = Bounds(
                axisX - shape.axis,
                cursor,
                shape.width,
                shape.height,
              );
              if (b.left < gap || b.right + gap > width) {
                rejectedEdge++;
                continue candidate;
              }
              if (ink.touches(b, gap)) {
                rejectedInk++;
                continue candidate;
              }
              if (fixed.touches(b, gap)) {
                rejectedMarks++;
                continue candidate;
              }
              boxes.add(b);
              cursor += shape.height + sep;
            }
            legal++;
            winner = (
              score: score,
              side: below ? 'below' : 'above',
              boxes: boxes,
              shapes: shapes,
            );
          }
        }
      }
    }
    final failure = winner != null
        ? null
        : rejectedMarks > 0
        ? Problem.layoutSpace
        : rejectedInk > 0
        ? Problem.layoutInk
        : Problem.layoutLimit;
    trace?.add({
      'group': m.group,
      'ids': [for (final a in group) a.id],
      'ink': rejectedInk,
      'occupied': rejectedMarks,
      'limits': rejectedEdge,
      'improvements': legal,
      'side': winner?.side,
      'score': winner?.score,
      'problem': failure?.name,
    });
    for (final (i, a) in group.indexed) {
      final mark = a.placed(
        winner?.boxes[i] ?? a.bounds,
        winner?.shapes[i] ?? a.glyph,
        safety: gap,
        score: winner?.score,
        direction: winner?.side,
        failure: failure,
      );
      placed[a.id] = mark;
      if (failure == null) fixed.add(mark.bounds, gap);
    }
  }
  return [for (final m in marks) placed[m.id]!];
}
