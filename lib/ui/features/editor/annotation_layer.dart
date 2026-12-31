import 'package:flutter/material.dart';

import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/page_geometry.dart';
import 'painters/mark_painter.dart';

class AnnotationLayer extends StatefulWidget {
  const AnnotationLayer({
    super.key,
    required this.view,
    required this.marks,
    required this.palette,
    required this.selected,
    required this.problem,
    required this.child,
    this.more = const {},
    this.box,
  });
  final PlaneTransform view;
  final List<Mark> marks;
  final Palette palette;
  final String? selected;
  final Pt? problem;
  final Widget child;
  final Set<String> more;
  final Bounds? box;
  @override
  State<AnnotationLayer> createState() => _LayerState();
}

class _LayerState extends State<AnnotationLayer> {
  Offset? pointer;
  String? hit(Offset? pos) => pos == null
      ? null
      : hitTestMarks(widget.marks, widget.view.inverse(Pt(pos.dx, pos.dy)))?.id;
  @override
  Widget build(BuildContext context) {
    final hover = hit(pointer);
    return MouseRegion(
      onHover: (e) {
        pointer = e.localPosition;
        if (hit(pointer) != hover) setState(() {});
      },
      onExit: (_) => setState(() => pointer = null),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                key: const Key('marks'),
                painter: MarkPainter(
                  widget.view,
                  widget.marks,
                  widget.palette,
                  widget.selected,
                  hover,
                  widget.problem,
                  more: widget.more,
                  box: widget.box,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
