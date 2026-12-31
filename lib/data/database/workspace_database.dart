import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'recognition_tables.dart';
import 'music_tables.dart';
import 'annotation_tables.dart';

part 'workspace_database.g.dart';

class Projects extends Table {
  TextColumn get workspaceId => text()();
  TextColumn get projectId => text()();
  TextColumn get name => text()();
  TextColumn get digest => text()();
  TextColumn get source => text()();
  IntColumn get opened => integer()();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  IntColumn get archivedRevision => integer().nullable()();
  @override
  Set<Column> get primaryKey => {workspaceId};
}

class Pages extends Table {
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  RealColumn get width => real()();
  RealColumn get height => real()();
  IntColumn get rotation => integer()();
  RealColumn get unit => real()();
  TextColumn get mediaBox => text()();
  TextColumn get cropBox => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, number};
}

class ArchiveLinks extends Table {
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
  TextColumn get original => text().nullable()();
  TextColumn get target => text().nullable()();
  TextColumn get fingerprint => text().nullable()();
  TextColumn get pending => text().nullable()();
  TextColumn get expected => text().nullable()();
  @override
  Set<Column> get primaryKey => {workspaceId};
}

@DriftDatabase(
  tables: [
    Projects,
    Pages,
    RecognitionSettings,
    RecognitionJobs,
    RecognitionPages,
    PagePublications,
    RecognitionCache,
    RecognitionFontTrials,
    Systems,
    Staves,
    Measures,
    Chords,
    Notes,
    ContextEvents,
    Corrections,
    ReviewIssues,
    Annotations,
    AnnotationGroups,
    Styles,
    ProjectSettings,
    PageMasks,
    EditLayers,
    PendingEdits,
    ArchiveLinks,
  ],
)
class WorkspaceDatabase extends _$WorkspaceDatabase {
  WorkspaceDatabase(super.executor);
  factory WorkspaceDatabase.file(File file) =>
      WorkspaceDatabase(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 1 || from >= 7 || to != 7) {
        throw StateError('不支持的工作区版本 $from，请检查应用版本。');
      }
      final file = (await customSelect(
        'PRAGMA database_list',
      ).get()).first.read<String>('file');
      if (file.isNotEmpty) {
        await customStatement('VACUUM INTO ?', [
          '$file.v$from.${DateTime.now().microsecondsSinceEpoch}.bak',
        ]);
      }
      await transaction(() async {
        for (final table in allTables) {
          final introduced = switch (table.actualTableName) {
            'projects' || 'pages' => 1,
            'context_events' || 'corrections' || 'review_issues' => 3,
            'annotations' ||
            'annotation_groups' ||
            'styles' ||
            'project_settings' => 4,
            'page_masks' => 5,
            'edit_layers' || 'pending_edits' => 6,
            'archive_links' => 7,
            _ => 2,
          };
          if (introduced > from) await m.createTable(table);
        }
        if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
          throw StateError('迁移后外键检查失败');
        }
      });
    },
    beforeOpen: (_) async => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> insertWorkspace(Project project, List<Page> records) =>
      transaction(() async {
        await into(projects).insert(project);
        await batch((b) => b.insertAll(pages, records));
      });

  Stream<List<Project>> recent() =>
      (select(projects)
            ..orderBy([(p) => OrderingTerm.desc(p.opened)])
            ..limit(30))
          .watch();

  SimpleSelectStatement<$ProjectsTable, Project> byId(String id) =>
      select(projects)..where((p) => p.workspaceId.equals(id));

  Future<List<Page>> orderedPages(String id) =>
      (select(pages)
            ..where((p) => p.workspaceId.equals(id))
            ..orderBy([(p) => OrderingTerm.asc(p.number)]))
          .get();

  Future<int> touch(String id) =>
      (update(projects)..where((p) => p.workspaceId.equals(id))).write(
        ProjectsCompanion(opened: Value(DateTime.now().microsecondsSinceEpoch)),
      );
}
