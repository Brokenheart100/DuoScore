import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/database/music_store.dart';
import '../../../domain/engines/notation/notation.dart';
import '../../../domain/models/music.dart';
import '../../../i18n/translations.g.dart';
import '../../labels.dart';
import '../../style.dart';
import 'music_model.dart';

String _kind(EditKind kind, Translations t) => switch (kind) {
  EditKind.naming => t.music.kindNaming,
  EditKind.clef => t.music.kindClef,
  EditKind.key => t.music.kindKey,
  EditKind.pitch => t.music.kindPitch,
};

String _mode(Singing mode, Translations t) => switch (mode) {
  Singing.fixed => t.music.modeFixed,
  Singing.movable => t.music.modeMovable,
  Singing.custom => t.music.modeCustom,
};

String _fifths(int value, Translations t) => switch (value) {
  0 => t.music.noAccidentals,
  1 => t.music.oneSharp,
  -1 => t.music.oneFlat,
  > 0 => t.music.sharpCount(count: value),
  _ => t.music.flatCount(count: value.abs()),
};

/// Parses user-entered pitches, reporting invalid input in the UI locale.
Pitch _pitch(String value, Translations t) {
  try {
    return Pitch.parse(value);
  } on FormatException {
    throw FormatException(t.music.invalidPitch);
  }
}

Future<void> reviewMusic(BuildContext context, PageKey key, {String? focus}) =>
    showDialog<void>(context: context, builder: (_) => _Review(key, focus));

