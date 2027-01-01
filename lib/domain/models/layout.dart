import '../recognition.dart';

enum Placement {
  smart('统一下方，八向避让'),
  below('下方优先'),
  above('上方优先'),
  inside('内侧'),
  outside('外侧'),
  aligned('统一基线'),
  close('紧贴音符');

  const Placement(this.label);
  final String label;
}

enum LayoutScope {
  group('所选组'),
  measure('所在小节'),
  page('当前页'),
  book('全谱');

  const LayoutScope(this.label);
  final String label;
}

class LayoutOptions {
  const LayoutOptions({
    this.preference = Placement.smart,
    this.target = 0,
    this.minimum = 5,
    this.gap = .65,
    double? offset,
    this.shrink = true,
    this.flip = true,
  }) : offset = offset ?? (preference == Placement.smart ? 10 : 2);
  final Placement preference;

  /// Zero selects a size relative to the local staff spacing.
  final double target, minimum, gap, offset;
  final bool shrink, flip;
  static const version = 1;
  void validate() {
    if (![target, minimum, gap, offset].every((v) => v.isFinite) ||
        minimum < 4 ||
        minimum > 20 ||
        target != 0 && (target < minimum || target > 24) ||
        gap < 0 ||
        gap > 6 ||
        offset < 0 ||
        offset > 12) {
      throw const FormatException('请检查字号下限、安全距离及水平偏移');
    }
  }

  Json toJson() => {
    'version': version,
    'preference': preference.name,
    'target': target,
    'minimum': minimum,
    'gap': gap,
    'offset': offset,
    'shrink': shrink,
    'flip': flip,
  };
  factory LayoutOptions.fromJson(Json j) {
    if (j['version'] != version) throw const FormatException('排版参数版本不兼容');
    return LayoutOptions(
      preference: Placement.values.byName(j['preference']),
      target: (j['target'] as num).toDouble(),
      minimum: (j['minimum'] as num).toDouble(),
      gap: (j['gap'] as num).toDouble(),
      offset: (j['offset'] as num).toDouble(),
      shrink: j['shrink'],
      flip: j['flip'],
    )..validate();
  }
}
