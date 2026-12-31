import 'dart:math';

typedef Pt = Point<double>;
typedef Box = ({double left, double bottom, double right, double top});

/// Display space is measured in physical points from the visible top left.
class PageGeometry {
  const PageGeometry(this.media, this.crop, this.rotation, {this.unit = 1});
  final Box media, crop;
  final int rotation;
  final double unit;

  double get left => max(media.left, crop.left);
  double get top => min(media.top, crop.top);
  double get _w => (min(media.right, crop.right) - left) * unit;
  double get _h => (top - max(media.bottom, crop.bottom)) * unit;
  double get width => rotation % 180 == 0 ? _w : _h;
  double get height => rotation % 180 == 0 ? _h : _w;

  Pt fromPdf(Pt p) {
    final x = (p.x - left) * unit, y = (top - p.y) * unit;
    return switch (rotation) {
      0 => Pt(x, y),
      90 => Pt(_h - y, x),
      180 => Pt(_w - x, _h - y),
      270 => Pt(y, _w - x),
      _ => throw ArgumentError.value(rotation),
    };
  }

  Pt toPdf(Pt p) {
    final (x, y) = switch (rotation) {
      0 => (p.x, p.y),
      90 => (p.y, _h - p.x),
      180 => (_w - p.x, _h - p.y),
      270 => (_w - p.y, p.x),
      _ => throw ArgumentError.value(rotation),
    };
    return Pt(left + x / unit, top - y / unit);
  }

  PlaneTransform raster(int pixelsWide, int pixelsHigh) =>
      PlaneTransform(pixelsWide / width, pixelsHigh / height);

  List<Pt> get markers {
    final d = min(24.0, min(width, height) / 4);
    return [
      Pt(d, d),
      Pt(width - d, d),
      Pt(width - d, height - d),
      Pt(d, height - d),
      Pt(width / 2, height / 2),
    ];
  }
}

class PlaneTransform {
  const PlaneTransform(this.sx, this.sy, [this.origin = const Pt(0, 0)]);
  const PlaneTransform.view(double zoom, this.origin) : sx = zoom, sy = zoom;
  final double sx, sy;
  final Pt origin;
  Pt forward(Pt p) => Pt(p.x * sx, p.y * sy) + origin;
  Pt inverse(Pt p) => Pt((p.x - origin.x) / sx, (p.y - origin.y) / sy);
  PlaneTransform atZoom(double zoom, Pt focus) =>
      PlaneTransform.view(zoom, focus - inverse(focus) * zoom);
  PlaneTransform pan(Pt delta) => PlaneTransform(sx, sy, origin + delta);
}
