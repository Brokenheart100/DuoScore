import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/services/audiveris.dart';
import '../../../domain/library_repository.dart';
import '../../../domain/recognition.dart';
import '../../../domain/recognition_status.dart';
import '../../../i18n/translations.g.dart';
import '../../labels.dart';
import '../../style.dart';
import 'recognition_model.dart';
import '../editor/edit_model.dart';
import '../editor/edit_panel.dart';

String _label(String value, Translations t) {
  final labels = {
    'auto': t.common.auto,
    'inherit': t.recognition.labelInherit,
    'manual': t.recognition.labelManual,
    'ranked': t.recognition.labelRanked,
    'font-hint': t.recognition.labelFontHint,
    'tie': t.recognition.labelTie,
    'weak': t.recognition.labelWeak,
    'partial': t.recognition.labelPartial,
    'no-music': t.recognition.labelNoMusic,
    'no-valid-template': t.recognition.labelNoValidTemplate,
  };
  return labels[value] ?? value;
}

/// Maps engine progress stages to UI labels; unknown stages pass through.
String _stage(String stage, Translations t) => switch (stage) {
  '检查引擎' => t.recognition.stageEngine,
  '准备页面' => t.recognition.stagePrepare,
  '提交识别结果' => t.recognition.stageSubmit,
  '渲染页面' => t.recognition.stageRender,
  _ => stage,
};

