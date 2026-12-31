import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/database/annotation_store.dart';
import '../../../data/database/music_store.dart';
import '../../../data/database/workspace_database.dart' show PageMask;
import '../../../data/repositories/layout_repository.dart';
import 'page_mask.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/library_repository.dart';
import '../../../domain/models/layout.dart';
import '../../style.dart';
import 'annotation_model.dart';
import 'edit_model.dart';
import '../../../data/repositories/edit_history.dart';

Future<void> configureLayout(
  BuildContext context,
  WidgetRef ref,
  Score score,
  int number,
  SheetMarks sheet,
  Mark? selected,
) async {
  final k = (workspace: score.id, page: number, job: sheet.job!);
  final store = ref.read(annotationStoreProvider);
  try {
    final rules = await store.rules(k);
    final music = await MusicStore(store.db).open(k);
    if (!context.mounted) return;
    final multiple = music.notes.any(
      (a) => music.notes.any(
        (b) =>
            a.head.system == b.head.system &&
            a.head.staff != null &&
            b.head.staff != null &&
            a.head.staff != b.head.staff,
      ),
    );
    final result = await showDialog<ReflowResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LayoutDialog(score, k, selected, rules, multiple),
    );
    if (context.mounted && result != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '已排版 ${result.pages} 页  ·  放置 ${result.placed}  ·  冲突 ${result.conflicts}  ·  保护 ${result.protected}',
            ),
          ),
        );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('无法读取排版参数 · $e')));
    }
  }
}

class _LayoutDialog extends ConsumerStatefulWidget {
  const _LayoutDialog(
    this.score,
    this.page,
    this.selected,
    this.rules,
    this.multiple,
  );
  final Score score;
  final PageKey page;
  final Mark? selected;
  final Map<String, LayoutOptions> rules;
  final bool multiple;
  @override
  ConsumerState<_LayoutDialog> createState() => _LayoutState();
}

class _LayoutState extends ConsumerState<_LayoutDialog> {
  late LayoutScope scope;
  late Placement preference;
  late bool shrink, flip;
  final fields = List.generate(4, (_) => TextEditingController());
  String? error, busy;
  @override
  void initState() {
    super.initState();
    scope = widget.selected == null ? LayoutScope.page : LayoutScope.group;
    restore();
  }

  void restore() {
    final page = widget.rules['page'] ?? const LayoutOptions();
    final o = scope == LayoutScope.group || scope == LayoutScope.measure
        ? widget.rules[widget.selected?.group] ?? page
        : page;
    preference =
        !widget.multiple &&
            [Placement.inside, Placement.outside].contains(o.preference)
        ? Placement.smart
        : o.preference;
    shrink = o.shrink;
    flip = o.flip;
    fields[0].text = o.target == 0 ? '' : o.target.toString();
    fields[1].text = o.minimum.toString();
    fields[2].text = o.gap.toString();
    fields[3].text = o.offset.toString();
  }

  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<PageMask> fallback(PageKey key) => renderMask(
    key,
    widget.score,
    ref.read(rasterProvider(widget.score.source)),
  );

  Future<void> apply() async {
    final numbers = fields
        .map((f) => double.tryParse(f.text.trim()) ?? double.nan)
        .toList();
    final options = LayoutOptions(
      preference: preference,
      target: fields.first.text.trim().isEmpty ? 0 : numbers[0],
      minimum: numbers[1],
      gap: numbers[2],
      offset: numbers[3],
      shrink: shrink,
      flip: flip,
    );
    try {
      options.validate();
      setState(() {
        error = null;
        busy = '准备排版…';
      });
      final repo = LayoutRepository(ref.read(annotationStoreProvider));
      final history = ref.read(editorProvider(widget.score.id)).history;
      final result = await history.run(
        widget.page,
        '排版',
        () => repo.reflow(
          widget.score,
          widget.page,
          scope,
          options,
          selected: widget.selected,
          loadMask: fallback,
          progress: (i, n) {
            if (mounted) setState(() => busy = '正在排版  $i / $n');
          },
        ),
        only: EditHistory.music,
        whole: scope == LayoutScope.book,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = null;
          error = e is FormatException ? e.message : '未保存 · $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final choices = LayoutScope.values.where(
      (v) => switch (v) {
        LayoutScope.group => widget.selected != null,
        LayoutScope.measure => widget.selected?.bar != null,
        _ => true,
      },
    );
    Widget number(int i, String label, String hint) => Expanded(
      child: TextField(
        controller: fields[i],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          suffixText: 'pt',
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
    return PopScope(
      canPop: busy == null,
      child: AlertDialog(
        backgroundColor: Colors.white,
        scrollable: true,
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_outlined, color: teal),
            SizedBox(width: 10),
            Text('智能排版'),
          ],
        ),
        content: SizedBox(
          width: 456,
          child: AbsorbPointer(
            absorbing: busy != null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '排版范围',
                  style: TextStyle(fontWeight: FontWeight.w600, color: ink),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  children: [
                    for (final v in choices)
                      ChoiceChip(
                        label: Text(v.label),
                        selected: scope == v,
                        onSelected: (_) => setState(() {
                          if (scope != v) {
                            scope = v;
                            restore();
                            error = null;
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Placement>(
                  initialValue: preference,
                  key: ValueKey(scope),
                  decoration: const InputDecoration(
                    labelText: '位置偏好',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final p in Placement.values)
                      if (widget.multiple ||
                          p != Placement.inside && p != Placement.outside)
                        DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (v) => setState(() => preference = v!),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    number(0, '目标字号', '自动'),
                    const SizedBox(width: 12),
                    number(1, '最小字号', '4–20'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    number(2, '安全距离', '0–6'),
                    const SizedBox(width: 12),
                    number(3, '最大水平偏移', '0–12'),
                  ],
                ),
                Wrap(
                  children: [
                    for (final i in [0, 1])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: i == 0 ? shrink : flip,
                            onChanged: (v) => setState(() {
                              if (i == 0) {
                                shrink = v!;
                              } else {
                                flip = v!;
                              }
                            }),
                          ),
                          Text(i == 0 ? '允许缩小' : '允许换边'),
                          const SizedBox(width: 14),
                        ],
                      ),
                  ],
                ),
                Text(
                  widget.selected?.conflict?.label ??
                      '目标字号留空时跟随谱线间距。锁定和人工定位的标注保留原位。',
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                if (error != null)
                  Text(
                    error!,
                    style: const TextStyle(color: Colors.deepOrange),
                  ),
                if (busy != null) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy != null ? null : () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: busy != null ? null : apply,
            child: Text(busy ?? '应用排版'),
          ),
        ],
      ),
    );
  }
}
