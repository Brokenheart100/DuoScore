import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/engines/layout/annotations.dart';
import '../../domain/use_cases/edit_marks.dart';
import '../../domain/models/music.dart';
import '../../domain/page_geometry.dart';
import '../../domain/models/layout.dart';
import '../services/layout_service.dart';
import 'music_store.dart';
import 'workspace_database.dart';

typedef SheetMarks = ({String? job, List<Mark> marks, Palette palette});
typedef Concern = ({PageKey key, String uid, Problem problem, Pt position});

class AnnotationStore {
  AnnotationStore(this.db);
  final WorkspaceDatabase db;
  int listeners = 0, projections = 0;

  /// Existing workspaces and newly activated older batches have no layout yet.
  Stream<void> prepare(String id) {
    final rows = db.customSelect(
      '''
      SELECT p.number,p.active FROM page_publications p
      LEFT JOIN styles s ON p.workspace_id=s.workspace_id AND p.number=s.number
        AND p.active=s.job AND s.element='base'
      WHERE p.workspace_id=? AND s.element IS NULL
    ''',
      variables: [Variable(id)],
      readsFrom: {db.pagePublications, db.styles},
    );
    return rows.watch().asyncMap((missing) async {
      for (final row in missing) {
        await db.transaction(() async {
          final k = (
            workspace: id,
            page: row.read<int>('number'),
            job: row.read<String>('active'),
          );
          final pub =
              await (db.select(db.pagePublications)..where(
                    (p) => p.workspaceId.equals(id) & p.number.equals(k.page),
                  ))
                  .getSingleOrNull();
          if (pub?.active != k.job) return;
          final page = await MusicStore(db).open(k);
          await write(k, page.notes, page.revision);
        });
      }
    });
  }

  /// Called in the recognition or correction transaction. Only persist changed rows.
  Future<void> write(PageKey k, List<MusicalNote> notes, int revision) async {
    final page =
        await (db.select(db.pages)..where(
              (p) =>
                  p.workspaceId.equals(k.workspace) & p.number.equals(k.page),
            ))
            .getSingle();
    var marks = layoutNotes(notes, page.width, page.height);
    final pixels = await mask(k);
    if (pixels != null) {
      final settings = await rules(k);
      final pub =
          await (db.select(db.pagePublications)..where(
                (r) =>
                    r.workspaceId.equals(k.workspace) & r.number.equals(k.page),
              ))
              .getSingleOrNull();
      final old = {for (final m in await load(k)) m.id: m};
      final protected = {
        for (final m in old.values)
          if (m.locked || m.manual) m.group,
      };
      marks = [
        for (final m in marks)
          if (protected.contains(m.group)) old[m.id] ?? m else m,
      ];
      marks = await solvePage(
        pixels,
        page.width,
        page.height,
        marks,
        notes,
        settings['page'] ?? const LayoutOptions(),
        overrides: settings,
        layers: pub?.active == k.job ? await layers(k) : const {},
      );
    }
    await persist(k, marks, revision);
  }

  Future<PageMask?> mask(PageKey k) =>
      (db.select(db.pageMasks)..where(
            (r) =>
                r.workspaceId.equals(k.workspace) &
                r.number.equals(k.page) &
                r.job.equals(k.job),
          ))
          .getSingleOrNull();

  Future<Map<String, LayoutOptions>> rules(PageKey k) async {
    final rows =
        await (db.select(db.styles)..where(
              (r) =>
                  r.workspaceId.equals(k.workspace) &
                  r.number.equals(k.page) &
                  r.job.equals(k.job) &
                  r.element.like('layout/%'),
            ))
            .get();
    return {
      for (final r in rows)
        r.element.substring(7): LayoutOptions.fromJson(jsonDecode(r.payload)),
    };
  }

  Future<Layers> layers(PageKey k) async {
    final rows =
        await (db.select(db.editLayers)..where(
              (r) =>
                  r.workspaceId.equals(k.workspace) &
                  r.number.isIn([0, k.page]),
            ))
            .get();
    return {for (final r in rows) r.element: jsonDecode(r.payload)};
  }

