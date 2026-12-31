import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/recognition.dart';
import '../database/music_store.dart';
import '../database/workspace_database.dart';

typedef Snapshot = Map<String, Json>;
typedef Delta = ({String table, Json? before, Json? after});
typedef Command = ({String name, int revision, List<Delta> changes});

/// Only mutable rows participate. Never rewind an engine job or restore a
/// whole database over concurrently published pages.
class EditHistory {
  EditHistory(this.db, this.id);
  final WorkspaceDatabase db;
  final String id;
  final _past = <Command>[], _future = <Command>[];
  List<Command> get commands => List.unmodifiable(_past);
  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _future.isNotEmpty;
  bool _busy = false;
  Future<int> revision() async => (await db.byId(id).getSingle()).revision;
  static const music = {
    'corrections',
    'context_events',
    'review_issues',
    'annotations',
    'annotation_groups',
    'styles',
  };
  static const layers = {'edit_layers', 'pending_edits'};
  static const tables = {
    ...music,
    ...layers,
    'page_publications',
    'project_settings',
  };

  Future<Snapshot> snapshot({Set<String> only = tables, int? page}) async {
    final out = <String, Json>{};
    for (final table in only) {
      if (!tables.contains(table)) throw StateError('Unknown edit table');
      final scoped = page != null && table != 'project_settings';
      final rows = await db
          .customSelect(
            'SELECT * FROM $table WHERE workspace_id=? ${scoped ? "AND number IN (0,?)" : ""}',
            variables: [Variable(id), if (scoped) Variable(page)],
          )
          .get();
      for (final row in rows) {
        final data = row.data;
        out[jsonEncode([table, data['number'], data['job'], data['element']])] =
            data;
      }
    }
    return out;
  }

  Future<void> _bump(int rev) async {
    final count =
        await (db.update(db.projects)
              ..where((p) => p.workspaceId.equals(id) & p.revision.equals(rev)))
            .write(ProjectsCompanion(revision: Value(rev + 1)));
    if (count != 1) throw StateError('工程修订已改变');
  }

  Future<T> run<T>(
    PageKey k,
    String name,
    Future<T> Function() work, {
    int? expected,
    Set<String> only = layers,
    bool whole = false,
  }) async {
    if (_busy) throw StateError('正在提交上一条命令');
    _busy = true;
    try {
      Command? command;
      final result = await db.transaction(() async {
        final rev = await revision();
        final pub =
            await (db.select(db.pagePublications)..where(
                  (p) => p.workspaceId.equals(id) & p.number.equals(k.page),
                ))
                .getSingle();
        if (k.workspace != id ||
            pub.active != k.job ||
            expected != null && rev != expected) {
          throw StateError('批次或修订已改变，请刷新后重试');
        }
        Future<Snapshot> read() =>
            snapshot(only: only, page: whole ? null : k.page);
        final old = await read();
        final value = await work();
        final next = await read();
        final changes = <Delta>[];
        for (final key in {...old.keys, ...next.keys}) {
          if (jsonEncode(old[key]) == jsonEncode(next[key])) continue;
          changes.add((
            table: jsonDecode(key)[0] as String,
            before: old[key],
            after: next[key],
          ));
        }
        if (changes.isNotEmpty) {
          final now = await revision();
          if (now == rev) {
            await _bump(rev);
          } else if (now != rev + 1) {
            throw StateError('一次操作只能提交一次修订');
          }
          command = (name: name, revision: rev + 1, changes: changes);
        }
        return value;
      });
      if (command != null) {
        _past.add(command!);
        _future.clear();
      }
      return result;
    } finally {
      _busy = false;
    }
  }

  Future<void> undo() => _replay(_past, _future, true);
  Future<void> redo() => _replay(_future, _past, false);

  Future<void> _replay(List<Command> from, List<Command> to, bool undo) async {
    if (from.isEmpty || _busy) return;
    _busy = true;
    try {
      final cmd = from.last;
      await db.transaction(() async {
        final rev = await revision();
        final touched = <String>{};
        for (final change in cmd.changes) {
          final table = change.table;
          final current = undo ? change.after : change.before;
          final target = undo ? change.before : change.after;
          final row = current ?? target!;
          final keys = [
            'workspace_id',
            'number',
            'job',
            'element',
          ].where(row.containsKey);
          final where = keys.map((k) => '$k=?').join(' AND ');
          final values = [for (final key in keys) row[key]];
          final actual =
              (await db
                      .customSelect(
                        'SELECT * FROM $table WHERE $where',
                        variables: [
                          for (final v in values)
                            if (v is int)
                              Variable(v)
                            else
                              Variable(v as String),
                        ],
                      )
                      .getSingleOrNull())
                  ?.data;
          if (jsonEncode(actual) != jsonEncode(current)) {
            throw StateError('该对象已有后续修改，未覆盖');
          }
          if (target == null) {
            await db.customStatement('DELETE FROM $table WHERE $where', values);
          } else {
            final cols = target.keys.join(',');
            final slots = List.filled(target.length, '?').join(',');
            await db.customStatement(
              'INSERT OR REPLACE INTO $table ($cols) VALUES ($slots)',
              target.values.toList(),
            );
          }
          touched.add(table);
        }
        await _bump(rev);
        db.markTablesUpdated(
          db.allTables
              .where((t) => touched.contains(t.actualTableName))
              .toSet(),
        );
      });
      to.add(from.removeLast());
    } finally {
      _busy = false;
    }
  }
}
