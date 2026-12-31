import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../domain/engines/layout/annotations.dart';
import '../../domain/library_repository.dart';
import '../../domain/page_geometry.dart';
import '../../domain/recognition.dart';
import '../../domain/use_cases/edit_marks.dart';
import '../database/workspace_database.dart';
import '../services/project_package.dart';
import 'editor.dart';

typedef SaveHook = Future<void> Function(String stage);
typedef ConflictChoice = Future<bool?> Function(
  Project local,
  int archiveRevision,
);

class ProjectArchive {
  ProjectArchive(this.db, this.root, this.inspect, this.newId);
  final WorkspaceDatabase db;
  final Directory root;
  final Future<List<PageGeometry>> Function(String) inspect;
  final String Function() newId;
  final _writes = <String, Future<void>>{};

  Future<ArchiveLink?> link(String id) => (db.select(
    db.archiveLinks,
  )..where((r) => r.workspaceId.equals(id))).getSingleOrNull();

  Future<ProjectPackage> snapshot(String id) => db.transaction(() async {
    final project = await db.byId(id).getSingle();
    final tables = <String, List<Json>>{};
    for (final t in portableTables) {
      final rows = await db
          .customSelect(
            'SELECT * FROM $t WHERE workspace_id=? ORDER BY rowid',
            variables: [Variable(id)],
          )
          .get();
      tables[t] = [
        for (final row in rows)
          Map<String, dynamic>.from(row.data)..remove('workspace_id'),
      ];
    }
    // Include published/pending batches and the most recent completed attempt per page.
    final keep = <(String, int)>{};
    for (final row in tables['page_publications']!) {
      for (final key in ['active', 'pending']) {
        if (row[key] != null) keep.add((row[key], row['number']));
      }
    }
    final pages = tables['recognition_pages']!;
    final seen = <int>{};
    for (final row in pages.reversed) {
      if (['ok', 'blank', 'review', 'failed'].contains(row['state']) &&
          seen.add(row['number'])) {
        keep.add((row['job'], row['number']));
      }
    }
    final jobs = keep.map((k) => k.$1).toSet();
    tables['recognition_jobs']!.removeWhere((r) => !jobs.contains(r['job']));
    for (final row in tables['recognition_jobs']!) {
      row['state'] = 'done';
    }
    for (final rows in tables.values) {
      rows.removeWhere(
        (r) =>
            r.containsKey('job') &&
            r.containsKey('number') &&
            !keep.contains((r['job'], r['number'])),
      );
    }
    for (final r in [...pages, ...tables['recognition_font_trials']!]) {
      if (r['failure'] != null) r['failure'] = '识别未成功，请检查设置后重试。';
      for (final field in ['details', 'payload']) {
        if (r[field] != null) {
          r[field] = jsonEncode(
            jsonDecode(
              r[field],
              reviver: (k, v) => k == 'error' && v != null ? '识别失败' : v,
            ),
          );
        }
      }
    }
    return ProjectPackage({
      'format': 'DuoScore',
      'version': 1,
      'project': project.projectId,
      'name': project.name,
      'sha256': project.digest,
      'revision': project.revision,
      'pages': List.generate(tables['pages']!.length, (i) => i + 1),
      'engines': tables['recognition_jobs']!
          .map((r) => r['engine'])
          .toSet()
          .toList(),
    }, tables);
  });

  Future<int> save(
    String id,
    String path, {
    SaveHook? hook,
    bool overwrite = false,
  }) async {
    final previous = _writes[id] ?? Future.value();
    final action = previous.then(
      (_) => _write(id, p.absolute(path), hook, overwrite),
    );
    final barrier = action.then<void>((_) {}, onError: (Object _) {});
    _writes[id] = barrier;
    try {
      return await action;
    } finally {
      if (identical(_writes[id], barrier)) _writes.remove(id);
    }
  }

