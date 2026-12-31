import 'package:flutter/material.dart';

import '../../../data/database/annotation_store.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../style.dart';
import 'annotation_model.dart';

const _names = {
  Palette.staff: '谱表配色',
  Palette.hand: '演奏手配色',
  Palette.mono: '单色',
};

class AnnotationBar extends StatelessWidget {
  const AnnotationBar({
    super.key,
    required this.configure,
    required this.model,
    required this.sheet,
    required this.issues,
    required this.jump,
    required this.locate,
    required this.review,
    required this.changeColor,
    required this.failed,
  });
  final SheetMarks? sheet;
  final AnnotationModel model;
  final List<Concern> issues;
  final ValueChanged<int> jump;
  final ValueChanged<Concern> locate;

  Future<void> showIssues(BuildContext context) async {
    final conflicts = issues
        .where((i) => i.problem.name.startsWith('layout'))
        .toList();
    bool onlyConflicts = false;
    final result = await showDialog<Concern>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final entries = onlyConflicts ? conflicts : issues;
          return AlertDialog(
            title: const Text('全谱疑点'),
            content: SizedBox(
              width: 420,
              height: 380,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilterChip(
                    label: Text('只看排版冲突 · ${conflicts.length}'),
                    selected: onlyConflicts,
                    onSelected: conflicts.isEmpty
                        ? null
                        : (v) => update(() => onlyConflicts = v),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (_, index) {
                        final item = entries[index];
                        return ListTile(
                          selected: item == model.issue,
                          title: Text(item.problem.label),
                          subtitle: Text(
                            '第 ${item.key.page} 页 · 符头 ${item.uid}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(
                            Icons.my_location_outlined,
                            size: 18,
                          ),
                          onTap: () => Navigator.pop(ctx, item),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('关闭'),
              ),
            ],
          );
        },
      ),
    );
    if (context.mounted && result != null) locate(result);
  }

  final VoidCallback? review, configure;
  final ValueChanged<Palette> changeColor;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final all = sheet?.marks ?? const <Mark>[];
    final palette = sheet?.palette ?? Palette.staff;
    final row = all
        .where((m) => m.aliases.contains(model.selected))
        .firstOrNull;
    final issue = issues.where((e) => e == model.issue).firstOrNull;
    final visible = model.visible(all);
    final conflicts = all.where((m) => m.conflict != null).length;
    Widget filter(
      String title,
      int? value,
      Iterable<int> values,
      ValueChanged<int?> select,
    ) {
      final options = values.toSet().toList()..sort();
      return PopupMenuButton<int>(
        tooltip: '筛选$title',
        initialValue: value ?? -1,
        onSelected: (v) => select(v == -1 ? null : v),
        itemBuilder: (_) => [
          PopupMenuItem(value: -1, child: Text('全部$title')),
          for (final v in options)
            PopupMenuItem(value: v, child: Text('$title $v')),
        ],
        child: _Menu(value == null ? '全部$title' : '$title $value'),
      );
    }

    final info = failed
        ? '标注读取失败，请重新打开'
        : model.hidden
        ? '原谱对照中'
        : issue != null
        ? '第 ${issue.key.page} 页 · ${issue.problem.label}'
        : row != null
        ? '${row.pitch}  →  ${row.glyph.digit.description}    谱表 ${row.staff ?? "?"} · 小节 ${row.bar ?? "?"}'
        : sheet?.job == null
        ? '识别乐谱后显示简谱'
        : '本页 ${visible.length} / ${all.length} 个标注${conflicts > 0 ? " · 冲突 $conflicts" : ""}';
    return Material(
      color: paper,
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 860;
          final controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: '按住对照原谱 (V)',
                child: Listener(
                  onPointerDown: (_) => model.compare(true),
                  onPointerUp: (_) => model.compare(false),
                  onPointerCancel: (_) => model.compare(false),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            model.hidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: teal,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '原谱',
                            style: TextStyle(
                              color: teal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: configure,
                icon: const Icon(Icons.auto_awesome_outlined, size: 17),
                label: const Text('排版'),
              ),
              filter(
                '谱表',
                model.staff,
                all.map((m) => m.staff).whereType<int>(),
                (v) => model.filter(staff: v, voice: model.voice),
              ),
              filter(
                '声部',
                model.voice,
                all.expand((m) => m.voices),
                (v) => model.filter(staff: model.staff, voice: v),
              ),
              PopupMenuButton<Palette>(
                tooltip: '标注配色',
                initialValue: palette,
                onSelected: changeColor,
                itemBuilder: (_) => [
                  for (final e in _names.entries)
                    PopupMenuItem(value: e.key, child: Text(e.value)),
                ],
                child: _Menu(_names[palette]!),
              ),
            ],
          );
          final nav = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: '上一处疑点 (Shift+F3)',
                onPressed: issues.isEmpty ? null : () => jump(-1),
                icon: const Icon(Icons.keyboard_arrow_up),
              ),
              InkWell(
                onTap: issues.isEmpty ? null : () => showIssues(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '疑点 ${issue == null ? "" : "${issues.indexOf(issue) + 1}/"}${issues.length}',
                    style: TextStyle(
                      color: issues.isEmpty ? muted : const Color(0xffa34418),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: '下一处疑点 (F3)',
                onPressed: issues.isEmpty ? null : () => jump(1),
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
              if (row?.conflict != null)
                TextButton(onPressed: configure, child: const Text('调整排版'))
              else
                TextButton(onPressed: review, child: const Text('校对所选')),
              const SizedBox(width: 6),
            ],
          );
          final status = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              info,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13,
                color: issue == null ? muted : ink,
              ),
            ),
          );
          return DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 13, color: ink),
            child: compact
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [nav, status, controls]),
                  )
                : Row(
                    children: [
                      controls,
                      Expanded(child: status),
                      nav,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        const SizedBox(width: 3),
        const Icon(Icons.expand_more, size: 16, color: muted),
      ],
    ),
  );
}