class RecognitionPanel extends ConsumerStatefulWidget {
  const RecognitionPanel({
    super.key,
    required this.score,
    required this.page,
    required this.turn,
    required this.close,
  });
  final Score score;
  final int page;
  final ValueChanged<int> turn;
  final VoidCallback close;
  @override
  ConsumerState<RecognitionPanel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<RecognitionPanel> {
  final range = TextEditingController();
  String scope = 'current';
  String? invalid;
  @override
  void dispose() {
    range.dispose();
    super.dispose();
  }

  int get page => widget.page;
  String get id => widget.score.id;
  RecognitionModel get vm => ref.read(recognitionProvider.notifier);
  void start() {
    try {
      final count = widget.score.pages.length;
      final pages = switch (scope) {
        'current' => [page],
        'all' => List.generate(count, (i) => i + 1),
        _ => parsePageRange(range.text, count),
      };
      setState(() => invalid = null);
      vm.start(widget.score, pages);
    } on FormatException catch (e) {
      setState(() => invalid = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final engine = ref.watch(enginePathsProvider);
    final options = ref.watch(settingsProvider(id));
    final statuses = ref.watch(statusesProvider(id));
    final progress = ref.watch(progressProvider).value;
    final error = ref.watch(recognitionProvider);
    final busy = progress != null;
    final rows = statuses.value ?? [];
    final current = rows.where((r) => r.number == page).firstOrNull;
    final failed = [
      for (final r in rows)
        if (r.state == 'failed') r.number,
    ];
    final unfinished = {
      for (final r in rows)
        if (['cancelled', 'interrupted'].contains(r.state)) r.job,
    };
    final ready = engine.value != null && options.value != null;
    final paths = engine.value;
    return Material(
      color: p.surface,
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                const SizedBox(width: 16),
                Icon(Icons.graphic_eq_rounded, color: p.teal, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.recognition.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: p.ink,
                    ),
                  ),
                ),
                if (paths?.bundled == true)
                  Tooltip(
                    message: t.recognition.bundledTooltip,
                    child: Text(
                      t.recognition.bundledBadge,
                      style: TextStyle(color: p.teal, fontSize: 13),
                    ),
                  )
                else
                  IconButton(
                    tooltip: t.recognition.engineSettingsTooltip,
                    onPressed: busy || paths == null
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            builder: (_) => _PathDialog(paths),
                          ),
                    icon: const Icon(Icons.settings_outlined, size: 19),
                  ),
                IconButton(
                  tooltip: t.recognition.collapseTooltip,
                  onPressed: widget.close,
                  icon: const Icon(Icons.close, size: 19),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: p.line),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (engine.hasError || options.hasError || statuses.hasError)
                  Text(t.recognition.configReadFailed),
                if (paths != null && (paths.home.isEmpty || paths.jdk.isEmpty))
                  TextButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _PathDialog(paths),
                    ),
                    icon: const Icon(Icons.build_outlined),
                    label: Text(t.recognition.configureAudiveris),
                  ),
                if (error != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(error, style: TextStyle(color: p.error)),
                    trailing: IconButton(
                      onPressed: vm.dismiss,
                      icon: const Icon(Icons.close),
                    ),
                  ),
                if (options.value case final config?) ...[
                  _choice(
                    t.recognition.scopeLabel,
                    scope,
                    {
                      'current': t.recognition.scopeCurrent(page: page),
                      'all': t.recognition.scopeAll(
                        total: widget.score.pages.length,
                      ),
                      'range': t.recognition.scopeRange,
                    },
                    busy
                        ? null
                        : (v) => setState(() {
                            scope = v;
                            invalid = null;
                          }),
                  ),
                  if (scope == 'range')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: range,
                        enabled: !busy,
                        decoration: InputDecoration(
                          labelText: t.recognition.pageRangeLabel,
                          errorText: invalid,
                          isDense: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  _choice(t.recognition.templateLabel, config.mode, {
                    for (final f in templates) f: _label(f, t),
                  }, busy ? null : (v) => vm.configure(id, config, mode: v)),
                  _choice(
                    t.recognition.pageOverrideLabel(page: page),
                    config.overrides[page] ?? 'inherit',
                    {
                      for (final f in ['inherit', ...templates])
                        f: _label(f, t),
                    },
                    busy
                        ? null
                        : (v) =>
                              vm.configure(id, config, page: page, override: v),
                  ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    title: Text(
                      t.recognition.paramsTitle(dpi: config.dpi),
                      style: TextStyle(fontSize: 13, color: p.muted),
                    ),
                    children: [
                      _choice(
                        t.recognition.resolutionLabel,
                        '${config.dpi}',
                        {
                          for (final n in [216, 288, 360, 432])
                            '$n': t.recognition.dpiValue(dpi: n),
                        },
                        busy
                            ? null
                            : (v) =>
                                  vm.configure(id, config, dpi: int.parse(v)),
                      ),
                      _choice(
                        t.recognition.earlyThresholdLabel,
                        '${config.early}',
                        {
                          for (final n in [.90, .93, .94, .96, .99]) '$n': '$n',
                        },
                        busy
                            ? null
                            : (v) => vm.configure(
                                id,
                                config,
                                early: double.parse(v),
                              ),
                      ),
                      _choice(
                        t.recognition.timeoutLabel,
                        '${config.timeout}',
                        {
                          for (final n in [60, 135, 240, 480])
                            '$n': t.recognition.timeoutSeconds(seconds: n),
                        },
                        busy
                            ? null
                            : (v) => vm.configure(
                                id,
                                config,
                                timeout: int.parse(v),
                              ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                if (progress == null)
                  FilledButton.icon(
                    onPressed: ready ? start : null,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(t.recognition.start),
                  )
                else if (progress.workspace == id) ...[
                  // Percentage-first progress: the big number is the overall
                  // share of pages done (including the current page's stage
                  // estimate); page count and stage stay as secondary detail.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${progress.percent}%',
                        key: const Key('recognition-percent'),
                        style: TextStyle(
                          fontSize: 28,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          color: p.teal,
                          fontFamily: 'Segoe UI',
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${progress.number > 0 ? "${t.common.pageN(page: progress.number)}  ·  " : ""}${_stage(progress.stage, t)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: p.muted,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4, left: 6),
                        child: Text(
                          '${progress.completed} / ${progress.total}',
                          style: TextStyle(
                            fontSize: 12,
                            color: p.muted,
                            fontFamily: 'Segoe UI',
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress.fraction,
                    minHeight: 6,
                  ),
                  TextButton.icon(
                    onPressed: vm.cancel,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: Text(t.recognition.cancelTask),
                  ),
                ] else
                  Text(t.recognition.otherWorkspaceBusy),
                // Pitch review now lives in the reader's right bar; the
                // recognition panel only points there (with F8 for head boxes).
                if (current?.active != null)
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: p.muted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          t.recognition.reviewInRightbar,
                          style: TextStyle(fontSize: 12.5, color: p.muted),
                        ),
                      ),
                    ],
                  ),
                if (!busy && failed.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => vm.start(widget.score, failed),
                    child: Text(
                      t.recognition.retryFailed(count: failed.length),
                    ),
                  ),
                if (!busy && unfinished.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => vm.start(widget.score, [
                      for (final r in rows)
                        if (unfinished.contains(r.job) && r.state != 'failed')
                          r.number,
                    ], resume: true),
                    child: Text(t.recognition.resumeInterrupted),
                  ),
                const SizedBox(height: 18),
                if (current != null)
                  _Diagnostic(
                    current,
                    busy
                        ? null
                        : () => previewMerge(
                            context,
                            ref.read(editorProvider(id)),
                            page,
                            current.pending!,
                          ),
                  ),
                if (rows.isNotEmpty) ...[
                  Divider(height: 24, color: p.line),
                  Text(
                    t.recognition.pageResults,
                    style: TextStyle(color: p.ink, fontWeight: FontWeight.bold),
                  ),
                  for (final row in rows)
                    ListTile(
                      selected: row.number == page,
                      selectedTileColor: p.mint,
                      visualDensity: VisualDensity.compact,
                      title: Text(
                        t.common.pageN(page: row.number),
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: row.selected == null
                          ? null
                          : Text(
                              '${row.selected} · ${t.recognition.headCount(count: row.details["count"])}',
                            ),
                      trailing: Text(statusLabel(row.state, t)),
                      onTap: () => widget.turn(row.number - 1),
                    ),
                ] else
                  Text(
                    t.recognition.resultsHint,
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice(
    String name,
    String value,
    Map<String, String> choices,
    ValueChanged<String>? change,
  ) {
    final p = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: name,
          isDense: true,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            isExpanded: true,
            style: TextStyle(
              color: p.ink,
              fontSize: 14,
              fontFamily: 'Microsoft YaHei UI',
            ),
            items: [
              for (final e in choices.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: change == null ? null : (v) => change(v!),
          ),
        ),
      ),
    );
  }
}

class _Diagnostic extends StatelessWidget {
  const _Diagnostic(this.row, this.accept);
  final RecognitionStatus row;
  final VoidCallback? accept;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final hints = row.details['meta']?['fonts'] as Map?;
    return Ink(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${t.common.pageN(page: row.number)}  ·  ${statusLabel(row.state, t)}',
            style: TextStyle(fontWeight: FontWeight.bold, color: p.ink),
          ),
          if (row.failure != null)
            SelectableText(row.failure!, style: TextStyle(color: p.error)),
          if (row.reason != null) ...[
            Text(
              '${row.selected ?? "—"}  ·  ${row.reason!.split("+").map((v) => _label(v, t)).join(t.recognition.listSeparator)}',
            ),
            Text(
              t.recognition.fontHints(
                hints: hints == null || hints.isEmpty
                    ? t.common.none
                    : hints.keys.join(t.recognition.listSeparator),
              ),
            ),
            Text(
              t.recognition.diagnosticSummary(
                count: row.details["count"],
                seconds: row.details["seconds"],
              ),
            ),
            for (final trial in row.details['trials'])
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(
                  '${trial["request"]}   ${trial["score"].toStringAsFixed(3)}   ${trial["hit"] ? t.recognition.cached : "${trial["seconds"]} s"}',
                  style: const TextStyle(fontSize: 13),
                ),
                children: [
                  SelectableText(
                    '${t.recognition.effectiveTemplate(name: trial["effective"] ?? t.common.none)}\n${trial["error"] ?? ""}${_parts(trial["parts"], t)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
          ],
          if (row.pending == row.job) ...[
            Text(t.recognition.keepOldBatch),
            OutlinedButton(
              onPressed: accept,
              child: Text(t.recognition.adoptNewBatch),
            ),
          ],
          if (row.active != null)
            Text(
              t.recognition.inspectHint,
              style: TextStyle(fontSize: 12, color: p.muted),
            ),
        ],
      ),
    );
  }

  String _parts(Map? parts, Translations t) {
    final names = {
      'grade': t.recognition.partGrade,
      'grid': t.recognition.partGrid,
      'link': t.recognition.partLink,
      'rhythm': t.recognition.partRhythm,
      'duplicate': t.recognition.partDuplicate,
      'orphan': t.recognition.partOrphan,
      'gap': t.recognition.partGap,
    };
    return parts == null
        ? ''
        : parts.entries
              .map(
                (e) =>
                    '${names[e.key] ?? e.key}  ${e.value?.toStringAsFixed(3) ?? t.recognition.insufficientEvidence}',
              )
              .join('\n');
  }
}

class _PathDialog extends ConsumerStatefulWidget {
  const _PathDialog(this.paths);
  final EnginePaths paths;
  @override
  ConsumerState<_PathDialog> createState() => _PathState();
}

class _PathState extends ConsumerState<_PathDialog> {
  late final fields = [
    for (final value in [
      widget.paths.home,
      widget.paths.jdk,
      widget.paths.python,
    ])
      TextEditingController(text: value),
  ];
  String? error;
  @override
  void dispose() {
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AlertDialog(
      title: Text(t.recognition.pathDialogTitle),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.recognition.pathDialogInstructions),
              for (final (i, label) in [
                t.recognition.audiverisDir,
                t.recognition.jdkDir,
                t.recognition.pythonExe,
              ].indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextField(
                    controller: fields[i],
                    decoration: InputDecoration(
                      labelText: label,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: t.recognition.chooseField(label: label),
                        icon: const Icon(Icons.folder_open),
                        onPressed: () async {
                          final path = i == 2
                              ? (await openFile(
                                  acceptedTypeGroups: const [
                                    XTypeGroup(
                                      label: 'Python',
                                      extensions: ['exe'],
                                    ),
                                  ],
                                ))?.path
                              : await getDirectoryPath();
                          if (mounted && path != null) fields[i].text = path;
                        },
                      ),
                    ),
                  ),
                ),
              if (error != null) Text(error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          onPressed: () async {
            final log = ref.read(logProvider);
            try {
              await ref
                  .read(enginePathsProvider.notifier)
                  .save(
                    EnginePaths(
                      fields[0].text.trim(),
                      fields[1].text.trim(),
                      fields[2].text.trim(),
                    ),
                  );
              if (context.mounted) Navigator.pop(context);
            } catch (e, st) {
              log.warning(
                'recognition.settings_failed',
                '保存引擎路径失败',
                error: e,
                stackTrace: st,
              );
              if (mounted) {
                setState(() => error = t.recognition.saveFailed(error: e));
              }
            }
          },
          child: Text(t.recognition.saveSettings),
        ),
      ],
    );
  }
}
