import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/music_store.dart';
import '../../../data/repositories/editor.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/models/music.dart';
import '../../../domain/recognition.dart';
import '../../../domain/use_cases/edit_marks.dart';
import '../../style.dart';
import 'edit_model.dart';
import 'annotation_model.dart';

Future<String?> askValue(
  BuildContext context,
  String title,
  String initial, {
  String? hint,
}) async {
  var value = initial;
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextFormField(
        autofocus: true,
        initialValue: initial,
        decoration: InputDecoration(helperText: hint),
        onChanged: (v) => value = v,
        onFieldSubmitted: (v) => Navigator.pop(ctx, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, value.trim()),
          child: const Text('确定'),
        ),
      ],
    ),
  );
}

Future<void> previewMerge(
  BuildContext context,
  Editor editor,
  int page,
  String batch,
) async {
  try {
    final v = await editor.preview(page, batch);
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('合并预览 · 第 $page 页'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '自动迁移 ${v.bound} 项　待确认 ${v.pending} 项',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: teal,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('确认后切换识别批次。待确认项可在编辑面板找回或改绑。'),
                const Divider(),
                for (final r in v.edits.entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '谱表 ${r.value["old"]["staff"]} · 小节 ${r.value["old"]["measure"]} · ${r.value["mark"]?["pitch"] ?? "待校对"}',
                    ),
                    subtitle: Text(
                      '${r.key} → ${v.plan.matched[r.key] ?? r.value["reason"]}',
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认合并'),
          ),
        ],
      ),
    );
    if (ok == true) await editor.confirm(v);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('未合并 · $e')));
    }
  }
}

class EditPanel extends ConsumerStatefulWidget {
  const EditPanel({
    super.key,
    required this.page,
    required this.model,
    required this.rows,
    required this.palette,
    required this.submit,
    required this.turn,
    required this.close,
  });
  final PageKey page;
  final EditModel model;
  final List<Mark> rows;
  final Palette palette;
  final Submit submit;
  final ValueChanged<int> turn;
  final VoidCallback close;
  @override
  ConsumerState<EditPanel> createState() => _EditPanelState();
}

