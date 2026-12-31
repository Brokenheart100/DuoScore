import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../domain/engines/layout/annotations.dart';
import '../../domain/engines/layout/glyph_paths.dart';
import '../../domain/library_repository.dart';
import '../../domain/page_geometry.dart';
import '../../domain/recognition.dart';
import '../database/workspace_database.dart';
import '../repositories/editor.dart';
import 'process_tree.dart';
import 'project_package.dart';

class ExportPlan {
  ExportPlan(
    this.score,
    this.revision,
    this.pages,
    this.warnings,
    this.original,
  );
  final Score score;
  final int revision;
  final List<Json> pages;
  final List<String> warnings;
  final String? original;
  int get count => pages.fold(0, (n, r) => n + (r['marks'] as List).length);

  static Json page(PageGeometry g, List<Mark> marks, Palette palette) {
    final o = g.toPdf(const Pt(0, 0)),
        x = g.toPdf(const Pt(1, 0)) - o,
        y = g.toPdf(const Pt(0, 1)) - o;
    return {
      'matrix': [x.x, x.y, y.x, y.y, o.x, o.y],
      'marks': [
        for (final m in marks)
          if (m.conflict == null)
            {
              'x': m.bounds.left,
              'y': m.bounds.top + (m.glyph.above + .05) * m.glyph.unit,
              'size': m.glyph.unit,
              'digit': m.glyph.digit.toJson(),
              'font': m.style['font'] ?? 'DuoScore',
              'color': m.color(palette),
              'bold': m.style['bold'] == true,
              'opacity': m.style['opacity'] ?? 1,
            },
      ],
    };
  }

  static Future<ExportPlan> prepare(
    WorkspaceDatabase db,
    Score score, {
    int? staff,
    int? voice,
    bool hidden = false,
    Future<PageMask> Function(int, String)? mask,
  }) async {
    final id = score.id, editor = Editor(db, score.id);
    final warnings = <String>[], pages = <Json>[];
    final checks = <Future<void> Function()>[];
    final result = await db.transaction(() async {
      final project = await db.byId(id).getSingle();
      final original = await (db.select(
        db.archiveLinks,
      )..where((r) => r.workspaceId.equals(id))).getSingleOrNull();
      final settings = await (db.select(
        db.projectSettings,
      )..where((r) => r.workspaceId.equals(id))).getSingleOrNull();
      final palette = Palette.values.byName(settings?.palette ?? 'staff');
      final geometry = await db.orderedPages(id);
      for (final (i, g) in score.pages.indexed) {
        final n = i + 1;
        final status = await db
            .customSelect(
              '''SELECT r.state,p.active,p.pending FROM recognition_pages r
 LEFT JOIN page_publications p USING(workspace_id,number)
 WHERE r.workspace_id=? AND r.number=? ORDER BY r.rowid DESC LIMIT 1''',
              variables: [Variable(id), Variable(n)],
            )
            .getSingleOrNull();
        final job = status?.readNullable<String>('active');
        final problems = <String, int>{};
        if (status?.data['state'] == 'failed') {
          problems['识别失败'] = 1;
        } else if (job == null) {
          problems['未识别'] = 1;
        }
        if (status?.data['pending'] != null) problems['未确认批次'] = 1;
        final k = (workspace: id, page: n, job: job ?? '');
        final all = job == null ? <Mark>[] : await editor.marks(k);
        final visible = all
            .where(
              (m) =>
                  !hidden &&
                  m.conflict == null &&
                  (staff == null || m.staff == staff) &&
                  (voice == null || m.voices.contains(voice)),
            )
            .toList();
        pages.add(page(g, visible, palette));
        final pending = await (db.select(
          db.pendingEdits,
        )..where((r) => r.workspaceId.equals(id) & r.number.equals(n))).get();
        problems['未绑定修改'] = pending.length;
        if (job != null) {
          final issues =
              await (db.select(db.reviewIssues)..where(
                    (r) =>
                        r.workspaceId.equals(id) &
                        r.number.equals(n) &
                        r.job.equals(job),
                  ))
                  .get();
          final notes =
              await (db.select(db.notes)..where(
                    (r) =>
                        r.workspaceId.equals(id) &
                        r.number.equals(n) &
                        r.job.equals(job),
                  ))
                  .get();
          final covered = all.expand((m) => [m.id, ...m.aliases]).toSet();
          problems['缺失标注'] = notes
              .where((r) => !covered.contains(r.element))
              .length;
          problems['待校对'] = issues
              .where((r) => !r.kind.startsWith('layout'))
              .length;
          problems['未确认修改'] = all.where((m) => m.mismatch).length;
        }
        final stored = job == null ? null : await editor.store.mask(k);
        checks.add(() async {
          final ink =
              stored ??
              (job != null && mask != null && visible.isNotEmpty
                  ? await mask(n, job)
                  : null);
          final conflicts = await Editor.checkPage(ink, geometry[i], visible);
          problems['冲突'] =
              all.where((m) => m.conflict != null).length + conflicts.length;
          problems.removeWhere((_, v) => v == 0);
          if (problems.isNotEmpty) {
            warnings.add(
              '第 $n 页　${problems.entries.map((e) => "${e.key} ${e.value}").join(" · ")}',
            );
          }
        });
      }
      return ExportPlan(
        score,
        project.revision,
        pages,
        warnings,
        original?.original,
      );
    });
    for (final check in checks) {
      await check();
    }
    return result;
  }

