import 'package:flutter/material.dart';

import '../../../data/database/annotation_store.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../i18n/translations.g.dart';
import '../../labels.dart';
import '../../style.dart';
import 'annotation_model.dart';

Map<Palette, String> _names(Translations t) => {
  Palette.staff: t.reader.annotations.paletteStaff,
  Palette.hand: t.reader.annotations.paletteHand,
  Palette.mono: t.reader.annotations.paletteMono,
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
    final t = context.t;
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
            title: Text(t.reader.annotations.allIssuesTitle),
            content: SizedBox(
              width: 420,
              height: 380,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilterChip(
                    label: Text(
                      t.reader.annotations.onlyConflicts(
                        count: conflicts.length,
                      ),
                    ),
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
                          title: Text(problemLabel(item.problem, t)),
                          subtitle: Text(
                            t.reader.annotations.issueLocation(
                              page: item.key.page,
                              uid: item.uid,
                            ),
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
                child: Text(t.common.close),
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
    final p = context.colors;
    final t = context.t;
    final all = sheet?.marks ?? const <Mark>[];
    final palette = sheet?.palette ?? Palette.staff;
    final names = _names(t);
    final row = all
        .where((m) => m.aliases.contains(model.selected))
        .firstOrNull;
    final issue = issues.where((e) => e == model.issue).firstOrNull;
    final visible = model.visible(all);
    final conflicts = all.where((m) => m.conflict != null).length;
    Widget filter(
      String tooltip,
      String allLabel,
      String Function(int) valueLabel,
      int? value,
      Iterable<int> values,
      ValueChanged<int?> select,
    ) {
      final options = values.toSet().toList()..sort();
      return PopupMenuButton<int>(
        tooltip: tooltip,
        initialValue: value ?? -1,
        onSelected: (v) => select(v == -1 ? null : v),
        itemBuilder: (_) => [
          PopupMenuItem(value: -1, child: Text(allLabel)),
          for (final v in options)
            PopupMenuItem(value: v, child: Text(valueLabel(v))),
        ],
        child: _Menu(value == null ? allLabel : valueLabel(value)),
      );
    }

    final info = failed
        ? t.reader.annotations.loadFailed
        : model.hidden
        ? t.reader.annotations.comparing
        : issue != null
        ? t.reader.annotations.issueStatus(
            page: issue.key.page,
            label: problemLabel(issue.problem, t),
          )
        : row != null
        ? t.reader.annotations.rowStatus(
            pitch: row.pitch,
            digit: digitLabel(row.glyph.digit, t),
            staff: row.staff ?? '?',
            bar: row.bar ?? '?',
          )
        : sheet?.job == null
        ? t.reader.annotations.recognizeHint
        : conflicts > 0
        ? t.reader.annotations.pageMarksConflicts(
            visible: visible.length,
            total: all.length,
            conflicts: conflicts,
          )
        : t.reader.annotations.pageMarks(
            visible: visible.length,
            total: all.length,
          );
    return Material(
      color: p.paper,
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 860;
          final controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: t.reader.annotations.holdCompare,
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
                            color: p.teal,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            t.reader.annotations.original,
                            style: TextStyle(
                              color: p.teal,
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
                label: Text(t.reader.annotations.layout),
              ),
              filter(
                t.reader.annotations.filterStaff,
                t.reader.annotations.allStaff,
                (v) => t.reader.annotations.staffValue(value: v),
                model.staff,
                all.map((m) => m.staff).whereType<int>(),
                (v) => model.filter(staff: v, voice: model.voice),
              ),
              filter(
                t.reader.annotations.filterVoice,
                t.reader.annotations.allVoice,
                (v) => t.reader.annotations.voiceValue(value: v),
                model.voice,
                all.expand((m) => m.voices),
                (v) => model.filter(staff: model.staff, voice: v),
              ),
              PopupMenuButton<Palette>(
                tooltip: t.reader.annotations.paletteTooltip,
                initialValue: palette,
                onSelected: changeColor,
                itemBuilder: (_) => [
                  for (final e in names.entries)
                    PopupMenuItem(value: e.key, child: Text(e.value)),
                ],
                child: _Menu(names[palette]!),
              ),
            ],
          );
          final nav = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: t.reader.annotations.previousIssue,
                onPressed: issues.isEmpty ? null : () => jump(-1),
                icon: const Icon(Icons.keyboard_arrow_up),
              ),
              InkWell(
                onTap: issues.isEmpty ? null : () => showIssues(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    issue == null
                        ? t.reader.annotations.issueCount(total: issues.length)
                        : t.reader.annotations.issueCounter(
                            current: issues.indexOf(issue) + 1,
                            total: issues.length,
                          ),
                    style: TextStyle(
                      color: issues.isEmpty ? p.muted : p.warning,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: t.reader.annotations.nextIssue,
                onPressed: issues.isEmpty ? null : () => jump(1),
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
              if (row?.conflict != null)
                TextButton(
                  onPressed: configure,
                  child: Text(t.reader.annotations.adjustLayout),
                )
              else
                TextButton(
                  onPressed: review,
                  child: Text(t.reader.annotations.reviewSelected),
                ),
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
                color: issue == null ? p.muted : p.ink,
              ),
            ),
          );
          return DefaultTextStyle.merge(
            style: TextStyle(fontSize: 13, color: p.ink),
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
        Icon(Icons.expand_more, size: 16, color: context.colors.muted),
      ],
    ),
  );
}
