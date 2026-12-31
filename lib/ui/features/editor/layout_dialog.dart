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
import '../../../domain/models/music.dart';
import '../../../i18n/translations.g.dart';
import '../../labels.dart';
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
  final log = ref.read(logProvider);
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
      final t = context.t;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              t.editor.layout.done(
                pages: result.pages,
                placed: result.placed,
                conflicts: result.conflicts,
                protected: result.protected,
              ),
            ),
          ),
        );
    }
  } catch (e, st) {
    log.warning(
      'editor.layout_failed',
      '无法读取排版参数',
      data: {'workspace': score.id, 'page': number},
      error: e,
      stackTrace: st,
    );
    if (context.mounted) {
      final t = context.t;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.editor.layout.loadFailed(error: e))),
      );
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
    final log = ref.read(logProvider);
    final t = context.t;
    try {
      options.validate();
      setState(() {
        error = null;
        busy = t.editor.layout.prepare;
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
            if (mounted) {
              setState(
                () => busy = t.editor.layout.progress(done: i, total: n),
              );
            }
          },
        ),
        only: EditHistory.music,
        whole: scope == LayoutScope.book,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (e, st) {
      log.warning(
        'editor.layout_failed',
        '排版未保存',
        data: {
          'workspace': widget.score.id,
          'page': widget.page.page,
          'scope': scope.name,
        },
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        setState(() {
          busy = null;
          error = e is FormatException
              ? t.editor.layout.invalidOptions
              : t.editor.layout.unsaved(error: e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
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
        scrollable: true,
        title: Row(
          children: [
            Icon(Icons.auto_awesome_outlined, color: p.teal),
            const SizedBox(width: 10),
            Text(t.editor.layout.title),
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
                Text(
                  t.editor.layout.scope,
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.ink),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  children: [
                    for (final v in choices)
                      ChoiceChip(
                        label: Text(_scopeLabel(v, t)),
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
                  decoration: InputDecoration(
                    labelText: t.editor.layout.preference,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final placement in Placement.values)
                      if (widget.multiple ||
                          placement != Placement.inside &&
                              placement != Placement.outside)
                        DropdownMenuItem(
                          value: placement,
                          child: Text(_placementLabel(placement, t)),
                        ),
                  ],
                  onChanged: (v) => setState(() => preference = v!),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    number(0, t.editor.layout.target, t.common.auto),
                    const SizedBox(width: 12),
                    number(
                      1,
                      t.editor.layout.minimum,
                      t.editor.layout.minimumHint,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    number(2, t.editor.layout.gap, t.editor.layout.gapHint),
                    const SizedBox(width: 12),
                    number(
                      3,
                      t.editor.layout.offset,
                      t.editor.layout.offsetHint,
                    ),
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
                          Text(
                            i == 0
                                ? t.editor.layout.allowShrink
                                : t.editor.layout.allowFlip,
                          ),
                          const SizedBox(width: 14),
                        ],
                      ),
                  ],
                ),
                Text(
                  _problemLabel(widget.selected?.conflict, t) ??
                      t.editor.layout.hint,
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
                if (error != null)
                  Text(error!, style: TextStyle(color: p.error)),
                if (busy != null) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy != null ? null : () => Navigator.pop(context),
            child: Text(t.common.cancel),
          ),
          FilledButton(
            onPressed: busy != null ? null : apply,
            child: Text(busy ?? t.editor.layout.apply),
          ),
        ],
      ),
    );
  }
}

String _scopeLabel(LayoutScope scope, Translations t) => switch (scope) {
  LayoutScope.group => t.editor.layout.scopeName.group,
  LayoutScope.measure => t.editor.layout.scopeName.measure,
  LayoutScope.page => t.editor.layout.scopeName.page,
  LayoutScope.book => t.editor.layout.scopeName.book,
};

String _placementLabel(Placement placement, Translations t) =>
    switch (placement) {
      Placement.smart => t.editor.layout.placement.smart,
      Placement.below => t.editor.layout.placement.below,
      Placement.above => t.editor.layout.placement.above,
      Placement.inside => t.editor.layout.placement.inside,
      Placement.outside => t.editor.layout.placement.outside,
      Placement.aligned => t.editor.layout.placement.aligned,
      Placement.close => t.editor.layout.placement.close,
    };

String? _problemLabel(Problem? problem, Translations t) => switch (problem) {
  null => null,
  Problem.layoutInk => t.editor.layout.conflict.layoutInk,
  Problem.layoutSpace => t.editor.layout.conflict.layoutSpace,
  Problem.layoutLimit => t.editor.layout.conflict.layoutLimit,
  _ => problemLabel(problem, t),
};
