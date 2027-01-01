import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/library_repository.dart';
import '../../domain/models/music.dart';
import '../../domain/use_cases/score_music.dart';
import 'music_store.dart';
import 'annotation_store.dart';
import '../repositories/editor.dart';
import '../../domain/recognition.dart';
import '../../domain/recognition_status.dart';
import '../services/audiveris.dart';
import 'workspace_database.dart';

/// The job ID doubles as the immutable batch ID for each requested page.
class RecognitionStore {
  RecognitionStore(this.db, {this.beforeCheckpoint});
  final WorkspaceDatabase db;
  final void Function(int)? beforeCheckpoint;

  /// Marks jobs and pages left in flight by a previous process as interrupted.
  /// Returns the number of page checkpoints marked interrupted.
  Future<int> recover() => db.transaction(() async {
    final pages =
        await (db.update(
          db.recognitionPages,
        )..where((r) => r.state.isIn(['queued', 'running']))).write(
          const RecognitionPagesCompanion(state: Value('interrupted')),
        );
    await (db.update(db.recognitionJobs)
          ..where((j) => j.state.equals('running')))
        .write(const RecognitionJobsCompanion(state: Value('interrupted')));
    return pages;
  });

  Future<RecognitionOptions> options(String id) async {
    final row = await (db.select(
      db.recognitionSettings,
    )..where((r) => r.workspaceId.equals(id))).getSingleOrNull();
    return row == null
        ? const RecognitionOptions()
        : RecognitionOptions.fromJson(jsonDecode(row.settings));
  }

  Future<void> configure(String id, RecognitionOptions options) =>
      db.transaction(() async {
        if (jsonEncode((await this.options(id)).toJson()) !=
            jsonEncode(options.toJson())) {
          await _increment(id);
        }
        await db
            .into(db.recognitionSettings)
            .insertOnConflictUpdate(
              RecognitionSettingsCompanion.insert(
                workspaceId: id,
                settings: jsonEncode(options.toJson()),
              ),
            );
      });

  Future<void> begin(
    Score score,
    String job,
    List<int> pages,
    RecognitionOptions config,
    String identity,
  ) => db.transaction(() async {
    final project = await db.byId(score.id).getSingle();
    if (project.digest != score.digest) {
      throw const RecognitionFailure('source', '原稿已更改');
    }
    await configure(score.id, config);
    await db
        .into(db.recognitionJobs)
        .insert(
          RecognitionJobsCompanion.insert(
            workspaceId: score.id,
            job: job,
            digest: score.digest,
            settings: jsonEncode(config.toJson()),
            engine: identity,
            revision: project.revision,
            created: DateTime.now().microsecondsSinceEpoch,
            state: 'running',
          ),
        );
    await db.batch(
      (b) => b.insertAll(db.recognitionPages, [
        for (final n in pages)
          RecognitionPagesCompanion.insert(
            workspaceId: score.id,
            job: job,
            number: n,
            mode: config.effective(n),
            state: 'queued',
          ),
      ]),
    );
  });

  Future<bool> claim(String id, String job, int n) async {
    final changed =
        await (db.update(db.recognitionPages)..where(
              (r) =>
                  r.workspaceId.equals(id) &
                  r.job.equals(job) &
                  r.number.equals(n) &
                  r.state.equals('queued'),
            ))
            .write(const RecognitionPagesCompanion(state: Value('running')));
    return changed == 1;
  }

  Future<void> finish(String id, String job, String state) => db.transaction(
    () async {
      await (db.update(db.recognitionJobs)..where(
            (r) =>
                r.workspaceId.equals(id) &
                r.job.equals(job) &
                r.state.equals('running'),
          ))
          .write(RecognitionJobsCompanion(state: Value(state)));
      await (db.update(db.recognitionPages)..where(
            (r) =>
                r.workspaceId.equals(id) &
                r.job.equals(job) &
                r.state.isIn(['queued', 'running']),
          ))
          .write(
            RecognitionPagesCompanion(
              state: Value(state == 'cancelled' ? 'cancelled' : 'interrupted'),
            ),
          );
    },
  );

  Future<String?> cached(String id, String key) async {
    final row =
        await (db.select(db.recognitionCache)..where(
              (r) => r.workspaceId.equals(id) & r.fingerprint.equals(key),
            ))
            .getSingleOrNull();
    return row != null && fingerprint(row.raw) == row.checksum ? row.raw : null;
  }

