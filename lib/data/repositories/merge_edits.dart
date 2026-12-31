part of 'editor.dart';

class MergePreview {
  MergePreview(
    this.old,
    this.next,
    this.revision,
    this.plan,
    this.edits,
    this.regions,
    this.rules,
  );
  final PageKey old, next;
  final int revision;
  final MatchPlan plan;
  final Map<String, Json> edits;
  final List<MusicEdit> regions;
  final Map<String, Json> rules;
  int get bound => edits.keys.where(plan.matched.containsKey).length;
  int get pending => edits.length - bound;
}

extension MergeEdits on Editor {
  Stream<List<PendingEdit>> pending() => (db.select(
    db.pendingEdits,
  )..where((r) => r.workspaceId.equals(id))).watch();

  Future<MergePreview> preview(int page, String batch) =>
      db.transaction(() async {
        final pub =
            await (db.select(db.pagePublications)..where(
                  (p) => p.workspaceId.equals(id) & p.number.equals(page),
                ))
                .getSingle();
        if (pub.pending != batch) throw StateError('候选批次已变化');
        final old = (workspace: id, page: page, job: pub.active),
            next = (workspace: id, page: page, job: batch);
        final music = await MusicStore(db).open(old);
        final heads = music.notes
            .map((n) => n.head)
            .where((h) => h.data['manualPitch'] == null)
            .toList();
        final fresh =
            await (db.select(db.notes)..where(
                  (r) =>
                      r.workspaceId.equals(id) &
                      r.number.equals(page) &
                      r.job.equals(batch),
                ))
                .get();
        final plan = reconcile(heads, [
          for (final row in fresh) Head(jsonDecode(row.payload)),
        ]);
        final layers = await store.layers(old);
        final automatic = await store.load(old);
        final byId = {
          for (final m in automatic)
            for (final uid in m.aliases) uid: m,
        };
        final rules = await store.rules(old);
        final edits = <String, Json>{};
        for (final h in heads) {
          final uid = h.id;
          final m = byId[uid];
          final edit = layers['note/$uid'];
          final group = layers['group/${m?.group}'];
          final corrections = music.edits
              .where((e) => e.anchor == uid)
              .map((e) => e.toJson())
              .toList();
          if (edit == null &&
              group == null &&
              corrections.isEmpty &&
              !rules.containsKey(m?.group)) {
            continue;
          }
          edits[uid] = {
            'old': h.data,
            'mark': m?.toJson(),
            'patch': edit ?? <String, dynamic>{},
            'corrections': corrections,
            'groupStyle': ?group,
            if (rules.containsKey(m?.group)) 'rule': rules[m?.group]!.toJson(),
            'reason': plan.unresolved[uid],
          };
        }
        return MergePreview(
          old,
          next,
          music.revision,
          plan,
          edits,
          music.edits
              .where((e) => e.anchor == null || e.anchor!.startsWith('added-'))
              .toList(),
          {for (final e in rules.entries) e.key: e.value.toJson()},
        );
      });

  Future<void> _correction(PageKey k, MusicEdit e) async {
    await db
        .into(db.corrections)
        .insertOnConflictUpdate(
          CorrectionsCompanion.insert(
            workspaceId: id,
            job: k.job,
            number: k.page,
            element: e.id,
            revision: await history.revision() + 1,
            staff: Value(e.staff),
            bar: Value(e.start),
            payload: jsonEncode(e.toJson()),
          ),
        );
  }

  Future<void> _rule(PageKey k, String key, Json value) async {
    await db
        .into(db.styles)
        .insertOnConflictUpdate(
          StylesCompanion.insert(
            workspaceId: id,
            job: k.job,
            number: k.page,
            element: 'layout/$key',
            payload: jsonEncode(value),
          ),
        );
  }

