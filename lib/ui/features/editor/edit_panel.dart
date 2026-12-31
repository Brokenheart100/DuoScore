import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/database/music_store.dart';
import '../../../data/repositories/editor.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/models/music.dart';
import '../../../domain/recognition.dart';
import '../../../domain/use_cases/edit_marks.dart';
import '../../../i18n/translations.g.dart';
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
    builder: (ctx) {
      final t = ctx.t;
      return AlertDialog(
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
            child: Text(t.common.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value.trim()),
            child: Text(t.common.ok),
          ),
        ],
      );
    },
  );
}

Future<void> previewMerge(
  BuildContext context,
  Editor editor,
  int page,
  String batch,
) async {
  final log = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(logProvider);
  try {
    final v = await editor.preview(page, batch);
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final t = ctx.t;
        final p = ctx.colors;
        return AlertDialog(
          title: Text(t.editor.merge.title(page: page)),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.editor.merge.summary(bound: v.bound, pending: v.pending),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: p.teal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(t.editor.merge.notice),
                  const Divider(),
                  for (final r in v.edits.entries)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        t.editor.merge.row(
                          staff: r.value["old"]["staff"],
                          measure: r.value["old"]["measure"],
                          pitch:
                              r.value["mark"]?["pitch"] ??
                              t.editor.merge.pendingPitch,
                        ),
                      ),
                      subtitle: Text(
                        '${r.key} → ${v.plan.matched[r.key] ?? _reasonLabel(r.value["reason"] as String?, t)}',
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.common.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.editor.merge.confirm),
            ),
          ],
        );
      },
    );
    if (ok == true) await editor.confirm(v);
  } catch (e, st) {
    log.warning(
      'editor.merge_failed',
      '合并预览或确认失败',
      data: {'page': page, 'batch': batch},
      error: e,
      stackTrace: st,
    );
    if (context.mounted) {
      final t = context.t;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.editor.merge.failed(error: e))));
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
    final p = context.colors;
    final t = context.t;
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
            .showSnackBar(SnackBar(content: Text(t.editor.panel.outOfRange)));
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
        style: TextStyle(fontWeight: FontWeight.w600, color: p.ink),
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
              style: TextStyle(color: p.teal, fontWeight: FontWeight.w600),
            ),
            Icon(Icons.expand_more, size: 16, color: p.teal),
          ],
        ),
      ),
    );
    final currentColor = first?.color(widget.palette) ?? 0xff155bb1;
    return Material(
      color: p.paper,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t.editor.panel.title(count: rows.length),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: t.editor.panel.undo,
                onPressed: editor.history.canUndo
                    ? () => submit(editor.history.undo)
                    : null,
                icon: const Icon(Icons.undo, size: 19),
              ),
              IconButton(
                tooltip: t.editor.panel.redo,
                onPressed: editor.history.canRedo
                    ? () => submit(editor.history.redo)
                    : null,
                icon: const Icon(Icons.redo, size: 19),
              ),
              IconButton(
                tooltip: t.editor.panel.finish,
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
                if (check.hasError) Text(t.editor.panel.checkFailed),
                if (warnings.isNotEmpty)
                  Text(
                    t.editor.panel.warnings(count: warnings.length),
                    style: TextStyle(color: p.warning),
                  ),
                Row(
                  children: [
                    button(
                      model.adding
                          ? t.editor.panel.cancelAdd
                          : t.editor.panel.addMissing,
                      () => setState(() => model.adding = !model.adding),
                    ),
                    const Spacer(),
                    Text(t.editor.panel.snap),
                    Switch(
                      value: model.snap,
                      onChanged: (v) => setState(() => model.snap = v),
                    ),
                  ],
                ),
                Text(
                  model.adding
                      ? t.editor.panel.addHint
                      : t.editor.panel.selectHint,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
                if (pending.isNotEmpty) ...[
                  section(t.editor.pending.section(count: pending.length)),
                  for (final r in pending)
                    Builder(
                      builder: (_) {
                        final d = jsonDecode(r.payload);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.editor.pending.item(
                                page: r.number,
                                pitch: d["mark"]?["pitch"] ?? t.common.unknown,
                                reason: _reasonLabel(d["reason"] as String?, t),
                              ),
                            ),
                            Text(
                              t.editor.pending.original(
                                x: d["old"]["x"],
                                y: d["old"]["y"],
                              ),
                              style: TextStyle(fontSize: 12, color: p.muted),
                            ),
                            if (r.number != k.page)
                              button(
                                t.editor.pending.goToPage,
                                () => widget.turn(r.number - 1),
                              )
                            else
                              Wrap(
                                spacing: 6,
                                children: [
                                  button(
                                    t.editor.pending.recover,
                                    () => submit(
                                      () =>
                                          editor.resolve(k, r, discard: false),
                                    ),
                                  ),
                                  button(
                                    t.editor.pending.rebind,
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
                                  button(t.editor.pending.discard, () async {
                                    final yes = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(
                                          t.editor.pending.discardTitle,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: Text(t.common.cancel),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: Text(
                                              t.editor.pending.confirmDiscard,
                                            ),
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
                    t.editor.panel.selection(
                      pitch: first.pitch,
                      digit: _digitLabel(first.glyph.digit, t),
                      staff: first.staff ?? '?',
                      bar: first.bar ?? '?',
                    ),
                  ),
                  Text(
                    t.editor.panel.status(
                      page: k.page,
                      state: first.locked
                          ? t.editor.panel.state.locked
                          : first.manual
                          ? t.editor.panel.state.manual
                          : patch != null
                          ? t.editor.panel.state.overridden
                          : t.editor.panel.state.auto,
                    ),
                    style: TextStyle(fontSize: 12, color: p.muted),
                  ),
                  if (rows.any((m) => m.mismatch))
                    Text(
                      t.editor.panel.mismatch,
                      style: TextStyle(color: p.warning),
                    ),
                  Wrap(
                    spacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      button(
                        frozen ? t.editor.panel.unlock : t.editor.panel.lock,
                        () => action(
                          frozen ? ToolAction.unlock : ToolAction.lock,
                        ),
                      ),
                      button(
                        t.common.delete,
                        frozen ? null : () => action(ToolAction.delete),
                      ),
                      button(
                        t.editor.panel.autoPosition,
                        frozen ? null : () => action(ToolAction.restore),
                      ),
                      if (!frozen) ...[
                        if (group.length > 1)
                          button(
                            t.editor.panel.selectGroup,
                            () => model.selectSet(group),
                          ),
                        menu(t.editor.panel.number, {
                          for (int i = 1; i <= 7; i++) i: '$i',
                        }, (v) => change({'number': v})),
                        menu(t.editor.panel.dots, {
                          for (int i = -4; i <= 4; i++)
                            i: i == 0
                                ? t.editor.panel.dotNone
                                : i > 0
                                ? t.editor.panel.dotUp(count: i)
                                : t.editor.panel.dotDown(count: -i),
                        }, (v) => change({'dots': v})),
                        menu(t.editor.panel.hand, {
                          'left': t.editor.panel.handLeft,
                          'right': t.editor.panel.handRight,
                          'auto': t.common.auto,
                        }, (v) => change({'hand': v == 'auto' ? null : v})),
                        button(
                          t.editor.panel.restoreDigit,
                          () => action(ToolAction.clearDigit),
                        ),
                        button(
                          t.editor.panel.octaveUp,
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
                          t.editor.panel.octaveDown,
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
                    section(t.editor.panel.positionGroup),
                    Wrap(
                      spacing: 5,
                      children: [
                        for (final e in {
                          ToolAction.alignY: t.editor.panel.alignY,
                          ToolAction.alignX: t.editor.panel.alignX,
                          ToolAction.spaceX: t.editor.panel.spaceX,
                          ToolAction.spaceY: t.editor.panel.spaceY,
                          ToolAction.merge: t.editor.panel.merge,
                          ToolAction.split: t.editor.panel.split,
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
                        section(t.editor.style.scope),
                        const Spacer(),
                        menu(_scopeLabel(scope, t), {
                          for (final s in StyleScope.values)
                            s: _scopeLabel(s, t),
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
                          () => number(
                            t.editor.style.fontSize,
                            'size',
                            first.glyph.unit,
                            3,
                            96,
                          ),
                        ),
                        button(
                          st['bold'] == true
                              ? t.editor.style.regular
                              : t.editor.style.bold,
                          () => style({'bold': st['bold'] != true}),
                        ),
                        button(
                          t.editor.style.opacity,
                          () => number(
                            t.editor.style.opacityTitle,
                            'opacity',
                            st['opacity'] ?? 1.0,
                            .05,
                            1,
                          ),
                        ),
                        button(
                          t.editor.style.gap,
                          () => number(
                            t.editor.style.gap,
                            'gap',
                            st['gap'] ?? 1.0,
                            0,
                            24,
                          ),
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
                          t.editor.style.inherit,
                          {
                            'color': t.editor.style.field.color,
                            'size': t.editor.style.field.size,
                            'font': t.editor.style.field.font,
                            'bold': t.editor.style.field.bold,
                            'opacity': t.editor.style.field.opacity,
                            'gap': t.editor.style.field.gap,
                            'all': t.editor.style.field.all,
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
                        button(t.editor.style.savePreset, () async {
                          final name = await askValue(
                            context,
                            t.editor.style.presetName,
                            '',
                          );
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
                          menu(t.editor.style.applyPreset, {
                            for (final preset in presets)
                              preset: preset.substring(7),
                          }, (preset) => style(layers[preset]!)),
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

String _scopeLabel(StyleScope scope, Translations t) => switch (scope) {
  StyleScope.defaults => t.editor.style.scopeName.defaults,
  StyleScope.project => t.editor.style.scopeName.project,
  StyleScope.page => t.editor.style.scopeName.page,
  StyleScope.staff => t.editor.style.scopeName.staff,
  StyleScope.measure => t.editor.style.scopeName.measure,
  StyleScope.group => t.editor.style.scopeName.group,
  StyleScope.note => t.editor.style.scopeName.note,
};

String _digitLabel(Digit digit, Translations t) {
  if (digit.dots == 0) return digit.symbol;
  return digit.dots > 0
      ? t.editor.panel.digit.up(symbol: digit.symbol, count: digit.dots)
      : t.editor.panel.digit.down(symbol: digit.symbol, count: -digit.dots);
}

String _reasonLabel(String? reason, Translations t) {
  if (reason == null) return t.editor.pending.defaultReason;
  return switch (reason) {
    '符头消失或谱表、小节已变' => t.editor.reason.noteGone,
    '近邻歧义' => t.editor.reason.neighbor,
    '音高或声部改变' => t.editor.reason.musicChanged,
    '和弦拆分或合并' => t.editor.reason.chordChanged,
    _ => reason,
  };
}