  Future<void> fail(String id, String job, int n, String message) =>
      db.transaction(() async {
        final changed =
            await (db.update(db.recognitionPages)..where(
                  (r) =>
                      r.workspaceId.equals(id) &
                      r.job.equals(job) &
                      r.number.equals(n) &
                      r.state.equals('running'),
                ))
                .write(
                  RecognitionPagesCompanion(
                    state: const Value('failed'),
                    failure: Value(message),
                  ),
                );
        if (changed > 0) await _increment(id);
      });

  Future<bool> commit(
    Score score,
    String job,
    int number,
    Json result,
    StopToken token,
  ) => db.transaction(() async {
    token.check();
    final id = score.id;
    final task =
        await (db.select(db.recognitionJobs)
              ..where((j) => j.workspaceId.equals(id) & j.job.equals(job)))
            .getSingleOrNull();
    final check =
        await (db.select(db.recognitionPages)..where(
              (r) =>
                  r.workspaceId.equals(id) &
                  r.job.equals(job) &
                  r.number.equals(number),
            ))
            .getSingleOrNull();
    if (task == null || task.state != 'running' || check?.state != 'running') {
      return false;
    }
    final meta = result['meta'] as Json;
    final project = await db.byId(id).getSingle();
    if (task.digest != project.digest ||
        score.digest != project.digest ||
        meta['sha256'] != score.digest ||
        meta['page'] != number ||
        task.engine != result['identity'] ||
        check!.mode != result['mode']) {
      throw const RecognitionFailure('stale', '原稿、批次或引擎配置已改变');
    }
    final notes = (result['notes'] as List).cast<Json>();
    final trials = (result['trials'] as List).cast<Json>();
    final state = result['status'] as String;
    final success = state == 'ok' || state == 'review';
    final selected = result['selected'] as String?;
    if (success &&
        (notes.isEmpty ||
            !trials.any(
              (t) => t['effective'] == selected && t['error'] == null,
            ))) {
      throw const RecognitionFailure('output', '结果不完整');
    }
    final summary = Map<String, dynamic>.of(result)
      ..remove('notes')
      ..remove('cache')
      ..remove('foreground');
    summary['count'] = notes.length;
    final publishedHeads = <Head>[];
    await db.batch((b) {
      for (final t in trials) {
        b.insert(
          db.recognitionFontTrials,
          RecognitionFontTrialsCompanion.insert(
            workspaceId: id,
            job: job,
            number: number,
            element: t['request'],
            payload: jsonEncode(t),
          ),
        );
      }
      for (final e in (result['cache'] as Map<String, String>).entries) {
        b.insert(
          db.recognitionCache,
          RecognitionCacheCompanion.insert(
            workspaceId: id,
            fingerprint: e.key,
            raw: e.value,
            checksum: fingerprint(e.value),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
      if (!success) return;
      final systems = <String>{},
          staves = <String>{},
          measures = <String>{},
          chords = <String>{};
      for (final (index, note) in notes.indexed) {
        final uid = fingerprint([id, job, number, index]).substring(0, 24);
        publishedHeads.add(Head({...note, 'uid': uid}));
        final sys = note['system'].toString(), staff = note['staff'].toString();
        final measure = '$sys/${note["measure"]}',
            chord = '$sys/${note["chord"]}';
        if (systems.add(sys)) {
          b.insert(
            db.systems,
            SystemsCompanion.insert(
              workspaceId: id,
              job: job,
              number: number,
              element: sys,
              payload: jsonEncode({'source': sys}),
            ),
          );
        }
        if (note['staff'] != null && staves.add(staff)) {
          b.insert(
            db.staves,
            StavesCompanion.insert(
              workspaceId: id,
              job: job,
              number: number,
              element: staff,
              payload: jsonEncode({'system': sys, 'spacing': note['spacing']}),
            ),
          );
        }
        if (note['measure'] != '' && measures.add(measure)) {
          b.insert(
            db.measures,
            MeasuresCompanion.insert(
              workspaceId: id,
              job: job,
              number: number,
              element: measure,
              payload: jsonEncode({'system': sys, 'source': note['measure']}),
            ),
          );
        }
        if (note['chord'] != null && chords.add(chord)) {
          b.insert(
            db.chords,
            ChordsCompanion.insert(
              workspaceId: id,
              job: job,
              number: number,
              element: chord,
              payload: jsonEncode({
                'system': sys,
                'voice': note['voice'],
                'measure': measure,
              }),
            ),
          );
        }
        b.insert(
          db.notes,
          NotesCompanion.insert(
            workspaceId: id,
            job: job,
            number: number,
            element: uid,
            payload: jsonEncode({
              ...note,
              'uid': uid,
              'template': selected,
              'batch': job,
            }),
          ),
        );
      }
    });
    if (success) {
      final k = (workspace: id, page: number, job: job);
      final music = scoreMusic(publishedHeads, const []);
      await MusicStore(db).writeNotes(k, music, project.revision + 1);
      if (result['foreground'] case final Uint8List bytes) {
        final scale = (meta['scale'] as num).toDouble();
        if (meta['origin'][0] != 0 || meta['origin'][1] != 0) {
          throw const RecognitionFailure('geometry', '占用图原点与页面不一致');
        }
        await db
            .into(db.pageMasks)
            .insert(
              PageMask(
                workspaceId: id,
                job: job,
                number: number,
                pixelsWide: meta['pixels'][0],
                pixelsHigh: meta['pixels'][1],
                sx: scale,
                sy: scale,
                compressed: bytes,
              ),
            );
      }
      await AnnotationStore(db).write(k, music, project.revision + 1);
    }
    beforeCheckpoint?.call(number);
    token.check();
    final message = state == 'failed'
        ? trials.map((t) => '${t["request"]} ${t["error"]}').join(' · ')
        : null;
    await (db.update(db.recognitionPages)..where(
          (r) =>
              r.workspaceId.equals(id) &
              r.job.equals(job) &
              r.number.equals(number),
        ))
        .write(
          RecognitionPagesCompanion(
            state: Value(state),
            selected: Value(selected),
            reason: Value(result['reason']),
            details: Value(jsonEncode(summary)),
            failure: Value(message),
          ),
        );
    if (success || state == 'blank') {
      final publication =
          await (db.select(db.pagePublications)..where(
                (r) => r.workspaceId.equals(id) & r.number.equals(number),
              ))
              .getSingleOrNull();
      if (publication == null) {
        await db
            .into(db.pagePublications)
            .insert(
              PagePublicationsCompanion.insert(
                workspaceId: id,
                number: number,
                active: job,
              ),
            );
        await _increment(id);
      } else {
        final active =
            await (db.select(db.recognitionPages)..where(
                  (r) =>
                      r.workspaceId.equals(id) &
                      r.number.equals(number) &
                      r.job.equals(publication.active),
                ))
                .getSingle();
        final same =
            jsonDecode(active.details!)['decisionKey'] ==
                summary['decisionKey'] &&
            active.selected == selected;
        if (!same || publication.pending != null) await _increment(id);
        await (db.update(
              db.pagePublications,
            )..where((r) => r.workspaceId.equals(id) & r.number.equals(number)))
            .write(
              PagePublicationsCompanion(pending: Value(same ? null : job)),
            );
      }
    } else {
      await _increment(id);
    }
    token.check();
    return true;
  });

  Future<void> _increment(String id) async {
    await db.customUpdate(
      'UPDATE projects SET revision=revision+1 WHERE workspace_id=?',
      variables: [Variable(id)],
      updates: {db.projects},
    );
  }

  Future<void> accept(String id, int number, String job) async {
    final editor = Editor(db, id);
    await editor.confirm(await editor.preview(number, job));
  }

  Stream<List<RecognitionStatus>> statuses(String id) => db
      .customSelect(
        '''
SELECT r.*,p.active,p.pending FROM recognition_pages r
LEFT JOIN page_publications p USING (workspace_id,number)
WHERE r.workspace_id=? AND r.rowid IN (
 SELECT MAX(rowid) FROM recognition_pages WHERE workspace_id=? GROUP BY number
) ORDER BY number
''',
        variables: [Variable(id), Variable(id)],
        readsFrom: {db.recognitionPages, db.pagePublications},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            RecognitionStatus(
              r.read('number'),
              r.read('job'),
              r.read('state'),
              r.read('mode'),
              r.readNullable('selected'),
              r.readNullable('failure'),
              r.readNullable('reason'),
              jsonDecode(r.readNullable<String>('details') ?? '{}'),
              r.readNullable('active'),
              r.readNullable('pending'),
            ),
        ],
      );

  // The latest attempt may be pending or failed. Fetch the same published
  // batch as the noteheads, including signs with no following note.
  Future<Json> overlayDetails(String id, int page, String job) async {
    final row =
        await (db.select(db.recognitionPages)..where(
              (r) =>
                  r.workspaceId.equals(id) &
                  r.number.equals(page) &
                  r.job.equals(job),
            ))
            .getSingleOrNull();
    return jsonDecode(row?.details ?? '{}') as Json;
  }

  Future<List<Json>> heads(String id, int page, String job) async {
    final rows =
        await (db.select(db.notes)..where(
              (n) =>
                  n.workspaceId.equals(id) &
                  n.job.equals(job) &
                  n.number.equals(page),
            ))
            .get();
    return [for (final r in rows) jsonDecode(r.payload) as Json];
  }
}