  Future<List<Mark>> load(PageKey k) async {
    final rows =
        await (db.select(db.annotations)..where(
              (r) =>
                  r.workspaceId.equals(k.workspace) &
                  r.number.equals(k.page) &
                  r.job.equals(k.job),
            ))
            .get();
    return [for (final r in rows) Mark.fromJson(jsonDecode(r.payload))]
      ..sort((a, b) {
        final cmp = a.group.compareTo(b.group);
        return cmp != 0 ? cmp : a.ordinal.compareTo(b.ordinal);
      });
  }

  Future<void> persist(
    PageKey k,
    List<Mark> marks,
    int revision, {
    Set<String>? targets,
  }) async {
    final ids = [
      for (final m in marks)
        if (targets == null || targets.contains(m.group)) m.id,
    ];
    await (db.delete(db.reviewIssues)..where(
          (r) =>
              r.workspaceId.equals(k.workspace) &
              r.number.equals(k.page) &
              r.job.equals(k.job) &
              r.kind.like('layout%') &
              (targets == null ? const Constant(true) : r.noteId.isIn(ids)),
        ))
        .go();

    final groups = <String, List<String>>{};
    final old = {
      for (final r
          in await (db.select(db.annotations)..where(
                (r) =>
                    r.workspaceId.equals(k.workspace) &
                    r.number.equals(k.page) &
                    r.job.equals(k.job),
              ))
              .get())
        r.element: r.payload,
    };
    final previous = {
      for (final r
          in await (db.select(db.annotationGroups)..where(
                (r) =>
                    r.workspaceId.equals(k.workspace) &
                    r.number.equals(k.page) &
                    r.job.equals(k.job),
              ))
              .get())
        r.element: r.payload,
    };
    await db.batch((b) {
      b.insert(
        db.styles,
        StylesCompanion.insert(
          workspaceId: k.workspace,
          job: k.job,
          number: k.page,
          element: 'base',
          payload: jsonEncode({
            'version': 1,
            'glyph': 'vector-1',
            'colors': staffColors,
          }),
        ),
        mode: InsertMode.insertOrIgnore,
      );
      for (final m in marks) {
        if (targets != null && !targets.contains(m.group)) {
          old.remove(m.id);
          previous.remove(m.group);
          continue;
        }
        (groups[m.group] ??= []).add(m.id);
        if (m.conflict != null) {
          b.insert(
            db.reviewIssues,
            ReviewIssuesCompanion.insert(
              workspaceId: k.workspace,
              job: k.job,
              number: k.page,
              element: '${m.id}:layout',
              noteId: m.id,
              kind: m.conflict!.name,
              bar: Value(m.bar),
              staff: Value(m.staff),
              revision: revision,
              payload: jsonEncode({
                'x': m.anchor.x,
                'y': m.anchor.y,
                'group': m.group,
              }),
            ),
          );
        }
        final payload = jsonEncode(m.toJson());
        if (old.remove(m.id) == payload) continue;
        b.insert(
          db.annotations,
          AnnotationsCompanion.insert(
            workspaceId: k.workspace,
            job: k.job,
            number: k.page,
            element: m.id,
            groupId: m.group,
            ordinal: m.ordinal,
            revision: revision,
            staff: Value(m.staff),
            bar: Value(m.bar),
            payload: payload,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
      for (final e in groups.entries) {
        final payload = jsonEncode(e.value);
        if (previous.remove(e.key) == payload) continue;
        b.insert(
          db.annotationGroups,
          AnnotationGroupsCompanion.insert(
            workspaceId: k.workspace,
            job: k.job,
            number: k.page,
            element: e.key,
            revision: revision,
            payload: payload,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
      if (old.isNotEmpty) {
        b.deleteWhere(
          db.annotations,
          (r) =>
              r.workspaceId.equals(k.workspace) &
              r.number.equals(k.page) &
              r.job.equals(k.job) &
              r.element.isIn(old.keys),
        );
      }
      if (previous.isNotEmpty) {
        b.deleteWhere(
          db.annotationGroups,
          (r) =>
              r.workspaceId.equals(k.workspace) &
              r.number.equals(k.page) &
              r.job.equals(k.job) &
              r.element.isIn(previous.keys),
        );
      }
    });
  }

  Stream<SheetMarks> watch(String id, int page) {
    final query = db.customSelect(
      r'''
        SELECT active,payload,palette,NULL AS layer FROM (
        SELECT p.active,a.payload,s.palette FROM pages g
        LEFT JOIN page_publications p USING(workspace_id,number)
        LEFT JOIN annotations a ON a.workspace_id=p.workspace_id AND a.number=p.number AND a.job=p.active
        LEFT JOIN project_settings s ON s.workspace_id=g.workspace_id
        WHERE g.workspace_id=? AND g.number=?
        ORDER BY a.staff,a.bar,json_extract(a.payload,'$.head[0]'),a.group_id,a.ordinal
        )
        UNION ALL SELECT NULL,payload,NULL,element FROM edit_layers
          WHERE workspace_id=? AND number IN (0,?)
      ''',
      variables: [Variable(id), Variable(page), Variable(id), Variable(page)],
      readsFrom: {
        db.pagePublications,
        db.annotations,
        db.projectSettings,
        db.editLayers,
      },
    );
    return Stream.multi((sink) {
      listeners++;
      final subscription = query
          .watch()
          .distinct(_same)
          .map<SheetMarks>((rows) {
            projections++;
            return (
              job: rows.firstOrNull?.readNullable<String>('active'),
              palette: Palette.values.byName(
                rows.firstOrNull?.readNullable<String>('palette') ?? 'staff',
              ),
              marks: projectMarks(
                [
                  for (final r in rows)
                    if (r.data['layer'] == null && r.data['payload'] != null)
                      Mark.fromJson(jsonDecode(r.data['payload'])),
                ],
                {
                  for (final r in rows)
                    if (r.data['layer'] != null)
                      r.read<String>('layer'): jsonDecode(
                        r.read<String>('payload'),
                      ),
                },
              ),
            );
          })
          .listen(
            sink.addSync,
            onError: sink.addErrorSync,
            onDone: sink.closeSync,
          );
      sink.onCancel = () async {
        await subscription.cancel();
        listeners--;
      };
    });
  }

  static bool _same(List<QueryRow> a, List<QueryRow> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      for (final key in a[i].data.keys) {
        if (a[i].data[key] != b[i].data[key]) return false;
      }
    }
    return true;
  }

  Stream<List<Concern>> issues(String id) => db
      .customSelect(
        r'''
    SELECT i.number,i.job,i.note_id,i.kind,i.payload FROM review_issues i
    JOIN page_publications p USING(workspace_id,number)
    WHERE i.workspace_id=? AND p.active=i.job
      AND NOT EXISTS (SELECT 1 FROM edit_layers e WHERE e.workspace_id=i.workspace_id AND e.number=i.number
        AND e.element='note/'||i.note_id AND i.kind LIKE 'layout%'
        AND (json_extract(e.payload,'$.deleted')=1 OR json_extract(e.payload,'$.x') IS NOT NULL))
    ORDER BY i.number,i.staff,i.bar,json_extract(i.payload,'$.x'),i.note_id,i.kind
  ''',
        variables: [Variable(id)],
        readsFrom: {db.reviewIssues, db.pagePublications, db.editLayers},
      )
      .watch()
      .distinct(_same)
      .map(
        (rows) => rows.map((r) {
          final pos = jsonDecode(r.read<String>('payload'));
          return (
            key: (
              workspace: id,
              page: r.read<int>('number'),
              job: r.read<String>('job'),
            ),
            uid: r.read<String>('note_id'),
            problem: Problem.values.byName(r.read('kind')),
            position: Pt(
              (pos['x'] as num).toDouble(),
              (pos['y'] as num).toDouble(),
            ),
          );
        }).toList(),
      );

  Future<void> setPalette(String id, Palette value) => db.transaction(() async {
    final prev = await (db.select(
      db.projectSettings,
    )..where((s) => s.workspaceId.equals(id))).getSingleOrNull();
    if ((prev?.palette ?? 'staff') == value.name) return;
    await db
        .into(db.projectSettings)
        .insertOnConflictUpdate(
          ProjectSetting(workspaceId: id, palette: value.name),
        );
    final old = await db.byId(id).getSingle();
    await (db.update(db.projects)..where((p) => p.workspaceId.equals(id)))
        .write(ProjectsCompanion(revision: Value(old.revision + 1)));
  });
}