  Future<int> _write(
    String id,
    String path,
    SaveHook? hook,
    bool overwrite,
  ) async {
    await _recover(id);
    final row = await db.byId(id).getSingle(), old = await link(id);
    final source = p.join(root.path, row.source);
    await guardDestination(path, '.duoscore', [
      source,
      old?.original,
    ], row.digest);
    final target = File(path), backup = File('$path.bak');
    final scratch = File('$path.$id.tmp');
    final temp = await scratch.exists()
        ? File('$path.${newId()}.tmp')
        : scratch;
    final exists = await target.exists();
    final before = exists ? (await ProjectPackage.read(path)).hash : null;
    final samePath = old?.target != null && p.equals(path, old!.target!);
    if (!overwrite && (samePath ? before != old.fingerprint : exists)) {
      throw const LibraryError('磁盘上的工程已移动或更改，请另存为新的工程文件。');
    }
    final pack = await snapshot(id);
    await hook?.call('snapshot');
    await temp.create(exclusive: true);
    try {
      final hash = await pack.pack(source, temp.path);
      final checked = await ProjectPackage.read(temp.path);
      requirePackage(
        checked.hash == hash && checked.package.revision == pack.revision,
      );
      if (exists) {
        if (await backup.exists()) {
          await ProjectPackage.read(backup.path);
        }
        final b = File('${temp.path}.bak');
        try {
          await target.copy(b.path);
          requirePackage(await fileHash(b) == before);
          await b.rename(backup.path);
        } finally {
          if (await b.exists()) await b.delete();
        }
      }
      await db
          .into(db.archiveLinks)
          .insertOnConflictUpdate(
            ArchiveLinksCompanion.insert(
              workspaceId: id,
              pending: Value(path),
              expected: Value(hash),
            ),
          );
      await hook?.call('beforeReplace');
      if ((await target.exists() ? await fileHash(target) : null) != before) {
        throw const LibraryError('保存期间文件发生变化，请另存。');
      }
      await temp.rename(path);
      await hook?.call('afterReplace');
      await _record(id, path, hash, pack.revision);
      return pack.revision;
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  Future<void> _record(String id, String path, String hash, int revision) =>
      db.transaction(() async {
        await (db.update(
          db.archiveLinks,
        )..where((r) => r.workspaceId.equals(id))).write(
          ArchiveLinksCompanion(
            target: Value(path),
            fingerprint: Value(hash),
            pending: const Value(null),
            expected: const Value(null),
          ),
        );
        await (db.update(db.projects)..where((r) => r.workspaceId.equals(id)))
            .write(ProjectsCompanion(archivedRevision: Value(revision)));
      });

  Future<void> recover(String id) async {
    await _writes[id];
    await _recover(id);
  }

  Future<void> _recover(String id) async {
    final row = await link(id);
    final path = row?.pending;
    if (path == null) return;
    try {
      final scratch = File('$path.$id.tmp');
      if (await scratch.exists() && await fileHash(scratch) == row!.expected) {
        await scratch.delete();
      }
      if (await File(path).exists() &&
          await fileHash(File(path)) == row!.expected) {
        final result = await ProjectPackage.read(path);
        final project = await db.byId(id).getSingle();
        if (result.hash == row.expected &&
            result.package.project == project.projectId &&
            result.package.digest == project.digest) {
          await _record(id, path, result.hash, result.package.revision);
          return;
        }
      }
    } on FileSystemException {
      return;
    } on LibraryError {
      /* Keep last verified revision. */
    }
    await (db.update(
      db.archiveLinks,
    )..where((r) => r.workspaceId.equals(id))).write(
      const ArchiveLinksCompanion(pending: Value(null), expected: Value(null)),
    );
  }

  Future<String?> open(String path, {ConflictChoice? choose}) async {
    final id = newId();
    final source = File(p.join(root.path, 'sources', '$id.pdf'));
    await source.parent.create(recursive: true);
    await source.create(exclusive: true);
    var installed = false;
    try {
      final result = await ProjectPackage.read(path, extract: source.path);
      final pack = result.package;
      final locals =
          await (db.select(db.projects)
                ..where((r) => r.projectId.equals(pack.project))
                ..orderBy([(r) => OrderingTerm.desc(r.opened)]))
              .get();
      for (final local in locals) {
        await recover(local.workspaceId);
        final project = await db.byId(local.workspaceId).getSingle();
        if (project.revision != project.archivedRevision) {
          if (choose == null) break;
          final restore = await choose(project, pack.revision);
          if (restore == null) return null;
          if (restore) return project.workspaceId;
          break;
        }
      }
      final geometry = await inspect(source.path);
      requirePackage(geometry.length == pack.count);
      for (final (i, g) in geometry.indexed) {
        final r = pack.tables['pages']![i];
        bool matches(String column, Box box) =>
            jsonEncode(jsonDecode(r[column])) ==
            jsonEncode([box.left, box.bottom, box.right, box.top]);
        requirePackage(
          r['number'] == i + 1 &&
              g.width == r['width'] &&
              g.height == r['height'] &&
              g.rotation == r['rotation'] &&
              g.unit == r['unit'] &&
              matches('media_box', g.media) &&
              matches('crop_box', g.crop),
        );
      }
      await db.transaction(() async {
        await db
            .into(db.projects)
            .insert(
              Project(
                workspaceId: id,
                projectId: pack.project,
                name: pack.header['name'],
                digest: pack.digest,
                source: p.relative(source.path, from: root.path),
                opened: DateTime.now().microsecondsSinceEpoch,
                revision: pack.revision,
                archivedRevision: pack.revision,
              ),
            );
        await db.batch((batch) {
          for (final t in portableTables) {
            final table = db.allTables.singleWhere(
              (v) => v.actualTableName == t,
            );
            final cols = table.$columns
                .map((c) => c.$name)
                .where((v) => v != 'workspace_id')
                .toList();
            final sql =
                'INSERT INTO $t (workspace_id,${cols.join(',')}) VALUES (?,${List.filled(cols.length, '?').join(',')})';
            for (final r in pack.tables[t]!) {
              requirePackage(
                r.length == cols.length &&
                    cols.every(r.containsKey) &&
                    !['queued', 'running'].contains(r['state']),
              );
              for (final k in ['settings', 'payload', 'details']) {
                if (r[k] != null) {
                  requirePackage(
                    t == 'annotation_groups'
                        ? jsonDecode(r[k]) is List
                        : jsonDecode(r[k]) is Map,
                  );
                }
              }
              if (t == 'recognition_jobs') {
                requirePackage(r['digest'] == pack.digest);
              }
              if (t == 'recognition_settings') {
                final options = RecognitionOptions.fromJson(
                  jsonDecode(r['settings']),
                );
                requirePackage(
                  templates.contains(options.mode) &&
                      options.overrides.entries.every(
                        (e) =>
                            e.key > 0 &&
                            e.key <= pack.count &&
                            templates.contains(e.value),
                      ),
                );
              }
              if (t == 'project_settings') Palette.values.byName(r['palette']);
              if (t == 'annotations') Mark.fromJson(jsonDecode(r['payload']));
              batch.customStatement(sql, [id, ...cols.map((c) => r[c])]);
            }
          }
        });
        final editor = Editor(db, id);
        for (final r in pack.tables['page_publications']!) {
          final marks = await editor.marks((
            workspace: id,
            page: r['number'] as int,
            job: r['active'] as String,
          ));
          for (final m in marks) {
            final d = m.glyph.digit;
            requirePackage(
              d.number >= 1 &&
                  d.number <= 7 &&
                  d.alter.abs() <= 8 &&
                  d.dots.abs() <= 16 &&
                  m.glyph.unit > 0 &&
                  m.glyph.unit.isFinite &&
                  fonts.contains(m.style['font'] ?? 'DuoScore'),
            );
          }
        }
        final isBackup = p.extension(path).toLowerCase() != '.duoscore';
        await db
            .into(db.archiveLinks)
            .insert(
              ArchiveLink(
                workspaceId: id,
                target: isBackup ? null : p.absolute(path),
                fingerprint: isBackup ? null : result.hash,
              ),
            );
      });
      installed = true;
      return id;
    } finally {
      if (!installed && await source.exists()) await source.delete();
    }
  }
}
