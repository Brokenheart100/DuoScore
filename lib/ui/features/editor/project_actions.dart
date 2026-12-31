import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/providers.dart';
import '../../../data/services/pdf_export.dart';
import '../../../data/services/pdf_service.dart';
import '../../../domain/library_repository.dart';
import '../recognition/recognition_model.dart';
import 'annotation_model.dart';
import 'page_mask.dart';
import 'raster.dart';

enum FileAction { save, saveAs, export }

class ProjectMenu extends StatelessWidget {
  const ProjectMenu({super.key, required this.run});
  final ValueChanged<FileAction>? run;
  @override
  Widget build(BuildContext context) => PopupMenuButton<FileAction>(
    tooltip: '保存工程与导出 PDF',
    enabled: run != null,
    onSelected: run,
    icon: run == null
        ? const Icon(Icons.hourglass_top_rounded, size: 19)
        : const Icon(Icons.save_outlined, size: 21),
    itemBuilder: (_) => [
      for (final (action, label, keys) in const [
        (FileAction.save, '保存工程', 'Ctrl+S'),
        (FileAction.saveAs, '工程另存为…', 'Ctrl+Shift+S'),
        (FileAction.export, '导出 PDF…', 'Ctrl+E'),
      ])
        PopupMenuItem(
          value: action,
          child: Row(
            children: [
              Expanded(child: Text(label)),
              Text(keys, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
    ],
  );
}

Future<void> projectAction(
  BuildContext context,
  WidgetRef ref,
  Score score,
  AnnotationModel view,
  FileAction action,
) async {
  final repo = ref.read(archiveProvider)!;
  final picker = ref.read(destinationProvider);
  final name = p.basenameWithoutExtension(score.name);
  void notify(String value) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  try {
    if (action != FileAction.export) {
      final current = action == FileAction.save
          ? (await repo.link(score.id))?.target
          : null;
      final path = current ?? await picker(name, 'duoscore');
      if (path == null) return;
      final r = await repo.save(score.id, path, overwrite: current == null);
      notify('修订 $r 已写入工程文件 · ${p.basename(path)}');
      return;
    }
    final paths = ref.read(enginePathsProvider.future);
    final raster = ref.read(rasterProvider(score.source));
    final plan = await ExportPlan.prepare(
      repo.db,
      score,
      staff: view.staff,
      voice: view.voice,
      hidden: view.hidden,
      mask: (n, job) =>
          renderMask((workspace: score.id, page: n, job: job), score, raster),
    );
    if (!context.mounted) return;
    if (plan.warnings.isNotEmpty) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('导出前检查 · ${plan.warnings.length} 页需留意'),
          content: SizedBox(
            width: 530,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('将保留全部原页，仅导出当前可见的标注。未识别页保留原谱。'),
                  const Divider(height: 26),
                  for (final warning in plan.warnings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(warning),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('返回处理'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('按当前内容继续'),
            ),
          ],
        ),
      );
      if (proceed != true || !context.mounted) return;
    }
    final preview = await plan.render((await paths).python);
    final source = PdfRasterCache(preview.file.path);
    try {
      if (!context.mounted) return;
      final accept = await showDialog<bool>(
        context: context,
        builder: (_) => _Preview(source, plan),
      );
      if (accept != true || !context.mounted) return;
      final path = await picker('$name-简谱', 'pdf');
      if (path == null) return;
      await preview.publish(path);
      notify('已导出 ${plan.pages.length} 页 · ${p.basename(path)}');
    } finally {
      await source.close();
      await preview.close();
    }
  } on FileSystemException {
    notify('写入失败，请检查文件是否被占用、目录权限和可用磁盘空间。');
  } on LibraryError catch (e) {
    notify(e.message);
  }
}

class _Preview extends StatefulWidget {
  const _Preview(this.source, this.plan);
  final RasterSource source;
  final ExportPlan plan;
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final plan = widget.plan,
        g = plan.score.pages[index],
        count = plan.pages.length;
    return Dialog(
      child: SizedBox(
        width: 900,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '导出预览　修订 ${plan.revision} · ${plan.count} 个标注',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: '上一页',
                    onPressed: index > 0 ? () => setState(() => index--) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${index + 1} / $count'),
                  IconButton(
                    tooltip: '下一页',
                    onPressed: index + 1 < count
                        ? () => setState(() => index++)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: const Color(0xffe3e9e9),
                child: InteractiveViewer(
                  key: ValueKey(index),
                  maxScale: 5,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: AspectRatio(
                        aspectRatio: g.width / g.height,
                        child: PageRaster(
                          source: widget.source,
                          index: index,
                          pixels: (g.width * 3).round().clamp(512, 3072),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('导出 PDF'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
