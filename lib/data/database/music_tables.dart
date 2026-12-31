import 'package:drift/drift.dart';

import 'recognition_tables.dart';
import 'workspace_database.dart' show Projects;

abstract class MusicElement extends BatchElement {
  @override
  TextColumn get workspaceId =>
      text().references(Projects, #workspaceId, onDelete: KeyAction.cascade)();
  IntColumn get staff => integer().nullable()();
  IntColumn get bar => integer().nullable()();
  IntColumn get revision => integer()();
}

class ContextEvents extends MusicElement {}

class Corrections extends MusicElement {}

class ReviewIssues extends MusicElement {
  TextColumn get kind => text()();
  TextColumn get noteId => text()();
}
