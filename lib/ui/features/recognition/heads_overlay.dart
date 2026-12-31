import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/page_geometry.dart';
import '../../../domain/recognition.dart';
import '../../style.dart';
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
          title: Text('第 $page 页  ·  符头详情'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final n in targets)
                  SelectableText(
                    _description(n),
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
                child: const Text('音高校对'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('关闭'),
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

String _description(Json n) {
  String value(String key) =>
      n[key] == null || n[key] == '' ? '未知' : n[key].toString();
  return [
    '${value("pitch")}   ·   ${value("template")}   ·   可信度 ${value("grade")}',
    '系统 ${value("system")}   谱表 ${value("staff")}   小节 ${value("measure")}',
    '和弦 ${value("chord")}   声部 ${value("voice")}',
    '谱号 ${value("clef")}   调号升降数 ${value("fifths")}',
    '临时记号 ${value("accidental")}   八度线索 ${value("octaveShift")}',
    '符头框 ${(n["box"] as List).map((e) => e.toStringAsFixed(2)).join(", ")} pt',
    'ID  ${n["uid"]}',
    'Audiveris #${n["id"]}   批次 ${n["batch"]}\n',
  ].join('\n');
}

Rect _rect(Json n) {
  final b = n['box'];
  return Rect.fromLTWH(b[0], b[1], b[2], b[3]);
}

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
        pen..color = n['pitch'] == null ? Colors.deepOrange : teal,
      );
    }
  }

  @override
  bool shouldRepaint(_Boxes oldDelegate) =>
      oldDelegate.view != view || oldDelegate.heads != heads;
}
