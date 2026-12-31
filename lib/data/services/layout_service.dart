import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../../domain/engines/collision/occupancy.dart';
import '../../domain/engines/layout/adaptive.dart';
import '../../domain/engines/layout/annotations.dart';
import '../../domain/models/layout.dart';
import '../../domain/models/music.dart';
import '../../domain/use_cases/edit_marks.dart';
import '../database/workspace_database.dart';

/// Keep pixel buffers and the integral image out of the Flutter isolate.
Future<List<Mark>> solvePage(
  PageMask mask,
  double width,
  double height,
  List<Mark> marks,
  List<MusicalNote> notes,
  LayoutOptions options, {
  Layers layers = const {},
  Set<String>? targets,
  Map<String, LayoutOptions> overrides = const {},
}) => Isolate.run(() {
  if ((mask.pixelsWide - width * mask.sx).abs() > 1.01 ||
      (mask.pixelsHigh - height * mask.sy).abs() > 1.01) {
    throw const FormatException('占用图与原稿尺寸不一致');
  }
  final bytes = zlib.decode(mask.compressed);
  final ink = Occupancy(
    bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    mask.pixelsWide,
    mask.pixelsHigh,
    mask.sx,
    mask.sy,
  );
  final effective = projectMarks(marks, layers);
  final result = adaptLayout(
    marks: effective,
    notes: notes,
    ink: ink,
    width: width,
    height: height,
    options: options,
    targets: targets,
    overrides: overrides,
  );
  if (layers.isEmpty) return result;
  // Only transfer automatic placement. Never bake an inherited style, hidden
  // mark, manual anchor or split group into the recognition layer.
  final fixed = {
    for (final m in effective)
      if (m.manual || m.locked) m.group,
  };
  final moved = {
    for (final m in result)
      if (!fixed.contains(m.group) &&
          (targets == null || targets.contains(m.group)))
        m.id: m,
  };
  return [
    for (final m in marks)
      if (moved[m.id] case final next?) _automatic(m, next) else m,
  ];
});

Mark _automatic(Mark base, Mark placed) {
  final glyph = Glyph(
    base.glyph.digit,
    placed.style.containsKey('size') ? base.glyph.unit : placed.glyph.unit,
  );
  final center = placed.conflict == null ? placed.center : base.center;
  final bounds = Bounds(
    center.x - glyph.axis,
    center.y - (.55 + glyph.above) * glyph.unit,
    glyph.width,
    glyph.height,
  );
  return base.placed(
    bounds,
    glyph,
    safety: placed.clearance,
    direction: placed.side,
    score: placed.cost,
    failure: placed.conflict,
  );
}

Future<Uint8List> packRgba(Uint8List pixels) => Isolate.run(() {
  final data = Uint8List(pixels.length ~/ 4);
  for (var i = 0; i < data.length; i++) {
    final j = i * 4;
    if (pixels[j] * 299 + pixels[j + 1] * 587 + pixels[j + 2] * 114 < 240000) {
      data[i] = 1;
    }
  }
  return Uint8List.fromList(zlib.encode(data));
});
