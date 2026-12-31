import 'package:drift/drift.dart';

import 'workspace_database.dart' show Projects;

abstract class ScopedTable extends Table {
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
}

class RecognitionSettings extends ScopedTable {
  TextColumn get settings => text()();
  @override
  Set<Column> get primaryKey => {workspaceId};
}

class RecognitionJobs extends ScopedTable {
  TextColumn get job => text()();
  TextColumn get digest => text()();
  TextColumn get settings => text()();
  TextColumn get engine => text()();
  IntColumn get created => integer()();
  IntColumn get revision => integer()();
  TextColumn get state => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, job};
}

class RecognitionPages extends ScopedTable {
  TextColumn get job => text()();
  IntColumn get number => integer()();
  TextColumn get mode => text()();
  TextColumn get state => text()();
  TextColumn get details => text().nullable()();
  TextColumn get selected => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get failure => text().nullable()();
  @override
  Set<Column> get primaryKey => {workspaceId, job, number};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY(workspace_id, number) REFERENCES pages(workspace_id, number) ON DELETE CASCADE',
    'FOREIGN KEY(workspace_id,job) REFERENCES recognition_jobs(workspace_id,job) ON DELETE CASCADE',
  ];
}

class PagePublications extends ScopedTable {
  IntColumn get number => integer()();
  TextColumn get active => text()();
  TextColumn get pending => text().nullable()();
  @override
  Set<Column> get primaryKey => {workspaceId, number};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY(workspace_id, number) REFERENCES pages(workspace_id, number) ON DELETE CASCADE',
    'FOREIGN KEY(workspace_id,active,number) REFERENCES recognition_pages(workspace_id,job,number)',
    'FOREIGN KEY(workspace_id,pending,number) REFERENCES recognition_pages(workspace_id,job,number)',
  ];
}

class RecognitionCache extends ScopedTable {
  TextColumn get fingerprint => text()();
  TextColumn get raw => text()();
  TextColumn get checksum => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, fingerprint};
}

abstract class BatchElement extends ScopedTable {
  TextColumn get job => text()();
  IntColumn get number => integer()();
  TextColumn get element => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, job, number, element};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY(workspace_id, job, number) REFERENCES recognition_pages(workspace_id, job, number) ON DELETE CASCADE',
  ];
}

class RecognitionFontTrials extends BatchElement {}

class Systems extends BatchElement {}

class Staves extends BatchElement {}

class Measures extends BatchElement {}

class Chords extends BatchElement {}

class Notes extends BatchElement {}
