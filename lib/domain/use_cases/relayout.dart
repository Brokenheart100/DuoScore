import '../models/layout.dart';
import '../engines/layout/annotations.dart';

/// Select complete groups, including simultaneous members on a different staff.
Set<String> scopeGroups(List<Mark> marks, LayoutScope scope, Mark? selected) {
  if (scope == LayoutScope.page || scope == LayoutScope.book) {
    return marks.map((m) => m.group).toSet();
  }
  if (selected == null || !marks.any((m) => m.id == selected.id)) {
    throw StateError('请先选择标注');
  }
  if (scope == LayoutScope.group) return {selected.group};
  if (selected.bar == null) throw StateError('无法确定所选小节');
  return {
    for (final m in marks)
      if (m.bar == selected.bar) m.group,
  };
}
