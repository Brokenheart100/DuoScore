import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/engines/layout/annotations.dart';
import '../../domain/library_repository.dart';
import '../../domain/models/layout.dart';
import '../../domain/use_cases/relayout.dart';
import '../../domain/use_cases/edit_marks.dart';
import '../database/annotation_store.dart';
import '../database/music_store.dart';
import '../database/workspace_database.dart';
import '../services/layout_service.dart';

typedef MaskLoader = Future<PageMask> Function(PageKey key);
typedef ReflowResult = ({int pages, int placed, int conflicts, int protected});
typedef _Change = ({
  PageKey key,
  PageMask? added,
  List<Mark> marks,
  Set<String> groups,
  Set<String> rawGroups,
});

class LayoutRepository {
  LayoutRepository(this.store, {this.beforeCommit});
  final AnnotationStore store;
  WorkspaceDatabase get db => store.db;
  final void Function()? beforeCommit;

  /// Read and solve outside the transaction. Reject the entire result if any
  /// page or the project revision changed while another isolate was working.
  Future<ReflowResult> reflow(
    Score score,
    PageKey current,
    LayoutScope scope,
    LayoutOptions options, {
    Mark? selected,
    MaskLoader? loadMask,
    void Function(int, int)? progress,
  }) async {
    options.validate();
    if (score.id != current.workspace) throw StateError('工作区已更改');
    final rev = (await db.byId(score.id).getSingle()).revision;
    final pubs =
        await (db.select(db.pagePublications)
              ..where((r) => r.workspaceId.equals(score.id))
              ..orderBy([(r) => OrderingTerm.asc(r.number)]))
            .get();
    if (!pubs.any((p) => p.number == current.page && p.active == current.job)) {
      throw StateError('当前识别批次已更改');
    }
    final pages = pubs
        .where((p) => scope == LayoutScope.book || p.number == current.page)
        .toList();
    final changes = <_Change>[];
    int protected = 0, placed = 0, conflicts = 0;
    for (final (i, p) in pages.indexed) {
      progress?.call(i + 1, pages.length);
      final k = (workspace: score.id, job: p.active, page: p.number);
      final music = await MusicStore(db).open(k);
      if (music.revision != rev) throw StateError('工程已更新，请重新排版');
      final g = score.pages[k.page - 1];
      var marks = await store.load(k);
      if (marks.isEmpty) marks = layoutNotes(music.notes, g.width, g.height);
      if (marks.isEmpty) continue;
      final layers = await store.layers(k);
      final effective = projectMarks(marks, layers);

      final groups = scopeGroups(effective, scope, selected);
      final pinned = {
        for (final m in effective)
          if (m.manual || m.locked) m.group,
      };
      protected += effective
          .where((m) => groups.contains(m.group) && pinned.contains(m.group))
          .length;
      groups.removeAll(pinned);
      if (groups.isEmpty) continue;
      final changedIds = {
        for (final m in effective)
          if (groups.contains(m.group)) m.id,
      };
      final cached = await store.mask(k);
      final mask = cached ?? (await loadMask?.call(k));
      if (mask == null ||
          mask.workspaceId != score.id ||
          mask.job != k.job ||
          mask.number != k.page) {
        throw StateError('第 ${p.number} 页无法读取原谱占用图');
      }
      final result = await solvePage(
        mask,
        g.width,
        g.height,
        marks,
        music.notes,
        options,
        layers: layers,
        targets: groups,
      );
      for (final m in result.where((a) => changedIds.contains(a.id))) {
        if (m.conflict == null) {
          placed++;
        } else {
          conflicts++;
        }
      }
      changes.add((
        key: k,
        added: cached == null ? mask : null,
        marks: result,
        rawGroups: {
          for (final m in marks)
            if (changedIds.contains(m.id)) m.group,
        },
        groups: groups,
      ));
    }
    if (changes.isNotEmpty) {
      await db.transaction(() async {
        final count =
            await (db.update(db.projects)..where(
                  (pr) =>
                      pr.workspaceId.equals(score.id) & pr.revision.equals(rev),
                ))
                .write(ProjectsCompanion(revision: Value(rev + 1)));
        if (count != 1) throw StateError('排版期间工程已更改，未覆盖已有修改');
        for (final item in changes) {
          final k = item.key;
          final pub =
              await (db.select(db.pagePublications)..where(
                    (p) =>
                        p.workspaceId.equals(score.id) &
                        p.number.equals(k.page),
                  ))
                  .getSingle();
          if (pub.active != k.job) throw StateError('页面识别批次已改变');
          if (item.added case final mask?) {
            await db.into(db.pageMasks).insert(mask);
          }
          final all = scope == LayoutScope.page || scope == LayoutScope.book;
          final keys = item.groups.map((group) => 'layout/$group');
          if (all) {
            await (db.delete(db.styles)..where(
                  (r) =>
                      r.workspaceId.equals(score.id) &
                      r.job.equals(k.job) &
                      r.number.equals(k.page) &
                      r.element.isIn(keys),
                ))
                .go();
          }
          await db.batch((b) {
            for (final name in all ? ['layout/page'] : keys) {
              b.insert(
                db.styles,
                StylesCompanion.insert(
                  workspaceId: score.id,
                  job: k.job,
                  number: k.page,
                  element: name,
                  payload: jsonEncode(options),
                ),
                mode: InsertMode.insertOrReplace,
              );
            }
          });
          await store.persist(k, item.marks, rev + 1, targets: item.rawGroups);
        }
        beforeCommit?.call();
      });
    }
    return (
      pages: changes.length,
      placed: placed,
      conflicts: conflicts,
      protected: protected,
    );
  }
}
