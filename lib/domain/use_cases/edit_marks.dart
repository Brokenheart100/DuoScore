import 'dart:math';

import '../engines/layout/annotations.dart';
import '../models/music.dart';
import '../page_geometry.dart';
import '../recognition.dart';

typedef Layers = Map<String, Json>;

enum StyleScope {
  defaults('默认'),
  project('工程'),
  page('页面'),
  staff('谱表'),
  measure('小节'),
  group('标注组'),
  note('单个标注');

  const StyleScope(this.label);
  final String label;
  String key(Mark m) => switch (this) {
    StyleScope.staff => 'staff/${m.staff}',
    StyleScope.measure => 'bar/${m.bar}',
    StyleScope.group => 'group/${m.group}',
    StyleScope.note => 'note/${m.id}',
    _ => name,
  };
  bool get shared => this == defaults || this == project;
}

const styleFields = {'font', 'size', 'bold', 'color', 'opacity', 'gap'};
const fonts = ['DuoScore', 'Segoe UI', 'Georgia', 'Consolas'];

Json merged(Json value, Json patch) =>
    {...value, ...patch}..removeWhere((_, v) => v == null);

/// Geometry and appearance are derived from the automatic layer. Removing
/// an override therefore restores the current automatic value without drift.
List<Mark> projectMarks(List<Mark> base, Layers layers) {
  if (layers.isEmpty) return base;
  final result = <Mark>[];
  final groups = <String, List<int>>{};
  for (final original in base) {
    final edit = layers['note/${original.id}'] ?? const <String, dynamic>{};
    if (edit['deleted'] == true) continue;
    final group = edit['group'] ?? original.group;
    final order = edit['ordinal'] ?? original.ordinal;
    final frozen = edit['frozen'];
    final style = <String, dynamic>{};
    for (final scope in StyleScope.values) {
      final key = scope == StyleScope.group
          ? 'group/$group'
          : scope.key(original);
      final attrs = layers[key];
      if (attrs != null) {
        for (final field in styleFields) {
          if (attrs.containsKey(field)) style[field] = attrs[field];
        }
      }
    }
    final d = original.glyph.digit;
    final digit = Digit(
      edit['number'] ?? d.number,
      edit['alter'] ?? d.alter,
      edit['dots'] ?? d.dots,
    );
    final g = Glyph(
      digit,
      (style['size'] as num?)?.toDouble() ?? original.glyph.unit,
    );
    final x = (edit['x'] as num?)?.toDouble() ?? original.center.x;
    final y = (edit['y'] as num?)?.toDouble() ?? original.center.y;
    final positioned = edit.containsKey('x');
    final row = original.toJson();
    if (positioned) row.remove('conflict');
    if (frozen != null) {
      final f = Mark.fromJson(frozen);
      result.add(
        Mark.fromJson({
          ...f.toJson(),
          'locked': true,
          'stable': edit['stable'] ?? f.stableId,
          'id': original.id,
          'head': row['head'],
          'aliases': original.aliases,
          'mismatch':
              f.pitch != original.pitch ||
              f.glyph.digit.description != digit.description,
        }),
      );
    } else {
      result.add(
        Mark.fromJson({
          ...row,
          'group': group,
          'ordinal': order,
          'digit': digit.toJson(),
          'unit': g.unit,
          'bounds': [
            x - g.axis,
            y - (.55 + g.above) * g.unit,
            g.width,
            g.height,
          ],
          'manual': positioned || original.manual,
          'hand': edit['hand'] ?? original.hand,
          'style': style,
          'stable': edit['stable'] ?? original.id,
        }),
      );
    }
    (groups[group] ??= []).add(result.length - 1);
  }
  for (final indices in groups.values) {
    if (indices.length < 2) continue;
    indices.sort((a, b) => result[a].ordinal.compareTo(result[b].ordinal));
    for (int i = 1; i < indices.length; i++) {
      final prev = result[indices[i - 1]], m = result[indices[i]];
      final gap = m.style['gap'] ?? prev.style['gap'];
      if (gap == null || m.locked || m.manual) continue;
      result[indices[i]] = moveTo(
        m,
        Pt(m.center.x, prev.bounds.bottom + gap + (m.center.y - m.bounds.top)),
        manual: false,
      );
    }
  }
  return result;
}

Mark moveTo(Mark m, Pt p, {bool manual = true}) => Mark.fromJson({
  ...m.toJson(),
  'manual': manual,
  'bounds': [
    p.x - m.glyph.axis,
    p.y - (.55 + m.glyph.above) * m.glyph.unit,
    m.bounds.width,
    m.bounds.height,
  ],
});

enum ToolAction {
  alignX,
  alignY,
  spaceX,
  spaceY,
  merge,
  split,
  lock,
  unlock,
  delete,
  restore,
  clearDigit,
}

Map<String, Json> transformMarks(
  List<Mark> selection,
  ToolAction action,
  Palette palette,
) {
  final rows = selection
      .where((m) => !m.locked || action == ToolAction.unlock)
      .toList();
  final horizontal = action == ToolAction.alignX || action == ToolAction.spaceX;
  final space = action == ToolAction.spaceX || action == ToolAction.spaceY;
  double axis(Mark m) => horizontal ? m.center.x : m.center.y;
  if (rows.isEmpty) return {};
  if (space) rows.sort((a, b) => axis(a).compareTo(axis(b)));
  if (action == ToolAction.merge) {
    rows.sort(
      (a, b) =>
          Pitch.parse(b.pitch).chromatic
              .compareTo(Pitch.parse(a.pitch).chromatic),
    );
  }
  final group = 'manual/${rows.first.stableId}';
  final changes = <String, Json>{};
  for (final (i, m) in rows.indexed) {
    final dest =
        axis(rows.first) +
        (space
            ? (axis(rows.last) - axis(rows.first)) * i / max(1, rows.length - 1)
            : 0);
    changes[m.id] = switch (action) {
      ToolAction.lock => {
        'frozen': {
          ...m.toJson(),
          'style': {...m.style, 'color': m.color(palette)},
        },
      },
      ToolAction.unlock => {'frozen': null},
      ToolAction.delete => {'deleted': true},
      ToolAction.restore => {'x': null, 'y': null},
      ToolAction.clearDigit => {'number': null, 'dots': null, 'alter': null},
      ToolAction.merge => {'group': group, 'ordinal': i},
      ToolAction.split => {'group': 'single/${m.stableId}', 'ordinal': 0},
      _ => {
        'x': horizontal ? dest : m.center.x,
        'y': horizontal ? m.center.y : dest,
      },
    };
  }
  return changes;
}

Pt snappedDelta(
  Iterable<Mark> page,
  List<Mark> selection,
  Pt delta,
  double tolerance,
) {
  if (selection.isEmpty) return delta;
  final ids = selection.map((m) => m.id).toSet();
  final a = selection.first, p = a.center + delta;
  var dx = tolerance, dy = tolerance;
  for (final t in [
    a.anchor,
    for (final b in page)
      if (!ids.contains(b.id)) b.center,
  ]) {
    if ((t.x - p.x).abs() < dx.abs()) dx = t.x - p.x;
    if ((t.y - p.y).abs() < dy.abs()) dy = t.y - p.y;
  }
  return delta + Pt(dx == tolerance ? 0 : dx, dy == tolerance ? 0 : dy);
}
