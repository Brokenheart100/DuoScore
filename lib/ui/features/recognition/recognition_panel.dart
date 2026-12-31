import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/audiveris.dart';
import '../../../domain/library_repository.dart';
import '../../../domain/recognition.dart';
import '../../../domain/recognition_status.dart';
import '../../style.dart';
import '../music/music_review.dart';
import 'recognition_model.dart';
import '../editor/edit_model.dart';
import '../editor/edit_panel.dart';

const _labels = {
  'auto': '自动',
  'inherit': '跟随工程',
  'manual': '手动指定',
  'ranked': '多模板评分',
  'font-hint': '字体线索与评分一致',
  'tie': '得分接近',
  'weak': '质量证据不足',
  'partial': '部分模板不可用',
  'no-music': '页面无谱',
  'no-valid-template': '没有可用模板',
};
String _label(String value) => _labels[value] ?? value;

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
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(Icons.graphic_eq_rounded, color: teal, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '识别乐谱',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                ),
                if (paths?.bundled == true)
                  const Tooltip(
                    message: '随应用提供 Audiveris、JDK 和 Python，无需配置',
                    child: Text(
                      '内置引擎',
                      style: TextStyle(color: teal, fontSize: 13),
                    ),
                  )
                else
                  IconButton(
                    tooltip: '引擎设置',
                    onPressed: busy || paths == null
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            builder: (_) => _PathDialog(paths),
                          ),
                    icon: const Icon(Icons.settings_outlined, size: 19),
                  ),
                IconButton(
                  tooltip: '收起识别面板',
                  onPressed: widget.close,
                  icon: const Icon(Icons.close, size: 19),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: line),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (engine.hasError || options.hasError || statuses.hasError)
                  const Text('本机识别配置读取失败。'),
                if (paths != null && (paths.home.isEmpty || paths.jdk.isEmpty))
                  TextButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _PathDialog(paths),
                    ),
                    icon: const Icon(Icons.build_outlined),
                    label: const Text('配置 Audiveris 和 JDK'),
                  ),
                if (error != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      error,
                      style: const TextStyle(color: Colors.red),
                    ),
                    trailing: IconButton(
                      onPressed: vm.dismiss,
                      icon: const Icon(Icons.close),
                    ),
                  ),
                if (options.value case final config?) ...[
                  _choice(
                    '识别范围',
                    scope,
                    {
                      'current': '当前页  ·  $page',
                      'all': '全部 ${widget.score.pages.length} 页',
                      'range': '指定页码',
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
                          labelText: '页码，例如 1,3-5',
                          errorText: invalid,
                          isDense: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  _choice('工程模板', config.mode, {
                    for (final f in templates) f: _label(f),
                  }, busy ? null : (v) => vm.configure(id, config, mode: v)),
                  _choice(
                    '第 $page 页覆盖',
                    config.overrides[page] ?? 'inherit',
                    {
                      for (final f in ['inherit', ...templates]) f: _label(f),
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
                      '识别参数   ·   ${config.dpi} DPI',
                      style: const TextStyle(fontSize: 13, color: muted),
                    ),
                    children: [
                      _choice(
                        '分辨率',
                        '${config.dpi}',
                        {
                          for (final n in [216, 288, 360, 432]) '$n': '$n DPI',
                        },
                        busy
                            ? null
                            : (v) =>
                                  vm.configure(id, config, dpi: int.parse(v)),
                      ),
                      _choice(
                        '提前结束阈值',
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
                        '单模板超时',
                        '${config.timeout}',
                        {
                          for (final n in [60, 135, 240, 480]) '$n': '$n 秒',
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
                    label: const Text('开始识别'),
                  )
                else if (progress.workspace == id) ...[
                  Text(
                    '${progress.completed} / ${progress.total}  ·  ${progress.number > 0 ? "第 ${progress.number} 页  ·  " : ""}${progress.stage}',
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: progress.completed == 0
                        ? null
                        : progress.completed / progress.total,
                  ),
                  TextButton.icon(
                    onPressed: vm.cancel,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('取消任务'),
                  ),
                ] else
                  const Text('其他工作区正在识别，请稍候。'),
                if (current?.active case final job?)
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => reviewMusic(context, (
                            workspace: id,
                            page: page,
                            job: job,
                          )),
                    icon: const Icon(Icons.piano_outlined, size: 18),
                    label: const Text('音高校对'),
                  ),
                if (!busy && failed.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => vm.start(widget.score, failed),
                    child: Text('仅重试失败页（${failed.length}）'),
                  ),
                if (!busy && unfinished.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => vm.start(widget.score, [
                      for (final r in rows)
                        if (unfinished.contains(r.job) && r.state != 'failed')
                          r.number,
                    ], resume: true),
                    child: const Text('恢复中断任务'),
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
                  const Divider(height: 24, color: line),
                  const Text(
                    '逐页结果',
                    style: TextStyle(color: ink, fontWeight: FontWeight.bold),
                  ),
                  for (final row in rows)
                    ListTile(
                      selected: row.number == page,
                      selectedTileColor: mint,
                      visualDensity: VisualDensity.compact,
                      title: Text(
                        '第 ${row.number} 页',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: row.selected == null
                          ? null
                          : Text(
                              '${row.selected} · ${row.details["count"]} 个符头',
                            ),
                      trailing: Text(row.label),
                      onTap: () => widget.turn(row.number - 1),
                    ),
                ] else
                  const Text(
                    '结果按页保存。识别时可继续翻页、缩放或收起面板。',
                    style: TextStyle(color: muted, fontSize: 13),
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
  ) => Padding(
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
          style: const TextStyle(
            color: ink,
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

class _Diagnostic extends StatelessWidget {
  const _Diagnostic(this.row, this.accept);
  final RecognitionStatus row;
  final VoidCallback? accept;
  @override
  Widget build(BuildContext context) {
    final hints = row.details['meta']?['fonts'] as Map?;
    return Ink(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '第 ${row.number} 页  ·  ${row.label}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: ink),
          ),
          if (row.failure != null)
            SelectableText(
              row.failure!,
              style: const TextStyle(color: Color(0xff9c3727)),
            ),
          if (row.reason != null) ...[
            Text(
              '${row.selected ?? "—"}  ·  ${row.reason!.split("+").map(_label).join("、")}',
            ),
            Text(
              '字体线索  ${hints == null || hints.isEmpty ? "无" : hints.keys.join("、")}',
            ),
            Text('${row.details["count"]} 个符头  ·  ${row.details["seconds"]} s'),
            for (final t in row.details['trials'])
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(
                  '${t["request"]}   ${t["score"].toStringAsFixed(3)}   ${t["hit"] ? "缓存" : "${t["seconds"]} s"}',
                  style: const TextStyle(fontSize: 13),
                ),
                children: [
                  SelectableText(
                    '生效模板 ${t["effective"] ?? "无"}\n${t["error"] ?? ""}${_parts(t["parts"])}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
          ],
          if (row.pending == row.job) ...[
            const Text('当前仍保留旧批次。确认后切换到新结果。'),
            OutlinedButton(onPressed: accept, child: const Text('采用新批次')),
          ],
          if (row.active != null)
            const Text(
              '点击画布上的符头框查看来源与 ID。',
              style: TextStyle(fontSize: 12, color: muted),
            ),
        ],
      ),
    );
  }

  String _parts(Map? parts) {
    const names = {
      'grade': '可信度',
      'grid': '谱线位置',
      'link': '符干关联',
      'rhythm': '节奏',
      'duplicate': '重复',
      'orphan': '孤立',
      'gap': '缺失',
    };
    return parts == null
        ? ''
        : parts.entries
              .map(
                (e) =>
                    '${names[e.key]}  ${e.value?.toStringAsFixed(3) ?? "证据不足"}',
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
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('本机识别引擎'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '选择含 app 文件夹的 Audiveris 目录、含 bin 文件夹的 JDK 目录，以及已安装 PyMuPDF 的 Python。',
            ),
            for (final (i, label) in [
              'Audiveris 目录',
              'JDK 目录',
              'Python 可执行文件',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: TextField(
                  controller: fields[i],
                  decoration: InputDecoration(
                    labelText: label,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: '选择$label',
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
        child: const Text('取消'),
      ),
      FilledButton(
        onPressed: () async {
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
          } catch (e) {
            if (mounted) setState(() => error = '保存失败 $e');
          }
        },
        child: const Text('保存设置'),
      ),
    ],
  );
}
