import 'dart:math';

import '../layout/annotations.dart';
import '../../models/music.dart';

typedef MatchPlan = ({
  Map<String, String> matched,
  Map<String, String> unresolved,
});

/// Deliberately conservative: pitch cannot resolve two overlapping heads.
/// Require a mutual unique neighbourhood and unchanged chord membership.
MatchPlan reconcile(List<Head> old, List<Head> fresh) {
  final hits = <String, List<Head>>{}, owners = <String, int>{};
  final matched = <String, String>{}, unresolved = <String, String>{};
  String? chord(Head h) => h.data['chord'] == null || h.data['chord'] == ''
      ? null
      : '${h.system}/${h.data["chord"]}';
  for (final a in old) {
    final options = <Head>[];
    for (final b in fresh) {
      if (a.staff == null ||
          a.staff != b.staff ||
          a.system != b.system ||
          a.bar != b.bar) {
        continue;
      }
      final r = .55 * min(staffSpacing(a), staffSpacing(b));
      final x = a.x - b.x, y = a.data['y'] - b.data['y'];
      if (x * x + y * y <= r * r) {
        options.add(b);
        owners[b.id] = (owners[b.id] ?? 0) + 1;
      }
    }
    hits[a.id] = options;
  }
  for (final a in old) {
    final candidates = hits[a.id]!;
    if (candidates.isEmpty) {
      unresolved[a.id] = '符头消失或谱表、小节已变';
      continue;
    }
    if (candidates.length != 1 || owners[candidates.single.id] != 1) {
      unresolved[a.id] = '近邻歧义';
      continue;
    }
    final b = candidates.single;
    if (a.degree != b.degree ||
        a.data['alter'] != b.data['alter'] ||
        a.voice != b.voice) {
      unresolved[a.id] = '音高或声部改变';
      continue;
    }
    matched[a.id] = b.id;
  }
  final firstPass = Map.of(matched);
  for (final a in old) {
    final uid = firstPass[a.id];
    if (uid == null) continue;
    final b = hits[a.id]!.single;
    if (chord(a) == null && chord(b) == null) continue;
    final before = old
        .where((h) => chord(a) == null ? h.id == a.id : chord(h) == chord(a))
        .map((h) => firstPass[h.id])
        .toSet();
    final after = fresh
        .where((h) => chord(b) == null ? h.id == b.id : chord(h) == chord(b))
        .map((h) => h.id)
        .toSet();
    if (before.length != after.length || !before.containsAll(after)) {
      matched.remove(a.id);
      unresolved[a.id] = '和弦拆分或合并';
    }
  }
  return (matched: matched, unresolved: unresolved);
}
