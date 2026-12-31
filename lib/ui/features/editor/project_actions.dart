import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/providers.dart';
import '../../../data/services/app_log.dart';
import '../../../data/services/pdf_export.dart';
import '../../../data/services/pdf_service.dart';
import '../../../domain/library_repository.dart';
import '../../../i18n/translations.g.dart';
import '../../style.dart';
import '../recognition/recognition_model.dart';
import 'annotation_model.dart';
import 'page_mask.dart';
import 'raster.dart';

enum FileAction { save, saveAs, export }

class ProjectMenu extends StatelessWidget {
  const ProjectMenu({super.key, required this.run});
  final ValueChanged<FileAction>? run;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopupMenuButton<FileAction>(
      tooltip: t.project.menuTooltip,
      enabled: run != null,
      onSelected: run,
      icon: run == null
          ? const Icon(Icons.hourglass_top_rounded, size: 19)
          : const Icon(Icons.save_outlined, size: 21),
      itemBuilder: (_) => [
        for (final (action, label, keys) in [
          (FileAction.save, t.project.saveProject, 'Ctrl+S'),
          (FileAction.saveAs, t.project.saveProjectAs, 'Ctrl+Shift+S'),
          (FileAction.export, t.project.exportPdf, 'Ctrl+E'),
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
  final log = ref.read(logProvider);
  final t = context.t;
  final name = p.basenameWithoutExtension(score.name);
  final exporting = action == FileAction.export;
  final op = log.nextId(exporting ? 'export' : 'save');
  final watch = Stopwatch()..start();
  String? target;
  String event(String suffix) =>
      exporting ? 'project.export_$suffix' : 'project.save_$suffix';
  void notify(String value) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  void cancelled(String reason, [Map<String, Object?> extra = const {}]) {
    log.info(
      event('cancelled'),
      '已取消${exporting ? '导出' : '保存'}',
      data: {
        'op': op,
        'workspace': score.id,
        'reason': reason,
        'duration_ms': watch.elapsedMilliseconds,
        ...extra,
      },
    );
  }

  final actionLabel = exporting
      ? '导出 PDF'
      : action == FileAction.save
      ? '保存工程'
      : '工程另存为';
  log.info(
    event('started'),
    '开始$actionLabel',
    data: {
      'op': op,
      'workspace': score.id,
      'name': score.name,
      if (exporting) ...{
        'staff': view.staff,
        'voice': view.voice,
        'hidden': view.hidden,
      },
      if (!exporting) 'save_as': action == FileAction.saveAs,
    },
  );

  try {
    if (action != FileAction.export) {
      final current = action == FileAction.save
          ? (await repo.link(score.id))?.target
          : null;
      final path = current ?? await picker(name, 'duoscore');
      if (path == null) {
        cancelled('picker');
        return;
      }
      target = path;
      final r = await repo.save(score.id, path, overwrite: current == null);
      log.info(
        'project.saved',
        '工程已保存',
        data: {
          'op': op,
          'workspace': score.id,
          'revision': r,
          'target': path,
          'save_as': action == FileAction.saveAs,
          'duration_ms': watch.elapsedMilliseconds,
        },
      );
      notify(t.project.saved(revision: r, file: p.basename(path)));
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
    if (!context.mounted) {
      cancelled('unmounted');
      return;
    }
    if (plan.warnings.isNotEmpty) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t.project.preflightTitle(pages: plan.warnings.length)),
          content: SizedBox(
            width: 530,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.project.preflightBody),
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
              child: Text(t.project.backToEdit),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.project.continueCurrent),
            ),
          ],
        ),
      );
      if (proceed != true || !context.mounted) {
        cancelled('warnings', {'warnings': plan.warnings.length});
        return;
      }
    }
    final preview = await plan.render((await paths).python);
    final source = PdfRasterCache(preview.file.path);
    try {
      if (!context.mounted) {
        cancelled('unmounted');
        return;
      }
      final accept = await showDialog<bool>(
        context: context,
        builder: (_) => _Preview(source, plan, log: log),
      );
      if (accept != true || !context.mounted) {
        cancelled('preview');
        return;
      }
      final path = await picker(t.project.exportFileName(name: name), 'pdf');
      if (path == null) {
        cancelled('picker');
        return;
      }
      target = path;
      await preview.publish(path);
      log.info(
        'project.exported',
        'PDF 已导出',
        data: {
          'op': op,
          'workspace': score.id,
          'revision': plan.revision,
          'pages': plan.pages.length,
          'warnings': plan.warnings.length,
          'target': path,
          'duration_ms': watch.elapsedMilliseconds,
        },
      );
      notify(
        t.project.exported(pages: plan.pages.length, file: p.basename(path)),
      );
    } finally {
      await source.close();
      await preview.close();
    }
  } on FileSystemException catch (e, st) {
    log.error(
      event('failed'),
      '$actionLabel失败',
      data: {
        'op': op,
        'workspace': score.id,
        'reason': '写入文件失败',
        'target': ?target,
        'duration_ms': watch.elapsedMilliseconds,
      },
      error: e,
      stackTrace: st,
    );
    notify(t.project.writeFailed);
  } on LibraryError catch (e, st) {
    log.error(
      event('failed'),
      '$actionLabel失败',
      data: {
        'op': op,
        'workspace': score.id,
        'reason': e.message,
        'target': ?target,
        'duration_ms': watch.elapsedMilliseconds,
      },
      error: e,
      stackTrace: st,
    );
    notify(e.message);
  } catch (e, st) {
    log.error(
      event('failed'),
      '$actionLabel失败',
      data: {
        'op': op,
        'workspace': score.id,
        'target': ?target,
        'duration_ms': watch.elapsedMilliseconds,
      },
      error: e,
      stackTrace: st,
    );
    rethrow;
  }
}

class _Preview extends StatefulWidget {
  const _Preview(this.source, this.plan, {this.log});
  final RasterSource source;
  final ExportPlan plan;
  final AppLog? log;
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
    final p = context.colors;
    final t = context.t;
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
                      t.project.previewTitle(
                        revision: plan.revision,
                        count: plan.count,
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: t.project.previousPage,
                    onPressed: index > 0 ? () => setState(() => index--) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${index + 1} / $count'),
                  IconButton(
                    tooltip: t.project.nextPage,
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
                color: p.canvas,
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
                          log: widget.log,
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
                    child: Text(t.common.cancel),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(t.project.exportPdfAction),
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
