import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/music.dart';
import '../../domain/use_cases/score_music.dart';
import 'workspace_database.dart';
import 'annotation_store.dart';

typedef PageKey = ({String workspace, int page, String job});

class MusicPage {
  MusicPage(this.key, this.revision, this.notes, List<MusicEdit> edits)
    : edits = List.unmodifiable(edits);
  final PageKey key;
  final int revision;
  final List<MusicalNote> notes;
  final List<MusicEdit> edits;
  int get issues => notes.fold(0, (s, n) => s + n.issues.length);
}

class MusicStore {
  MusicStore(this.db, {this.beforeCommit});
  final WorkspaceDatabase db;
  final void Function()? beforeCommit;

  Future<int> _revision(PageKey k) async {
    final published =
        await (db.select(db.pagePublications)..where(
              (p) =>
                  p.workspaceId.equals(k.workspace) & p.number.equals(k.page),
            ))
            .getSingleOrNull();
    if (published?.active != k.job) throw StateError('页面识别批次已改变，请重新打开');
    return (await db.byId(k.workspace).getSingle()).revision;
  }

  Future<MusicPage> open(PageKey k) async {
    final (revision, heads, edits, count, extras) = await db.transaction(
      () async {
        final revision = await _revision(k);
        final heads =
            await (db.select(db.notes)..where(
                  (p) =>
                      p.workspaceId.equals(k.workspace) &
                      p.number.equals(k.page) &
                      p.job.equals(k.job),
                ))
                .get();
        final edits =
            await (db.select(db.corrections)..where(
                  (p) =>
                      p.workspaceId.equals(k.workspace) &
                      p.number.equals(k.page) &
                      p.job.equals(k.job),
                ))
                .get();
        final count = db.contextEvents.element.count();
        final query = db.selectOnly(db.contextEvents)
          ..addColumns([count])
          ..where(
            db.contextEvents.workspaceId.equals(k.workspace) &
                db.contextEvents.number.equals(k.page) &
                db.contextEvents.job.equals(k.job),
          );
        final extras =
            await (db.select(db.editLayers)..where(
                  (e) =>
                      e.workspaceId.equals(k.workspace) &
                      e.number.equals(k.page) &
                      e.element.like('add/%'),
                ))
                .get();
        return (
          revision,
          heads,
          edits,
          (await query.getSingle()).read(count),
          extras,
        );
      },
    );
    final changes = edits
        .map((r) => MusicEdit.fromJson(jsonDecode(r.payload)))
        .toList();
    final result = scoreMusic([
      for (final h in heads) Head(jsonDecode(h.payload)),
      for (final e in extras) Head(jsonDecode(e.payload)),
    ], changes);
    // P2 workspaces acquire the derived rows on first access, without a user edit.
    if (count != result.length) {
      await db.transaction(() async {
        if (await _revision(k) != revision) throw StateError('工作区已更新，请重试');
        await writeNotes(k, result, revision);
      });
    }
    return MusicPage(k, revision, result, changes);
  }

  /// Called inside the page checkpoint or edit transaction.
  Future<void> writeNotes(
    PageKey k,
    Iterable<MusicalNote> notes,
    int revision,
  ) async {
    if (notes.isEmpty) return;
    await (db.delete(db.reviewIssues)..where(
          (r) =>
              r.workspaceId.equals(k.workspace) &
              r.number.equals(k.page) &
              r.job.equals(k.job) &
              r.noteId.isIn(notes.map((n) => n.head.id)),
        ))
        .go();
    await db.batch((b) {
      for (final n in notes) {
        final h = n.head;
        b.insert(
          db.contextEvents,
          ContextEventsCompanion.insert(
            workspaceId: k.workspace,
            job: k.job,
            number: k.page,
            element: h.id,
            staff: Value(h.staff),
            bar: Value(h.bar),
            revision: revision,
            payload: jsonEncode(n.toJson()),
          ),
          mode: InsertMode.insertOrReplace,
        );
        for (final issue in n.issues) {
          b.insert(
            db.reviewIssues,
            ReviewIssuesCompanion.insert(
              workspaceId: k.workspace,
              job: k.job,
              number: k.page,
              element: '${h.id}:${issue.name}',
              noteId: h.id,
              kind: issue.name,
              staff: Value(h.staff),
              bar: Value(h.bar),
              revision: revision,
              payload: jsonEncode({
                'x': h.x,
                'y': h.data['y'],
                'source': h.source,
              }),
            ),
          );
        }
      }
    });
  }

  Future<Set<String>> save(
    MusicPage page,
    MusicEdit edit, {
    bool remove = false,
  }) async {
    final k = page.key;
    final previous = page.edits.where((e) => e.id == edit.id).firstOrNull;
    if (!remove &&
        edit.kind == EditKind.naming &&
        !page.notes.any((n) {
          final bar = n.head.bar;
          return bar != null &&
              bar >= edit.start! &&
              (edit.end == null || bar < edit.end!) &&
              (edit.staff == null || n.head.staff == edit.staff);
        })) {
      throw const FormatException('该小节范围内没有可转换的音符');
    }
    final next = [
      for (final e in page.edits)
        if (e.id != edit.id) e,
      if (!remove) edit,
    ];
    final notes = scoreMusic(page.notes.map((n) => n.head), next);
    final old = {for (final n in page.notes) n.head.id: jsonEncode(n.toJson())};
    final changed = [
      for (final n in notes)
        if (old[n.head.id] != jsonEncode(n.toJson())) n,
    ];
    final anchor = notes
        .where((n) => n.head.id == edit.anchor)
        .firstOrNull
        ?.head;
    final rev = page.revision + 1;
    return db.transaction(() async {
      if (await _revision(k) != page.revision) {
        throw StateError('工作区已更新，请重新打开后提交');
      }
      if (remove
          ? previous == null
          : jsonEncode(previous?.toJson()) == jsonEncode(edit.toJson())) {
        return <String>{};
      }
      if (remove) {
        await (db.delete(db.corrections)..where(
              (r) =>
                  r.workspaceId.equals(k.workspace) &
                  r.job.equals(k.job) &
                  r.number.equals(k.page) &
                  r.element.equals(edit.id),
            ))
            .go();
      } else {
        await db
            .into(db.corrections)
            .insertOnConflictUpdate(
              CorrectionsCompanion.insert(
                workspaceId: k.workspace,
                job: k.job,
                number: k.page,
                element: edit.id,
                revision: rev,
                staff: Value(edit.staff ?? anchor?.staff),
                bar: Value(edit.start ?? anchor?.bar),
                payload: jsonEncode(edit.toJson()),
              ),
            );
      }
      await writeNotes(k, changed, rev);
      await AnnotationStore(db).write(k, notes, rev);
      beforeCommit?.call();
      final updated =
          await (db.update(db.projects)..where(
                (p) =>
                    p.workspaceId.equals(k.workspace) &
                    p.revision.equals(page.revision),
              ))
              .write(ProjectsCompanion(revision: Value(rev)));
      if (updated != 1) throw StateError('修订冲突，请刷新');
      return {for (final n in changed) n.head.id};
    });
  }
}
