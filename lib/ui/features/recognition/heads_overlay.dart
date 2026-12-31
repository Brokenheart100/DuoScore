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
    final heads = active == null
        ? const <Json>[]
        : ref.watch(headsProvider((id, page, active))).value ?? const <Json>[];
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
        IgnorePointer(child: CustomPaint(painter: _Boxes(view, heads))),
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

class _Boxes extends CustomPainter {
  _Boxes(this.view, this.heads);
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
  }

  @override
  bool shouldRepaint(_Boxes oldDelegate) =>
      oldDelegate.view != view || oldDelegate.heads != heads;
}
