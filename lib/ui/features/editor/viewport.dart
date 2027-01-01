import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/services/app_log.dart';
import '../../../data/services/pdf_service.dart';
import '../../../domain/page_geometry.dart';
import '../../style.dart';
import 'raster.dart';

enum FitMode { page, width, manual }

class ViewportController extends ChangeNotifier {
  ViewportController(this.geometry);
  PageGeometry geometry;
  FitMode mode = FitMode.page;
  Size size = Size.zero;
  PlaneTransform view = const PlaneTransform.view(1, Pt(0, 0));
  Pt? hit;
  bool debug = false;
  double get zoom => view.sx;

  void layout(Size next) {
    if (size == next) return;
    if (mode == FitMode.manual) {
      view = view.pan(
        Pt((next.width - size.width) / 2, (next.height - size.height) / 2),
      );
    }
    size = next;
    if (mode != FitMode.manual) _fit();
  }

  void _fit() {
    final w = max(1.0, size.width - 48) / geometry.width;
    final h = max(1.0, size.height - 48) / geometry.height;
    final scale = switch (mode) {
      FitMode.page => min(w, h),
      FitMode.width => w,
      FitMode.manual => zoom,
    };
    view = PlaneTransform.view(
      scale,
      Pt(
        (size.width - geometry.width * scale) / 2,
        max(24.0, (size.height - geometry.height * scale) / 2),
      ),
    );
  }

  void fit(FitMode next) {
    mode = next;
    _fit();
    notifyListeners();
  }

  void turn(PageGeometry next) {
    geometry = next;
    hit = null;
    _fit();
    notifyListeners();
  }

  void pan(Pt delta) {
    final next = view.origin + delta;
    final margin = min(40.0, min(size.width, size.height) / 3);
    view = PlaneTransform.view(
      zoom,
      Pt(
        next.x.clamp(margin - geometry.width * zoom, size.width - margin),
        next.y.clamp(margin - geometry.height * zoom, size.height - margin),
      ),
    );
    notifyListeners();
  }

  void scale(double value, [Pt? pivot]) {
    mode = FitMode.manual;
    view = view.atZoom(
      value.clamp(.1, 8.0),
      pivot ?? Pt(size.width / 2, size.height / 2),
    );
    pan(const Pt(0, 0));
  }

  void toggle() {
    debug = !debug;
    hit = null;
    notifyListeners();
  }

  void select(Pt local) {
    final p = view.inverse(local);
    hit =
        p.x >= 0 && p.y >= 0 && p.x <= geometry.width && p.y <= geometry.height
        ? p
        : null;
    notifyListeners();
  }
}

class PageViewport extends StatelessWidget {
  const PageViewport({
    super.key,
    required this.controller,
    required this.source,
    required this.index,
    this.log,
    this.inspect,
    this.dragStart,
    this.dragUpdate,
    this.dragEnd,
    this.dragCancel,
    this.cursor,
  });
  final ViewportController controller;
  final RasterSource source;
  final int index;
  final AppLog? log;
  final ValueChanged<Offset>? inspect, dragStart;
  final ValueChanged<DragUpdateDetails>? dragUpdate;
  final VoidCallback? dragEnd, dragCancel;

  /// Pointer cursor over the page. Defaults to grab when dragging is
  /// disabled and precise while marks are being edited.
  final MouseCursor? cursor;

  @override
  Widget build(BuildContext context) {
    final c = controller, g = c.geometry;
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final w = g.width * c.zoom, h = g.height * c.zoom;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return RepaintBoundary(
      key: const Key('preview'),
      child: Listener(
        key: const Key('canvas'),
        onPointerSignal: (event) {
          if (event is PointerScrollEvent) {
            if (HardwareKeyboard.instance.isControlPressed) {
              c.scale(
                c.zoom * pow(1.15, -event.scrollDelta.dy / 120),
                Pt(event.localPosition.dx, event.localPosition.dy),
              );
            } else {
              c.pan(Pt(-event.scrollDelta.dx, -event.scrollDelta.dy));
            }
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: dragStart == null
              ? DragStartBehavior.start
              : DragStartBehavior.down,
          onPanStart: dragStart == null
              ? null
              : (e) => dragStart!(e.localPosition),
          onPanEnd: dragEnd == null ? null : (_) => dragEnd!(),
          onPanCancel: dragCancel,
          onPanUpdate: dragUpdate ?? (e) => c.pan(Pt(e.delta.dx, e.delta.dy)),
          onTapUp: (e) {
            inspect?.call(e.localPosition);
            if (c.debug) c.select(Pt(e.localPosition.dx, e.localPosition.dy));
          },
          child: MouseRegion(
            cursor:
                cursor ??
                (dragStart == null
                    ? SystemMouseCursors.grab
                    : SystemMouseCursors.precise),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: c.view.origin.x - 12,
                  top: c.view.origin.y - 6,
                  width: w + 24,
                  height: h + 24,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: p.shadow,
                            blurRadius: dark ? 44 : 34,
                            spreadRadius: 2,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: c.view.origin.x,
                  top: c.view.origin.y,
                  width: w,
                  height: h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.page,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? .55 : .18,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: RepaintBoundary(
                      child: PageRaster(
                        source: source,
                        index: index,
                        pixels: max(1, (w * dpr).ceil()),
                        log: log,
                      ),
                    ),
                  ),
                ),
                if (c.debug)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: LocatorPainter(c.view, g.markers, c.hit),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LocatorPainter extends CustomPainter {
  LocatorPainter(this.view, this.points, this.hit);
  final PlaneTransform view;
  final List<Pt> points;
  final Pt? hit;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0xff0678ea)
      ..strokeWidth = 1.2;
    for (final p in points) {
      final t = view.forward(p);
      canvas.drawLine(Offset(t.x - 10, t.y), Offset(t.x + 10, t.y), pen);
      canvas.drawLine(Offset(t.x, t.y - 10), Offset(t.x, t.y + 10), pen);
    }
    if (hit case final p?) {
      final t = view.forward(p);
      canvas.drawCircle(
        Offset(t.x, t.y),
        7,
        pen
          ..style = PaintingStyle.stroke
          ..color = const Color(0xffff7514),
      );
    }
  }

  @override
  bool shouldRepaint(LocatorPainter oldDelegate) => true;
}