class _Review extends ConsumerStatefulWidget {
  const _Review(this.page, this.focus);
  final PageKey page;
  final String? focus;
  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> {
  bool issuesOnly = false;
  String? feedback;
  late String? selected = widget.focus;
  final scroll = ScrollController();
  bool reveal = true;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> change(
    MusicPage page,
    MusicalNote note, {
    MusicEdit? remove,
  }) async {
    final edit =
        remove ??
        await showDialog<MusicEdit>(
          context: context,
          builder: (_) => _Edit(note),
        );
    if (edit == null || !mounted) return;
    final log = ref.read(logProvider);
    try {
      final count = await ref
          .read(musicModelProvider.notifier)
          .apply(page, edit, remove: remove != null);
      if (mounted) {
        setState(() => feedback = context.t.music.updatedNotes(count: count));
      }
    } catch (e, st) {
      log.warning(
        'music.edit_failed',
        '保存音高校对失败',
        data: {'workspace': widget.page.workspace, 'page': widget.page.page},
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        setState(() => feedback = context.t.music.saveFailed(error: e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final data = ref.watch(musicProvider(widget.page));
    final page = data.value;
    final busy = ref.watch(musicModelProvider) || data.isLoading;
    final list =
        page?.notes.where((n) => !issuesOnly || n.issues.isNotEmpty).toList() ??
        <MusicalNote>[];
    final current =
        list.where((n) => n.head.id == selected).firstOrNull ??
        list.firstOrNull;
    if (reveal && current != null) {
      reveal = false;
      final index = list.indexOf(current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scroll.hasClients) return;
        final offset = index * 64 - scroll.position.viewportDimension / 2 + 32;
        scroll.jumpTo(offset.clamp(0.0, scroll.position.maxScrollExtent));
      });
    }
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 880,
        height: 592,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 12, 12),
              child: Row(
                children: [
                  Icon(Icons.piano_outlined, color: p.teal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t.music.title(page: widget.page.page),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: p.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t.music.closeTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.line),
            if (page == null)
              Expanded(
                child: Center(
                  child: data.hasError
                      ? Text(
                          t.music.loadFailed(
                            error: data.error ?? t.common.unknown,
                          ),
                        )
                      : const CircularProgressIndicator(),
                ),
              )
            else
              Expanded(
                child: LayoutBuilder(
                  builder: (context, size) {
                    final sidebar = Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Text(
                                t.music.noteCount(count: page.notes.length),
                                style: TextStyle(color: p.muted),
                              ),
                              const Spacer(),
                              FilterChip(
                                label: Text(
                                  t.music.issuesOnly(count: page.issues),
                                ),
                                selected: issuesOnly,
                                onSelected: (v) => setState(() {
                                  issuesOnly = v;
                                  reveal = true;
                                }),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: list.isEmpty
                              ? Center(
                                  child: Text(
                                    issuesOnly
                                        ? t.music.noReviewItems
                                        : t.music.noHeadsDetected,
                                  ),
                                )
                              : ListView.builder(
                                  controller: scroll,
                                  itemExtent: 64,
                                  itemCount: list.length,
                                  itemBuilder: (context, i) {
                                    final n = list[i];
                                    return ListTile(
                                      dense: true,
                                      selected: n == current,
                                      selectedTileColor: p.mint,
                                      selectedColor: p.teal,
                                      onTap: () =>
                                          setState(() => selected = n.head.id),
                                      leading: SizedBox(
                                        width: 56,
                                        child: Text(
                                          n.pitch?.toString() ?? '?',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        t.music.staffBarSummary(
                                          staff: n.head.staff ?? "?",
                                          bar: n.head.bar ?? "?",
                                        ),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      subtitle: n.issues.isEmpty
                                          ? null
                                          : Text(
                                              problemLabel(n.issues.first, t),
                                              style: TextStyle(
                                                color: p.warning,
                                                fontSize: 12,
                                              ),
                                            ),
                                      trailing: Text(
                                        n.digit == null
                                            ? t.music.pending
                                            : digitLabel(n.digit!, t),
                                        style: TextStyle(
                                          color: p.teal,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                    final info = current == null
                        ? const SizedBox.shrink()
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  t.music.positionSummary(
                                    staff: current.head.staff ?? "?",
                                    bar: current.head.bar ?? "?",
                                    voice: current.head.voice ?? "?",
                                  ),
                                  style: TextStyle(color: p.muted),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  decoration: BoxDecoration(
                                    color: p.paper,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_mode(current.naming.mode, t)}    1 = ${current.naming.tonic ?? t.music.pending}',
                                        style: TextStyle(color: p.teal),
                                      ),
                                      Text(
                                        current.digit?.description ??
                                            t.music.pending,
                                        style: TextStyle(
                                          fontSize: 28,
                                          color: p.ink,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        t.music.pitchComparison(
                                          recognized:
                                              current.head.data["pitch"] ?? "?",
                                          actual: current.pitch ?? "?",
                                        ),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: p.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  t.music.clefAndFifths(
                                    clef: current.clef ?? "?",
                                    fifths: current.fifths ?? t.common.unknown,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  current.sources.isNotEmpty
                                      ? t.music.basisManual
                                      : current.issues.contains(
                                          Problem.clefConflict,
                                        )
                                      ? t.music.basisConflict
                                      : t.music.basisDefault,
                                  style: TextStyle(
                                    color: p.muted,
                                    fontSize: 13,
                                  ),
                                ),
                                if (current.issues.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text(
                                      current.issues
                                          .map((i) => problemLabel(i, t))
                                          .join(' / '),
                                      style: TextStyle(color: p.warning),
                                    ),
                                  ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => change(page, current),
                                  icon: const Icon(Icons.tune, size: 18),
                                  label: Text(t.music.adjustAction),
                                ),
                                for (final edit in page.edits.where(
                                  (e) => current.sources.contains(e.id),
                                ))
                                  TextButton.icon(
                                    onPressed: busy
                                        ? null
                                        : () => change(
                                            page,
                                            current,
                                            remove: edit,
                                          ),
                                    icon: const Icon(Icons.undo, size: 16),
                                    label: Text(
                                      edit.start == null
                                          ? t.music.removeEdit(
                                              kind: _kind(edit.kind, t),
                                            )
                                          : t.music.removeEditFrom(
                                              kind: _kind(edit.kind, t),
                                              start: edit.start!,
                                            ),
                                    ),
                                  ),
                                if (feedback != null)
                                  Text(
                                    feedback!,
                                    style: TextStyle(color: p.teal),
                                  ),
                                const SizedBox(height: 10),
                                SelectableText(
                                  'ID  ${current.head.id}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: p.muted,
                                  ),
                                ),
                              ],
                            ),
                          );
                    if (size.maxWidth < 630) {
                      return Column(
                        children: [
                          Expanded(child: sidebar),
                          const Divider(height: 1),
                          Expanded(child: info),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: sidebar),
                        VerticalDivider(width: 1, color: p.line),
                        Expanded(child: info),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Edit extends StatefulWidget {
  const _Edit(this.note);
  final MusicalNote note;
  @override
  State<_Edit> createState() => _EditState();
}

class _EditState extends State<_Edit> {
  late final note = widget.note;
  late EditKind kind = note.head.bar == null ? EditKind.pitch : EditKind.naming;
  late Singing mode = note.naming.mode;
  late String clef = note.clef == 'F' ? 'F' : 'G';
  late int fifths = note.fifths?.clamp(-7, 7) ?? 0;
  late final pitch = TextEditingController(text: note.pitch?.toString() ?? '');
  late final custom = TextEditingController(
    text: note.naming.mode == Singing.custom ? note.naming.tonic : 'G4',
  );
  late final start = TextEditingController(text: '${note.head.bar ?? 1}');
  final end = TextEditingController();
  late String? tonic =
      note.naming.mode == Singing.movable &&
          tonics(note.fifths).contains(note.naming.tonic)
      ? note.naming.tonic
      : null;
  String? error;
  @override
  void dispose() {
    for (final c in [pitch, custom, start, end]) {
      c.dispose();
    }
    super.dispose();
  }

  void submit() {
    final t = context.t;
    try {
      final id = note.head.id;
      final MusicEdit result;
      switch (kind) {
        case EditKind.clef:
          result = MusicEdit.clef(id, clef);
        case EditKind.key:
          result = MusicEdit.key(id, fifths);
        case EditKind.pitch:
          result = MusicEdit.pitch(id, _pitch(pitch.text, t).toString());
        case EditKind.naming:
          final a = int.tryParse(start.text);
          final b = end.text.isEmpty ? null : int.tryParse(end.text);
          if (a == null ||
              a < 1 ||
              end.text.isNotEmpty && (b == null || b < a)) {
            throw FormatException(t.music.invalidMeasureRange);
          }
          final naming = switch (mode) {
            Singing.fixed => const Naming.fixed(),
            Singing.movable => Naming.movable(tonic),
            Singing.custom => Naming.custom(_pitch(custom.text, t).toString()),
          };
          result = MusicEdit.naming(a, naming, end: b == null ? null : b + 1);
      }
      Navigator.pop(context, result);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  Widget choice<T>(
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onPick,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<T>(
      key: ValueKey(label),
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: (v) => setState(() => onPick(v as T)),
    ),
  );
  Widget field(String label, TextEditingController c) => TextField(
    controller: c,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final keys = tonics(note.fifths);
    return AlertDialog(
      title: Text(t.music.adjustAction),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              choice(t.music.editField, kind, {
                if (note.head.bar != null)
                  EditKind.naming: _kind(EditKind.naming, t),
                if (note.head.staff != null) ...{
                  EditKind.clef: _kind(EditKind.clef, t),
                  EditKind.key: _kind(EditKind.key, t),
                },
                EditKind.pitch: _kind(EditKind.pitch, t),
              }, (v) => kind = v),
              if (kind == EditKind.naming) ...[
                choice(t.music.namingMode, mode, {
                  for (final m in Singing.values) m: _mode(m, t),
                }, (v) => mode = v),
                if (mode == Singing.custom)
                  field(t.music.referencePitchHint, custom),
                if (mode == Singing.movable) ...[
                  if (keys.isEmpty) Text(t.music.unknownKeyHint),
                  choice(t.music.confirmTonic, tonic ?? '', {
                    '': t.music.pending,
                    if (keys.isNotEmpty)
                      keys.first: t.music.majorKey(tonic: keys.first),
                    if (keys.isNotEmpty)
                      keys.last: t.music.relativeMinor(tonic: keys.last),
                  }, (v) => tonic = v.isEmpty ? null : v),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: field(t.music.startBar, start)),
                    const SizedBox(width: 12),
                    Expanded(child: field(t.music.endBar, end)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  t.music.namingScopeHint,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ],
              if (kind == EditKind.clef)
                choice(t.music.kindClef, clef, {
                  'G': t.music.trebleClef,
                  'F': t.music.bassClef,
                }, (v) => clef = v),
              if (kind == EditKind.key)
                choice(t.music.fifthsLabel, fifths, {
                  for (int i = -7; i <= 7; i++) i: _fifths(i, t),
                }, (v) => fifths = v),
              if (kind == EditKind.key || kind == EditKind.clef)
                Text(t.music.clefKeyScopeHint),
              if (kind == EditKind.pitch) field(t.music.pitchHint, pitch),
              if (error != null) Text(error!, style: TextStyle(color: p.error)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        FilledButton(onPressed: submit, child: Text(t.music.applyAction)),
      ],
    );
  }
}
