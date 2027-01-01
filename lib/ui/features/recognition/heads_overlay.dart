import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/page_geometry.dart';
import '../../../domain/recognition.dart';
import '../../../i18n/translations.g.dart';
import '../music/music_review.dart';
import 'recognition_model.dart';

class HeadsOverlay extends ConsumerWidget {
  const HeadsOverlay({
    super.key,
    required this.enabled,
    required this.id,
    required this.page,
    required this.view,
    required this.child,
  });
  final bool enabled;
  final String id;
  final int page;
  final PlaneTransform view;
  final Widget Function(ValueChanged<Offset> inspect) child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final active = !enabled
        ? null
        : ref
              .watch(statusesProvider(id))
              .value
              ?.where((r) => r.number == page)
              .firstOrNull
              ?.active;
    final overlay = active == null
        ? null
        : ref.watch(recognitionOverlayProvider((id, page, active))).value;
    final heads = overlay?.heads ?? const <Json>[];
    final signs = overlay == null
        ? const <Rect>[]
        : clefBounds(overlay.details, heads);
    void inspect(Offset point) {
      final p = view.inverse(Pt(point.dx, point.dy));
      final targets = heads
          .where(
            (n) => _rect(n).inflate(1 / view.sx).contains(Offset(p.x, p.y)),
          )
          .toList();
      if (targets.isEmpty) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(t.recognition.headDetailsTitle(page: page)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final n in targets)
                  SelectableText(
                    _description(n, t),
                    style: const TextStyle(height: 1.7),
                  ),
              ],
            ),
          ),
          actions: [
            if (active != null)
              FilledButton.tonal(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  reviewMusic(context, (
                    workspace: id,
                    page: page,
                    job: active,
                  ), focus: targets.first['uid']);
                },
                child: Text(t.music.reviewAction),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t.common.close),
            ),
          ],
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        child(inspect),
        IgnorePointer(
          child: CustomPaint(painter: RecognitionBoxes(view, heads, signs)),
        ),
      ],
    );
  }
}

String _description(Json n, Translations t) {
  String value(String key) =>
      n[key] == null || n[key] == '' ? t.common.unknown : n[key].toString();
  final box = (n["box"] as List).map((e) => e.toStringAsFixed(2)).join(", ");
  return [
    t.recognition.descLine1(
      pitch: value("pitch"),
      template: value("template"),
      grade: value("grade"),
    ),
    t.recognition.descSystem(
      system: value("system"),
      staff: value("staff"),
      measure: value("measure"),
    ),
    t.recognition.descVoicing(chord: value("chord"), voice: value("voice")),
    if (n['visualX'] != null || n['pdfClefX'] != null)
      t.recognition.descClefs(
        visualClef: value("visualClef"),
        pdfClef: value("pdfClef"),
      ),
    t.recognition.descEngineClef(clef: value("clef"), fifths: value("fifths")),
    t.recognition.descAccidental(
      accidental: value("accidental"),
      octaveShift: value("octaveShift"),
    ),
    t.recognition.descBox(box: box),
    'ID  ${n["uid"]}',
    '${t.recognition.descBatch(id: n["id"], batch: n["batch"])}\n',
  ].join('\n');
}

Rect _rect(Json n) {
  final b = n['box'];
  return Rect.fromLTWH(b[0], b[1], b[2], b[3]);
}

/// Drawn on top of the white PDF page, so it keeps the same color in both
/// app themes instead of following [AppPalette].
const _onPageTeal = Color(0xff116b60);

class RecognitionBoxes extends CustomPainter {
  RecognitionBoxes(this.view, this.heads, this.signs);
  final List<Rect> signs;
  final PlaneTransform view;
  final List<Json> heads;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.translate(view.origin.x, view.origin.y);
    canvas.scale(view.sx, view.sy);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25 / view.sx;
    for (final n in heads) {
      canvas.drawRect(
        _rect(n),
        pen..color = n['pitch'] == null ? Colors.deepOrange : _onPageTeal,
      );
    }
    pen
      ..color = const Color(0xff783ac5)
      ..strokeWidth = 1.75 / view.sx;
    for (final box in signs) {
      canvas.drawRect(box.inflate(1.5 / view.sx), pen);
    }
  }

  @override
  bool shouldRepaint(RecognitionBoxes oldDelegate) =>
      oldDelegate.view != view ||
      oldDelegate.heads != heads ||
      oldDelegate.signs != signs;
}

/// Engine and raster bounds are stored in page points. Older batches only
/// saved glyph origins or references from subsequent heads.
List<Rect> clefBounds(Json details, List<Json> heads) {
  final result = <Rect>[];
  void add(Rect box) {
    if (box.isFinite && !box.isEmpty && !result.any((r) => r.overlaps(box))) {
      result.add(box);
    }
  }

  for (final b in details['clefBoxes'] ?? const []) {
    if (b case [num x, num y, num w, num h]) {
      add(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      );
    }
  }
  final meta = details['meta'];
  final scale = meta?['scale'];
  if (scale is! num || scale <= 0) return result;
  void estimate(String kind, double x, double middle, double s) {
    if (kind != 'G' && kind != 'F') return;
    final treble = kind == 'G';
    add(
      Rect.fromLTWH(
        x,
        middle - (treble ? 3.2 : 2.2) * s,
        2.8 * s,
        (treble ? 7 : 3.6) * s,
      ),
    );
  }

  final seen = <(Object?, Object?, num)>{};
  for (final n in heads) {
    final spacing = n['spacing'], line = n['line'], y = n['y'];
    if (spacing is! num || spacing <= 0 || line is! num || y is! num) continue;
    final s = spacing / scale;
    final middle = y - line * s / 2;
    if (details['clefBoxes'] == null) {
      for (final (field, kind) in [
        ('visualX', 'visualClef'),
        ('clefX', 'clef'),
      ]) {
        final x = n[field];
        if (x is num && seen.add((n['system'], n['staff'], x))) {
          estimate(
            (n[kind] ?? '').toString().split('_').first,
            x.toDouble(),
            middle,
            s,
          );
        }
      }
    }
    // Vector-only signs can occur after the last head on a staff.
    for (final c in meta['clefs'] ?? const []) {
      if (c case [String kind, num x, num y]) {
        final origin = middle + (kind == 'G' ? s : -s);
        if ((origin - y).abs() <= .32 * s &&
            seen.add((n['system'], n['staff'], x))) {
          estimate(kind, x.toDouble(), middle, s);
        }
      }
    }
  }
  return result;
}