class _EditPanelState extends ConsumerState<EditPanel> {
  StyleScope scope = StyleScope.note;
  @override
  Widget build(BuildContext context) {
    final k = widget.page, model = widget.model, rows = widget.rows;
    final first = rows.firstOrNull;
    final sheet = ref.watch(sheetProvider((k.workspace, k.page))).value;
    final group =
        sheet?.marks
            .where((m) => m.group == first?.group)
            .map((m) => m.id)
            .toSet() ??
        <String>{};
    final editor = ref.watch(editorProvider(k.workspace));
    final pending = ref.watch(unboundProvider(k.workspace)).value ?? [];
    final records = ref.watch(editLayersProvider(k)).value ?? [];
    final layers = {
      for (final r in records) r.element: jsonDecode(r.payload) as Json,
    };
    final presets = layers.keys.where((key) => key.startsWith('preset/'));
    final check = ref.watch(warningsProvider(k));
    final warnings = check.value ?? {};
    final frozen = rows.any((m) => m.locked);
    final st = first?.style ?? <String, dynamic>{};
    final patch = first == null ? null : layers['note/${first.id}'];
    final submit = widget.submit;
    void change(Json value) => submit(
      () => editor.patch(k, '修改标注', {for (final m in rows) m.id: value}),
    );
    void style(Json value) => submit(() => editor.style(k, scope, rows, value));
    void action(ToolAction value) => submit(
      () => editor.patch(
        k,
        value.name,
        transformMarks(rows, value, widget.palette),
      ),
    );
    void number(
      String label,
      String field,
      double initial,
      double min,
      double max,
    ) async {
      final s = await askValue(
        context,
        label,
        initial.toStringAsFixed(2),
        hint: '$min – $max',
      );
      if (s == null || !context.mounted) return;
      final v = double.tryParse(s);
      if (v == null || !v.isFinite || v < min || v > max) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('数值超出可用范围')));
        return;
      }
      style({field: v});
    }

    Widget button(String label, VoidCallback? press) => OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        visualDensity: VisualDensity.compact,
        minimumSize: const Size(40, 36),
      ),
      onPressed: press,
      child: Text(label),
    );
    Widget section(String text) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, color: ink),
      ),
    );
    Widget menu<T>(
      String label,
      Map<T, String> items,
      ValueChanged<T> choose,
    ) => PopupMenuButton<T>(
      tooltip: label,
      onSelected: choose,
      itemBuilder: (_) => [
        for (final e in items.entries)
          PopupMenuItem(value: e.key, child: Text(e.value)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(color: teal, fontWeight: FontWeight.w600),
            ),
            const Icon(Icons.expand_more, size: 16, color: teal),
          ],
        ),
      ),
    );
    final currentColor = first?.color(widget.palette) ?? 0xff155bb1;
    return Material(
      color: paper,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '编辑 · 已选 ${rows.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: '撤销',
                onPressed: editor.history.canUndo
                    ? () => submit(editor.history.undo)
                    : null,
                icon: const Icon(Icons.undo, size: 19),
              ),
              IconButton(
                tooltip: '重做',
                onPressed: editor.history.canRedo
                    ? () => submit(editor.history.redo)
                    : null,
                icon: const Icon(Icons.redo, size: 19),
              ),
              IconButton(
                tooltip: '结束编辑',
                onPressed: widget.close,
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
              children: [
                if (check.hasError) const Text('冲突检查未完成，请重新打开编辑器'),
                if (warnings.isNotEmpty)
                  Text(
                    '${warnings.length} 处可能重叠或越界，已保留位置',
                    style: const TextStyle(color: Colors.deepOrange),
                  ),
                Row(
                  children: [
                    button(
                      model.adding ? '取消补漏' : '补漏',
                      () => setState(() => model.adding = !model.adding),
                    ),
                    const Spacer(),
                    const Text('吸附'),
                    Switch(
                      value: model.snap,
                      onChanged: (v) => setState(() => model.snap = v),
                    ),
                  ],
                ),
                Text(
                  model.adding
                      ? '点击遗漏的符头并输入实际音高。'
                      : '拖动空白处框选，Ctrl 加选。按住空格拖动平移。',
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
                if (pending.isNotEmpty) ...[
                  section('待确认修改 · ${pending.length}'),
                  for (final r in pending)
                    Builder(
                      builder: (_) {
                        final d = jsonDecode(r.payload);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '第 ${r.number} 页 · ${d["mark"]?["pitch"] ?? "未知"} · ${d["reason"] ?? "待核对"}',
                            ),
                            Text(
                              '原位置 (${d["old"]["x"]}, ${d["old"]["y"]})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                            if (r.number != k.page)
                              button('前往原页', () => widget.turn(r.number - 1))
                            else
                              Wrap(
                                spacing: 6,
                                children: [
                                  button(
                                    '独立找回',
                                    () => submit(
                                      () =>
                                          editor.resolve(k, r, discard: false),
                                    ),
                                  ),
                                  button(
                                    '改绑所选',
                                    rows.length != 1
                                        ? null
                                        : () => submit(
                                            () => editor.resolve(
                                              k,
                                              r,
                                              target: first,
                                              discard: false,
                                            ),
                                          ),
                                  ),
                                  button('放弃', () async {
                                    final yes = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('放弃这项修改？'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: const Text('取消'),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('确认放弃'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (yes == true) {
                                      await submit(
                                        () =>
                                            editor.resolve(k, r, discard: true),
                                      );
                                    }
                                  }),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                ],
                if (first != null) ...[
                  section(
                    '${first.pitch}  →  ${first.glyph.digit.description}   ·   谱表 ${first.staff ?? "?"} / 小节 ${first.bar ?? "?"}',
                  ),
                  Text(
                    '第 ${k.page} 页 · ${first.locked
                        ? "已锁定"
                        : first.manual
                        ? "人工定位"
                        : patch != null
                        ? "人工覆盖"
                        : "自动标注"}',
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                  if (rows.any((m) => m.mismatch))
                    const Text(
                      '锁定内容与当前音乐结果不同',
                      style: TextStyle(color: Colors.deepOrange),
                    ),
                  Wrap(
                    spacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      button(
                        frozen ? '解锁' : '锁定',
                        () => action(
                          frozen ? ToolAction.unlock : ToolAction.lock,
                        ),
                      ),
                      button(
                        '删除',
                        frozen ? null : () => action(ToolAction.delete),
                      ),
                      button(
                        '自动位置',
                        frozen ? null : () => action(ToolAction.restore),
                      ),
                      if (!frozen) ...[
                        if (group.length > 1)
                          button('选择整组', () => model.selectSet(group)),
                        menu('数字', {
                          for (int i = 1; i <= 7; i++) i: '$i',
                        }, (v) => change({'number': v})),
                        menu('八度点', {
                          for (int i = -4; i <= 4; i++)
                            i: i == 0
                                ? '无点'
                                : i > 0
                                ? '上 $i 点'
                                : '下 ${-i} 点',
                        }, (v) => change({'dots': v})),
                        menu('演奏手', const {
                          'left': '左手',
                          'right': '右手',
                          'auto': '自动',
                        }, (v) => change({'hand': v == 'auto' ? null : v})),
                        button('恢复唱名', () => action(ToolAction.clearDigit)),
                        button(
                          '升八度',
                          rows.length == 1
                              ? () => submit(() async {
                                  final p = await MusicStore(editor.db).open(k);
                                  await editor.music(
                                    p,
                                    MusicEdit.pitch(
                                      first.id,
                                      Pitch.parse(first.pitch)
                                          .shift(1)
                                          .toString(),
                                    ),
                                  );
                                })
                              : null,
                        ),
                        button(
                          '降八度',
                          rows.length == 1
                              ? () => submit(() async {
                                  final p = await MusicStore(editor.db).open(k);
                                  await editor.music(
                                    p,
                                    MusicEdit.pitch(
                                      first.id,
                                      Pitch.parse(first.pitch)
                                          .shift(-1)
                                          .toString(),
                                    ),
                                  );
                                })
                              : null,
                        ),
                      ],
                    ],
                  ),
                  if (!frozen) ...[
                    section('位置与分组'),
                    Wrap(
                      spacing: 5,
                      children: [
                        for (final e in const {
                          ToolAction.alignY: '水平对齐',
                          ToolAction.alignX: '垂直对齐',
                          ToolAction.spaceX: '横向等距',
                          ToolAction.spaceY: '纵向等距',
                          ToolAction.merge: '合并组',
                          ToolAction.split: '拆分组',
                        }.entries)
                          button(
                            e.value,
                            rows.length < 2 && e.key != ToolAction.split
                                ? null
                                : () => action(e.key),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        section('样式范围'),
                        const Spacer(),
                        menu(scope.label, {
                          for (final s in StyleScope.values) s: s.label,
                        }, (s) => setState(() => scope = s)),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        menu<String>(st['font'] ?? fonts.first, {
                          for (final f in fonts) f: f,
                        }, (v) => style({'font': v})),
                        button(
                          '${first.glyph.unit.toStringAsFixed(1)} pt',
                          () => number('字号', 'size', first.glyph.unit, 3, 96),
                        ),
                        button(
                          st['bold'] == true ? '常规' : '加粗',
                          () => style({'bold': st['bold'] != true}),
                        ),
                        button(
                          '透明度',
                          () => number(
                            '不透明度',
                            'opacity',
                            st['opacity'] ?? 1.0,
                            .05,
                            1,
                          ),
                        ),
                        button(
                          '组内间距',
                          () => number('组内间距', 'gap', st['gap'] ?? 1.0, 0, 24),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 7,
                      children: [
                        for (final color in [
                          0xff253344,
                          ...staffColors,
                          0xffc22446,
                          0xffad7900,
                        ])
                          IconButton(
                            tooltip: '#${color.toRadixString(16).substring(2)}',
                            iconSize: 23,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => style({'color': color}),
                            icon: Icon(
                              currentColor == color
                                  ? Icons.check_circle
                                  : Icons.circle,
                              color: Color(color),
                            ),
                          ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        menu(
                          '恢复继承',
                          const {
                            'color': '颜色',
                            'size': '字号',
                            'font': '字体',
                            'bold': '粗细',
                            'opacity': '透明度',
                            'gap': '组内间距',
                            'all': '全部样式',
                          },
                          (v) {
                            if (v == 'all') {
                              submit(
                                () => editor.style(
                                  k,
                                  scope,
                                  rows,
                                  {},
                                  clear: true,
                                ),
                              );
                            } else {
                              style({v: null});
                            }
                          },
                        ),
                        button('保存预设', () async {
                          final name = await askValue(context, '预设名称', '');
                          if (name != null) {
                            await submit(
                              () => editor.preset(k, name, {
                                'font': fonts.first,
                                'color': currentColor,
                                'size': first.glyph.unit,
                                'bold': false,
                                'opacity': 1.0,
                                ...st,
                              }),
                            );
                          }
                        }),
                        if (presets.isNotEmpty)
                          menu('套用预设', {
                            for (final p in presets) p: p.substring(7),
                          }, (p) => style(layers[p]!)),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
