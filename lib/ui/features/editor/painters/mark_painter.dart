import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../domain/engines/layout/annotations.dart';
import '../../../../domain/page_geometry.dart';

import '../../../../domain/engines/layout/glyph_paths.dart';

Path _path(String key) {
  final path = Path();
  bool move = true;
  for (final a in glyphPaths[key]!) {
    switch (a.length) {
      case 0:
        move = true;
      case 2:
        if (move) {
          path.moveTo(a.first, a.last);
          move = false;
        } else {
          path.lineTo(a.first, a.last);
        }
      case 4:
        path.quadraticBezierTo(a[0], a[1], a[2], a[3]);
      case 6:
        path.cubicTo(a[0], a[1], a[2], a[3], a[4], a[5]);
    }
  }
  return path;
}

final _sharp = _path('sharp'), _flat = _path('flat');
final _numbers = {for (int i = 1; i <= 7; i++) i: _path('$i')};

void paintGlyph(
  Canvas canvas,
  Glyph glyph,
  Color color, {
  String font = "DuoScore",
  bool bold = false,
}) {
  canvas.save();
  canvas.scale(glyph.unit);
  canvas.translate(0, glyph.above + .05);
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = .082
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = color;
  final d = glyph.digit;
  for (int i = 0; i < d.alter.abs(); i++) {
    canvas.drawPath(d.alter > 0 ? _sharp : _flat, pen);
    canvas.translate(.55, 0);
  }
  if (font == 'DuoScore') {
    canvas.drawPath(_numbers[d.number]!, pen..strokeWidth = bold ? .176 : .142);
  } else {
    final tp = TextPainter(
      text: TextSpan(
        text: d.number.toString(),
        style: TextStyle(
          fontFamily: font,
          fontSize: 100,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.scale(.76 / tp.width, 1 / tp.height);
    tp.paint(canvas, Offset(tp.width * .025, 0));
    canvas.restore();
    tp.dispose();
  }
  for (int i = 0; i < d.dots.abs(); i++) {
    canvas.drawCircle(
      Offset(.4, d.dots > 0 ? -.19 - .31 * i : 1.19 + .31 * i),
      .106,
      pen..style = PaintingStyle.fill,
    );
  }
  canvas.restore();
}

Rect _rect(Bounds b) => Rect.fromLTWH(b.left, b.top, b.width, b.height);

class MarkPainter extends CustomPainter {
  MarkPainter(
    this.view,
    this.marks,
    this.palette,
    this.selected,
    this.hover,
    this.problem, {
    this.more = const {},
    this.box,
  });
  final Set<String> more;
  final Bounds? box;
  final PlaneTransform view;
  final List<Mark> marks;
  final Palette palette;
  final String? selected, hover;
  final Pt? problem;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.translate(view.origin.x, view.origin.y);
    canvas.scale(view.sx, view.sy);
    for (final m in marks) {
      if (m.conflict != null) continue;
      canvas.save();
      canvas.translate(m.bounds.left, m.bounds.top);
      paintGlyph(
        canvas,
        m.glyph,
        Color(m.color(palette))
            .withValues(alpha: (m.style['opacity'] as num?)?.toDouble() ?? 1),
        font: m.style['font'] ?? 'DuoScore',
        bold: m.style['bold'] == true,
      );
      canvas.restore();
    }
    if (box != null) {
      final rect = _rect(box!);
      canvas.drawRect(rect, Paint()..color = const Color(0x23007365));
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xff007365)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2 / view.sx,
      );
    }
    if (problem case final p?) {
      canvas.drawCircle(
        Offset(p.x, p.y),
        max(6, 10 / view.sx),
        Paint()
          ..color = const Color(0xffdd671d)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 / view.sx,
      );
    }
    for (final m in marks) {
      if (m.conflict != null) continue;
      final over = m.id == hover;
      if (!over && !more.contains(m.id) && !m.aliases.contains(selected)) {
        continue;
      }
      final accent = over ? const Color(0xff007a69) : const Color(0xffb2510a);
      final pen = Paint()..strokeWidth = 1.5 / view.sx;
      final head = _rect(m.head), digit = _rect(m.bounds);
      canvas.drawLine(
        head.center,
        digit.center,
        pen..color = accent.withAlpha(125),
      );
      for (final box in [head, digit]) {
        final rect = RRect.fromRectAndRadius(
          box.inflate(1.8 / view.sx),
          Radius.circular(3 / view.sx),
        );
        canvas.drawRRect(
          rect,
          pen
            ..color = accent.withAlpha(38)
            ..style = PaintingStyle.fill,
        );
        canvas.drawRRect(
          rect,
          pen
            ..color = accent
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(MarkPainter old) =>
      more != old.more ||
      box != old.box ||
      view != old.view ||
      marks != old.marks ||
      palette != old.palette ||
      selected != old.selected ||
      hover != old.hover ||
      problem != old.problem;
}