  Future<ExportPreview> render(String python, {String? script}) async {
    final directory = await Directory.systemTemp.createTemp('DuoScore-');
    // The writer runs in a temporary working directory, not the caller's.
    final source = File(score.source).absolute;
    final output = File(p.join(directory.path, 'preview.pdf'));
    try {
      if (await fileHash(source) != score.digest) {
        throw const LibraryError('原稿已改变，请重新导入。');
      }
      final input = await File(p.join(directory.path, 'plan.json'))
          .writeAsString(jsonEncode({'pages': pages, 'paths': glyphPaths}));
      final writer =
          script ??
          p.join(
            p.dirname(Platform.resolvedExecutable),
            'data',
            'flutter_assets',
            'assets',
            'omr',
            'export_pdf.py',
          );
      await runChild(
        python,
        [
          '-I',
          File(writer).absolute.path,
          source.path,
          input.path,
          output.path,
        ],
        directory,
        'export',
        StopToken(),
        const Duration(minutes: 5),
      );
      if (!await output.exists()) {
        throw const LibraryError(
          '生成 PDF 失败，请检查 Python、PyMuPDF、fontTools 和所选字体。',
        );
      }
      return ExportPreview(this, output, await fileHash(output));
    } catch (e) {
      await directory.delete(recursive: true);
      if (e is RecognitionFailure && e.code == 'timeout') {
        throw const LibraryError('导出 PDF 超过 5 分钟，请检查工程大小和本机资源。');
      }
      if (e is RecognitionFailure && e.code != 'missing') {
        throw const LibraryError(
          '生成 PDF 失败，请检查 Python、PyMuPDF、fontTools 和所选字体。',
        );
      }
      if (e is ProcessException || e is RecognitionFailure) {
        throw const LibraryError('无法启动 Python。完整包请重新解压，外置引擎请检查 Python 路径。');
      }
      rethrow;
    }
  }
}

class ExportPreview {
  ExportPreview(this.plan, this.file, this.hash);
  final ExportPlan plan;
  final File file;
  final String hash;
  Future<void> publish(String destination) async {
    await guardDestination(destination, '.pdf', [
      plan.score.source,
      plan.original,
    ], plan.score.digest);
    final temp = File('$destination.${p.basename(file.parent.path)}.tmp');
    await temp.create(exclusive: true);
    try {
      await file.copy(temp.path);
      if (await fileHash(temp) != hash) {
        throw const LibraryError('导出校验失败，请检查磁盘空间。');
      }
      await temp.rename(destination);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  Future<void> close() => file.parent.delete(recursive: true);
}
