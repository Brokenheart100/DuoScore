import 'package:drift/drift.dart';

import 'workspace_database.dart' show Projects;
import 'music_tables.dart';
import 'recognition_tables.dart';

@DataClassName('AnnotationRow')
class Annotations extends MusicElement {
  TextColumn get groupId => text()();
  IntColumn get ordinal => integer()();
}

class AnnotationGroups extends MusicElement {}

class Styles extends BatchElement {}

class ProjectSettings extends ScopedTable {
  @override
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
  TextColumn get palette => text()();
  @override
  Set<Column> get primaryKey => {workspaceId};
}

class PageMasks extends ScopedTable {
  @override
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
  TextColumn get job => text()();
  IntColumn get number => integer()();
  IntColumn get pixelsWide => integer()();
  IntColumn get pixelsHigh => integer()();
  RealColumn get sx => real()();
  RealColumn get sy => real()();
  BlobColumn get compressed => blob()();
  @override
  Set<Column> get primaryKey => {workspaceId, job, number};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY(workspace_id,job,number) REFERENCES recognition_pages(workspace_id,job,number) ON DELETE CASCADE',
  ];
}

/// Page zero contains workspace defaults and named presets. User data has
/// no cascading dependency on recognition job IDs.
class EditLayers extends ScopedTable {
  IntColumn get number => integer()();
  TextColumn get element => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, number, element};
}

class PendingEdits extends EditLayers {}
