import 'dart:math';
import 'dart:typed_data';

import '../layout/annotations.dart';

/// Nonzero pixels are occupied. Large inputs are conservatively pooled with OR.
class Occupancy {
  Occupancy(Uint8List pixels, int w, int h, double sx, double sy) {
    if (w <= 0 ||
        h <= 0 ||
        w * h != pixels.length ||
        sx <= 0 ||
        sy <= 0 ||
        !sx.isFinite ||
        !sy.isFinite) {
      throw const FormatException('原谱占用图与页面尺寸不一致');
    }
    final step = max(1, sqrt(w * h / 12000000).ceil());
    _width = (w + step - 1) ~/ step;
    _height = (h + step - 1) ~/ step;
    _sx = sx / step;
    _sy = sy / step;
    final stride = _width + 1;
    _sum = Uint32List(stride * (_height + 1));
    for (int y = 0; y < h; y++) {
      final start = (y ~/ step + 1) * stride + 1;
      for (int x = 0; x < w; x++) {
        if (pixels[y * w + x] != 0) _sum[start + x ~/ step] = 1;
      }
    }
    for (int y = 1; y <= _height; y++) {
      int row = 0;
      for (int i = y * stride + 1; i < (y + 1) * stride; i++) {
        row += _sum[i];
        _sum[i] = row + _sum[i - stride];
      }
    }
  }
  late final Uint32List _sum;
  late final int _width, _height;
  late final double _sx, _sy;

  bool touches(Bounds b, double safety) {
    final x0 = ((b.left - safety) * _sx).floor();
    final y0 = ((b.top - safety) * _sy).floor();
    final x1 = ((b.right + safety) * _sx).ceil();
    final y1 = ((b.bottom + safety) * _sy).ceil();
    if (x0 < 0 || y0 < 0 || x1 > _width || y1 > _height) return true;
    final a = y0 * (_width + 1), z = y1 * (_width + 1);
    return _sum[z + x1] + _sum[a + x0] != _sum[z + x0] + _sum[a + x1];
  }
}

Bounds pad(Bounds b, double r) =>
    Bounds(b.left - r, b.top - r, b.width + 2 * r, b.height + 2 * r);

/// Indexed in PDF points. Both neighbours keep their own clearance.
class Obstacles {
  final _cells = <(int, int), List<Bounds>>{};
  Iterable<(int, int)> _keys(Bounds b) sync* {
    for (int x = (b.left / 24).floor(); x <= b.right / 24; x++) {
      for (int y = (b.top / 24).floor(); y <= b.bottom / 24; y++) {
        yield (x, y);
      }
    }
  }

  void add(Bounds b, double gap) {
    final box = pad(b, gap);
    for (final key in _keys(box)) {
      (_cells[key] ??= []).add(box);
    }
  }

  bool touches(Bounds b, double gap) {
    final box = pad(b, gap);
    for (final key in _keys(box)) {
      if (_cells[key]?.any(box.intersects) ?? false) return true;
    }
    return false;
  }
}