  Future<void> _bind(PageKey k, String uid, Json detail, Mark? m) async {
    final patch = Map<String, dynamic>.from(detail['patch']);
    if (patch.isNotEmpty) {
      patch['stable'] ??= detail['old']['uid'];
      await _put(k.page, 'note/$uid', patch);
    }
    for (final edit in detail['corrections']) {
      await _correction(
        k,
        MusicEdit.fromJson({...Map<String, dynamic>.from(edit), 'anchor': uid}),
      );
    }
    if (m != null) {
      if (detail['groupStyle'] != null) {
        await _put(k.page, 'group/${m.group}', detail['groupStyle']);
      }
      if (detail['rule'] != null) await _rule(k, m.group, detail['rule']);
    }
  }

  Future<void> confirm(MergePreview v) => history.run(
    v.old,
    '合并重识别',
    () async {
      final k = v.next;
      final count =
          await (db.update(db.pagePublications)..where(
                (r) =>
                    r.workspaceId.equals(id) &
                    r.number.equals(k.page) &
                    r.pending.equals(k.job),
              ))
              .write(
                PagePublicationsCompanion(
                  active: Value(k.job),
                  pending: const Value(null),
                ),
              );
      if (count != 1) throw StateError('候选已更新，请重新预览');
      final dest = {for (final m in await store.load(k)) m.id: m};
      for (final uid in v.edits.keys) {
        await _put(k.page, 'note/$uid', {});
      }
      for (final e in v.regions) {
        await _correction(k, e);
      }
      if (v.rules['page'] != null) await _rule(k, 'page', v.rules['page']!);
      for (final entry in v.edits.entries) {
        final uid = v.plan.matched[entry.key];
        final detail = entry.value;
        if (uid == null ||
            !dest.containsKey(uid) && (detail['patch'] as Map).isNotEmpty) {
          await db
              .into(db.pendingEdits)
              .insert(
                PendingEdit(
                  workspaceId: id,
                  number: k.page,
                  element: '${v.old.job}/${entry.key}',
                  payload: jsonEncode(detail),
                ),
              );
        } else {
          await _bind(k, uid, detail, dest[uid]);
        }
      }
      await _refresh(k);
    },
    expected: v.revision,
    only: EditHistory.tables,
  );

  Future<void> resolve(
    PageKey k,
    PendingEdit row, {
    Mark? target,
    required bool discard,
  }) => history.run(
    k,
    discard
        ? '放弃待确认修改'
        : target == null
        ? '找回为独立标注'
        : '重新绑定',
    () async {
      if (row.workspaceId != id || row.number != k.page) {
        throw StateError('请切换到原页');
      }
      final removed = await db.delete(db.pendingEdits).delete(row);
      if (removed != 1) throw StateError('待确认记录已改变');
      if (discard) return;
      final detail = jsonDecode(row.payload) as Json;
      if (target == null) {
        final h = Map<String, dynamic>.from(detail['old']);
        final uid = 'added-${h["uid"]}';
        h.addAll({
          'uid': uid,
          'id': uid,
          'chord': null,
          'glyph': uid,
          'manualPitch': detail['mark']?['pitch'] ?? h['pitch'],
        });
        await _put(k.page, 'add/$uid', h);
        final original = detail['mark'] == null
            ? null
            : Mark.fromJson(detail['mark']);
        final patch = Map<String, dynamic>.from(detail['patch']);
        patch['x'] ??= original?.center.x ?? h['x'];
        patch['y'] ??= original?.center.y ?? h['y'];
        detail['patch'] = patch;
        await _bind(
          k,
          uid,
          detail,
          original == null
              ? null
              : Mark.fromJson({...original.toJson(), 'group': 'note/$uid'}),
        );
      } else {
        final layers = await store.layers(k);
        final music = await MusicStore(db).open(k);
        if (target.locked ||
            layers.containsKey('note/${target.id}') ||
            music.edits.any((e) => e.anchor == target.id) ||
            !music.notes.any((n) => n.head.id == target.id)) {
          throw StateError('请选择未修改的符头，避免覆盖');
        }
        await _bind(k, target.id, detail, target);
      }
      await _refresh(k);
    },
    only: EditHistory.tables,
  );
}
