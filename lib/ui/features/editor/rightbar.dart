import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/database/music_store.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/engines/notation/notation.dart';
import '../../../domain/models/music.dart';
import '../../../domain/recognition.dart';
import '../../../domain/use_cases/edit_marks.dart';
import '../../../i18n/translations.g.dart';
import '../../labels.dart' show problemLabel;
import '../../style.dart';
import '../music/music_model.dart';
import 'edit_model.dart';

/// Modes of the persistent right-hand bar. Both the numbered-notation
/// quick editor and the pitch review now live here; the former pitch review
/// dialog and notehead-details dialog were merged into this single surface.
enum RightBarMode { notation, review }

/// A persistent right-hand bar dedicated to editing the numbered notation
/// (简谱) of the selected annotation and to reviewing the page's pitches.
///
/// * [RightBarMode.notation]: visible digit, accidental, octave dots and the
///   actual pitch's octave for the selected marks, plus the entry to the
///   full [EditPanel] for layout and styles.
/// * [RightBarMode.review]: the page's notehead list with the issue filter,
///   the selected note's details (pitch comparison, clef/fifths evidence,
///   recognized head metadata) and the pitch/solfège edit dialog.
///
/// The bar is shown whenever a recognised sheet exists and no full editor or
/// recognition panel occupies the right side; it can be collapsed from its
/// own header and restored from the single top-bar button.
class RightBar extends ConsumerStatefulWidget {
  const RightBar({
    super.key,
    required this.page,
    required this.model,
    required this.rows,
    required this.palette,
    required this.submit,
    required this.editing,
    required this.onEnableEditing,
    required this.onMore,
    required this.onClose,
    this.initialMode = RightBarMode.notation,
    this.focusUid,
    this.modeRequest = 0,
    this.onModeChanged,
  });

  final PageKey page;
  final EditModel model;
  final List<Mark> rows;
  final Palette palette;
  final Submit submit;

  /// Whether the full annotation editor (drag, box-select, keyboard) is on.
  final bool editing;
  final VoidCallback onEnableEditing;
  final VoidCallback onMore;
  final VoidCallback onClose;

  /// Mode requested by the last external command (for example opening the
  /// review list from the annotation bar). Reset to notation on a new page.
  final RightBarMode initialMode;

  /// Notehead uid to focus when entering review mode from a head box.
  final String? focusUid;

  /// Incremented by the reader on every external mode request so that a
  /// repeated request (same mode and focus) is still applied.
  final int modeRequest;

  /// Reports tab switches made inside the bar so the reader can keep its
  /// responsive visibility in sync.
  final ValueChanged<RightBarMode>? onModeChanged;

  @override
  ConsumerState<RightBar> createState() => _RightBarState();
}

class _RightBarState extends ConsumerState<RightBar> {
  late RightBarMode mode = widget.initialMode;
  bool issuesOnly = false;
  String? feedback;
  bool busy = false;
  late String? selected = widget.focusUid;
  final scroll = ScrollController();
  bool reveal = true;

  @override
  void didUpdateWidget(covariant RightBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newPage = oldWidget.page != widget.page;
    final requested = widget.modeRequest != oldWidget.modeRequest;
    if (newPage) {
      mode = widget.initialMode;
      issuesOnly = false;
      feedback = null;
      selected = widget.focusUid;
      reveal = true;
    } else if (requested) {
      mode = widget.initialMode;
      feedback = null;
      if (widget.initialMode == RightBarMode.review) {
        selected = widget.focusUid ?? selected;
        reveal = true;
      }
    } else if (mode == RightBarMode.review &&
        !_sameRows(widget.rows, oldWidget.rows) &&
        widget.rows.isNotEmpty) {
      // Selecting another mark on the canvas keeps the review details in sync.
      selected = widget.rows.first.id;
      reveal = true;
    }
  }

  static bool _sameRows(List<Mark> a, List<Mark> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> _reviewEdit(MusicPage page, MusicalNote note) async {
    final edit = await showDialog<MusicEdit>(
      context: context,
      builder: (_) => _MusicEditDialog(note),
    );
    if (edit == null || !mounted) return;
    await _apply(page, edit, remove: null);
  }

  Future<void> _apply(
    MusicPage page,
    MusicEdit? edit, {
    MusicEdit? remove,
  }) async {
    final log = ref.read(logProvider);
    if (busy) return;
    setState(() => busy = true);
    try {
      final count = await ref
          .read(musicModelProvider.notifier)
          .apply(page, edit ?? remove!, remove: remove != null);
      if (mounted) {
        setState(() => feedback = context.t.music.updatedNotes(count: count));
      }
    } catch (e, st) {
      log.warning(
        'music.edit_failed',
        '保存音高校对失败',
        data: {'workspace': page.key.workspace, 'page': page.key.page},
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        setState(() => feedback = context.t.music.saveFailed(error: e));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final review = mode == RightBarMode.review;
    final reviewData = review ? ref.watch(musicProvider(widget.page)) : null;
    // Raw recognition heads carry the engine metadata (template, grade, box,
    // batch) that the derived music notes do not; they feed the inline
    // notehead details that replaced the former details dialog.
    final rawHeads = review
        ? ref.watch(musicHeadsProvider(widget.page)).value ?? const <Json>[]
        : const <Json>[];
    final reviewBusy =
        busy ||
        (review && (ref.watch(musicModelProvider) || reviewData!.isLoading));
    final headCount = review && reviewData?.value != null
        ? reviewData!.value!.notes.length
        : widget.rows.length;
    final locked = widget.rows.any((m) => m.locked);
    final first = widget.rows.firstOrNull;
    return Material(
      color: p.surface,
      child: Column(
        children: [
          // Header: title, mode tabs and close.
          Container(
            height: 52,
            padding: const EdgeInsets.only(left: 16, right: 6),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: p.line.withValues(alpha: .8)),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.music_note_rounded, size: 19, color: p.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.rightbar.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: t.rightbar.collapse,
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close_rounded, size: 19),
                  style: IconButton.styleFrom(
                    foregroundColor: p.muted,
                    minimumSize: const Size(34, 34),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Mode switch: notation quick edit vs. pitch review of the page.
          // In a narrow bar (explicit review on a compact window) the switch
          // is omitted so the review content keeps the full width.
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < 220) return const SizedBox.shrink();
              void pick(RightBarMode next) {
                setState(() {
                  mode = next;
                  feedback = null;
                  if (next == RightBarMode.review) {
                    // Focus the note behind the current canvas selection, or
                    // the first note of the page when nothing is selected.
                    if (selected == null && widget.rows.isNotEmpty) {
                      selected = widget.rows.first.id;
                    }
                    reveal = true;
                  }
                });
                widget.onModeChanged?.call(next);
              }

              return Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: p.line.withValues(alpha: .6)),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeTab(
                        label: t.rightbar.tabNotation,
                        icon: Icons.edit_note_rounded,
                        selected: !review,
                        onTap: () => pick(RightBarMode.notation),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ModeTab(
                        label: t.rightbar.tabReview,
                        icon: Icons.piano_outlined,
                        selected: review,
                        count: headCount > 0 ? headCount : null,
                        onTap: () => pick(RightBarMode.review),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: review
                ? _buildReview(context, reviewData!, reviewBusy, rawHeads)
                : first == null
                ? _Empty(
                    model: widget.model,
                    editing: widget.editing,
                    onEnable: widget.onEnableEditing,
                  )
                : _buildNotation(context, first, locked),
          ),
          // Footer: enter the full editor for layout/style tasks.
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: p.line.withValues(alpha: .8)),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onMore,
                icon: const Icon(Icons.tune_rounded, size: 17),
                label: Text(t.rightbar.more),
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.ink,
                  side: BorderSide(color: p.line),
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Notation mode (visible digit / accidental / octave dots / pitch octave).
  // ---------------------------------------------------------------------
  Widget _buildNotation(BuildContext context, Mark first, bool locked) {
    final p = context.colors;
    final t = context.t;
    final rows = widget.rows;
    final editor = ref.watch(editorProvider(widget.page.workspace));
    final editable = !locked;
    void change(Json value) => widget.submit(
      () => editor.patch(widget.page, '修改简谱', {
        for (final m in rows) m.id: value,
      }),
    );
    void action(ToolAction value) => widget.submit(
      () => editor.patch(
        widget.page,
        value.name,
        transformMarks(rows, value, widget.palette),
      ),
    );
    Future<void> octave(int delta) async {
      if (rows.length != 1 || !editable) return;
      await widget.submit(() async {
        final music = await MusicStore(editor.db).open(widget.page);
        await editor.music(
          music,
          MusicEdit.pitch(
            first.id,
            Pitch.parse(first.pitch).shift(delta).toString(),
          ),
        );
      });
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
      children: [
        _SelectionSummary(
          rows: rows,
          palette: widget.palette,
          locked: locked,
          editing: widget.editing,
          onEnable: widget.onEnableEditing,
        ),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 15, color: p.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t.rightbar.lockedHint,
                    style: TextStyle(fontSize: 12, color: p.warning),
                  ),
                ),
              ],
            ),
          ),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _PillButton(
                label: t.rightbar.unlock,
                icon: Icons.lock_open_rounded,
                onTap: () => action(ToolAction.unlock),
              ),
            ),
          ),
        const SizedBox(height: 14),
        _Section(
          label: t.rightbar.number,
          icon: Icons.grid_view_rounded,
          child: Row(
            children: [
              for (var i = 1; i <= 7; i++) ...[
                if (i > 1) const SizedBox(width: 5),
                Expanded(
                  child: _DigitButton(
                    label: '$i',
                    selected:
                        !locked &&
                        first.glyph.digit.number == i &&
                        rows.length == 1,
                    onTap: editable ? () => change({'number': i}) : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Section(
          label: t.rightbar.alter,
          icon: Icons.exposure_rounded,
          child: Row(
            children: [
              for (final (alter, label, icon) in [
                (-1, t.rightbar.flat, Icons.keyboard_double_arrow_down_rounded),
                (0, t.rightbar.natural, Icons.remove_rounded),
                (1, t.rightbar.sharp, Icons.keyboard_double_arrow_up_rounded),
              ]) ...[
                if (alter != -1) const SizedBox(width: 6),
                Expanded(
                  child: _ChoiceButton(
                    label: label,
                    icon: icon,
                    selected:
                        !locked &&
                        first.glyph.digit.alter == alter &&
                        rows.length == 1,
                    onTap: editable ? () => change({'alter': alter}) : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Section(
          label: t.rightbar.dots,
          icon: Icons.more_horiz_rounded,
          child: Row(
            children: [
              Expanded(
                child: _ChoiceButton(
                  label: t.rightbar.dotRemoveShort,
                  tooltip: t.rightbar.dotRemove,
                  icon: Icons.remove_rounded,
                  selected: !locked && first.glyph.digit.dots < 0,
                  onTap: editable && first.glyph.digit.dots > -4
                      ? () => change({'dots': first.glyph.digit.dots - 1})
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ChoiceButton(
                  label: rows.length == 1
                      ? dotsLabel(first.glyph.digit.dots, t)
                      : t.rightbar.dotNone,
                  tooltip: t.rightbar.dotNone,
                  icon: Icons.circle_outlined,
                  selected:
                      !locked &&
                      first.glyph.digit.dots == 0 &&
                      rows.length == 1,
                  onTap: editable && first.glyph.digit.dots != 0
                      ? () => change({'dots': 0})
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ChoiceButton(
                  label: t.rightbar.dotAddShort,
                  tooltip: t.rightbar.dotAdd,
                  icon: Icons.add_rounded,
                  selected: !locked && first.glyph.digit.dots > 0,
                  onTap: editable && first.glyph.digit.dots < 4
                      ? () => change({'dots': first.glyph.digit.dots + 1})
                      : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Section(
          label: t.rightbar.pitch,
          icon: Icons.graphic_eq_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _PillButton(
                      label: t.editor.panel.octaveUp,
                      icon: Icons.keyboard_arrow_up_rounded,
                      onTap: editable && rows.length == 1
                          ? () => octave(1)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _PillButton(
                      label: t.editor.panel.octaveDown,
                      icon: Icons.keyboard_arrow_down_rounded,
                      onTap: editable && rows.length == 1
                          ? () => octave(-1)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: _PillButton(
                  label: t.rightbar.restore,
                  icon: Icons.restart_alt_rounded,
                  onTap: editable ? () => action(ToolAction.clearDigit) : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Review mode (former pitch-review dialog + notehead details dialog).
  // ---------------------------------------------------------------------
  Widget _buildReview(
    BuildContext context,
    AsyncValue<MusicPage> data,
    bool busy,
    List<Json> rawHeads,
  ) {
    final p = context.colors;
    final t = context.t;
    final page = data.value;
    if (page == null) {
      return Center(
        child: data.hasError
            ? Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  t.music.loadFailed(error: data.error ?? t.common.unknown),
                  textAlign: TextAlign.center,
                ),
              )
            : const CircularProgressIndicator(),
      );
    }
    final list = page.notes
        .where((n) => !issuesOnly || n.issues.isNotEmpty)
        .toList();
    // Focus the explicitly requested/selected note when present. After an edit
    // the music provider refetches and may briefly expose the previous list;
    // fall back to the first note only while the selected one is not listed
    // yet, so the details do not jump to another note mid-refresh.
    final current =
        list.where((n) => n.head.id == selected).firstOrNull ??
        list.firstOrNull;
    final rawByUid = <String, Json>{
      for (final h in rawHeads)
        if (h['uid'] != null) h['uid'].toString(): h,
    };
    if (reveal && current != null) {
      reveal = false;
      final index = list.indexOf(current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scroll.hasClients) return;
        final offset = index * 64 - scroll.position.viewportDimension / 2 + 32;
        scroll.jumpTo(offset.clamp(0.0, scroll.position.maxScrollExtent));
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.music.noteCount(count: page.notes.length),
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ),
              FilterChip(
                label: Text(
                  t.music.issuesOnly(count: page.issues),
                  style: const TextStyle(fontSize: 12),
                ),
                visualDensity: VisualDensity.compact,
                selected: issuesOnly,
                onSelected: (v) => setState(() {
                  issuesOnly = v;
                  reveal = true;
                }),
              ),
            ],
          ),
        ),
        if (feedback != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Text(
              feedback!,
              style: TextStyle(fontSize: 12, color: p.teal),
            ),
          ),
        if (list.isEmpty)
          Expanded(
            child: Center(
              child: Text(
                issuesOnly ? t.music.noReviewItems : t.music.noHeadsDetected,
                style: TextStyle(color: p.muted),
              ),
            ),
          )
        else ...[
          SizedBox(
            // Keep the note list compact on short windows so the detail
            // panel's primary action (adjust) and inline head metadata stay
            // reachable without excessive scrolling; cap at six rows.
            height: MediaQuery.sizeOf(context).height < 760 ? 140 : 188,
            child: ListView.builder(
              controller: scroll,
              itemExtent: 64,
              itemCount: list.length,
              itemBuilder: (context, i) {
                final n = list[i];
                final active = n == current;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  child: Material(
                    color: active ? p.mint : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => selected = n.head.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 46,
                              child: Text(
                                n.pitch?.toString() ?? '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: active ? p.teal : p.ink,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.music.staffBarSummary(
                                      staff: n.head.staff ?? '?',
                                      bar: n.head.bar ?? '?',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: p.ink,
                                    ),
                                  ),
                                  if (n.issues.isNotEmpty)
                                    Text(
                                      problemLabel(n.issues.first, t),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.warning,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              n.digit == null
                                  ? t.music.pending
                                  : digitLabel(n.digit!, t),
                              style: TextStyle(
                                color: p.teal,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(height: 1, color: p.line.withValues(alpha: .7)),
          Expanded(
            child: current == null
                ? const SizedBox.shrink()
                : _ReviewDetails(
                    note: current,
                    raw: rawByUid[current.head.id],
                    page: page,
                    busy: busy,
                    onEdit: () => _reviewEdit(page, current),
                    onRemove: (edit) => _apply(page, null, remove: edit),
                  ),
          ),
        ],
      ],
    );
  }
}

/// The pitch-review detail body: position, solfège/pitch comparison, clef
/// and key evidence, issues, adjustments and applied edits.
class _ReviewDetails extends StatelessWidget {
  const _ReviewDetails({
    required this.note,
    required this.raw,
    required this.page,
    required this.busy,
    required this.onEdit,
    required this.onRemove,
  });
  final MusicalNote note;
  final Json? raw;
  final MusicPage page;
  final bool busy;
  final VoidCallback onEdit;
  final ValueChanged<MusicEdit> onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.music.positionSummary(
              staff: note.head.staff ?? '?',
              bar: note.head.bar ?? '?',
              voice: note.head.voice ?? '?',
            ),
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: p.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.line),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${musicModeLabel(note.naming.mode, t)}    1 = ${note.naming.tonic ?? t.music.pending}',
                  style: TextStyle(fontSize: 12, color: p.teal),
                ),
                const SizedBox(height: 4),
                Text(
                  note.digit?.description ?? t.music.pending,
                  style: TextStyle(
                    fontSize: 24,
                    color: p.ink,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.music.pitchComparison(
                    recognized: note.head.data['pitch'] ?? '?',
                    actual: note.pitch ?? '?',
                  ),
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Primary action sits right under the pitch summary so it stays
          // visible without scrolling on short windows.
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: busy ? null : onEdit,
            icon: const Icon(Icons.tune, size: 18),
            label: Text(t.music.adjustAction),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            t.music.clefAndFifths(
              clef: note.clef ?? '?',
              fifths: note.fifths ?? t.common.unknown,
            ),
            style: TextStyle(fontSize: 12.5, color: p.ink),
          ),
          const SizedBox(height: 4),
          Text(
            note.sources.isNotEmpty
                ? t.music.basisManual
                : note.issues.contains(Problem.clefConflict)
                ? t.music.basisConflict
                : t.music.basisDefault,
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
          if (note.issues.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                note.issues.map((i) => problemLabel(i, t)).join(' / '),
                style: TextStyle(fontSize: 12.5, color: p.warning),
              ),
            ),
          for (final edit in page.edits.where(
            (e) => note.sources.contains(e.id),
          ))
            TextButton.icon(
              onPressed: busy ? null : () => onRemove(edit),
              icon: const Icon(Icons.undo, size: 16),
              label: Text(
                edit.start == null
                    ? t.music.removeEdit(kind: editKindLabel(edit.kind, t))
                    : t.music.removeEditFrom(
                        kind: editKindLabel(edit.kind, t),
                        start: edit.start!,
                      ),
              ),
            ),
          const SizedBox(height: 8),
          // The former notehead-details dialog content, shown inline for the
          // selected note so inspecting a head no longer opens a modal.
          _HeadDetails(note: note, raw: raw),
        ],
      ),
    );
  }
}

/// Recognized-head metadata for the selected note (formerly the separate
/// “Notehead details” dialog). Values come from the stored recognition batch.
class _HeadDetails extends StatelessWidget {
  const _HeadDetails({required this.note, this.raw});
  final MusicalNote note;
  final Json? raw;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    // Prefer the raw recognition head; fall back to the note's own head for
    // added notes that have no engine payload.
    final data = raw ?? note.head.data;
    final row = note.head;
    final rawBox = data['box'];
    final box = rawBox is List
        ? rawBox
              .whereType<num>()
              .map((e) => e.toDouble().toStringAsFixed(2))
              .join(', ')
        : t.common.unknown;
    final pitch = (raw?['pitch'] ?? note.pitch ?? data['pitch'] ?? '?')
        .toString();
    final lines = [
      t.recognition.descLine1(
        pitch: pitch,
        template: data['template']?.toString() ?? t.common.unknown,
        grade: data['grade']?.toString() ?? t.common.unknown,
      ),
      t.recognition.descSystem(
        system: data['system']?.toString() ?? t.common.unknown,
        staff: data['staff']?.toString() ?? t.common.unknown,
        measure: data['measure']?.toString() ?? t.common.unknown,
      ),
      t.recognition.descVoicing(
        chord: data['chord']?.toString() ?? t.common.unknown,
        voice: data['voice']?.toString() ?? t.common.unknown,
      ),
      if (data['visualX'] != null || data['pdfClefX'] != null)
        t.recognition.descClefs(
          visualClef: data['visualClef']?.toString() ?? t.common.unknown,
          pdfClef: data['pdfClef']?.toString() ?? t.common.unknown,
        ),
      t.recognition.descEngineClef(
        clef: data['clef']?.toString() ?? t.common.unknown,
        fifths: data['fifths']?.toString() ?? t.common.unknown,
      ),
      t.recognition.descAccidental(
        accidental: data['accidental']?.toString() ?? t.common.unknown,
        octaveShift: data['octaveShift']?.toString() ?? t.common.unknown,
      ),
      t.recognition.descBox(box: box),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.paper.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line.withValues(alpha: .8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: p.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  t.rightbar.detailsTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                line,
                style: TextStyle(fontSize: 11.5, color: p.ink, height: 1.45),
              ),
            ),
          const SizedBox(height: 4),
          Text('ID  ${row.id}', style: TextStyle(fontSize: 11, color: p.muted)),
          if (data['batch'] != null)
            Text(
              t.recognition.descBatch(
                id: data['id']?.toString() ?? t.common.unknown,
                batch: data['batch'].toString(),
              ),
              style: TextStyle(fontSize: 11, color: p.muted),
            ),
        ],
      ),
    );
  }
}

/// One of the two mode tabs in the right bar header.
class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.count,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final fg = selected ? p.teal : p.muted;
    return Material(
      color: selected ? p.mint : p.paper,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 34,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? p.teal : p.line,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                    fontFamily: 'Segoe UI',
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String editKindLabel(EditKind kind, Translations t) => switch (kind) {
  EditKind.naming => t.music.kindNaming,
  EditKind.clef => t.music.kindClef,
  EditKind.key => t.music.kindKey,
  EditKind.pitch => t.music.kindPitch,
};

String musicModeLabel(Singing mode, Translations t) => switch (mode) {
  Singing.fixed => t.music.modeFixed,
  Singing.movable => t.music.modeMovable,
  Singing.custom => t.music.modeCustom,
};

String fifthsLabel(int value, Translations t) => switch (value) {
  0 => t.music.noAccidentals,
  1 => t.music.oneSharp,
  -1 => t.music.oneFlat,
  > 0 => t.music.sharpCount(count: value),
  _ => t.music.flatCount(count: value.abs()),
};

/// Parses user-entered pitches, reporting invalid input in the UI locale.
Pitch _parsePitch(String value, Translations t) {
  try {
    return Pitch.parse(value);
  } on FormatException {
    throw FormatException(t.music.invalidPitch);
  }
}

/// Dialog for editing solfège naming, clef, key signature or sounding pitch.
/// Formerly the nested dialog of the pitch-review modal; it is now opened
/// from the review tab of the right bar and returns the [MusicEdit] to apply.
class _MusicEditDialog extends StatefulWidget {
  const _MusicEditDialog(this.note);
  final MusicalNote note;
  @override
  State<_MusicEditDialog> createState() => _MusicEditDialogState();
}

class _MusicEditDialogState extends State<_MusicEditDialog> {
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
          result = MusicEdit.pitch(id, _parsePitch(pitch.text, t).toString());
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
            Singing.custom => Naming.custom(
              _parsePitch(custom.text, t).toString(),
            ),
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
                  EditKind.naming: editKindLabel(EditKind.naming, t),
                if (note.head.staff != null) ...{
                  EditKind.clef: editKindLabel(EditKind.clef, t),
                  EditKind.key: editKindLabel(EditKind.key, t),
                },
                EditKind.pitch: editKindLabel(EditKind.pitch, t),
              }, (v) => kind = v),
              if (kind == EditKind.naming) ...[
                choice(t.music.namingMode, mode, {
                  for (final m in Singing.values) m: musicModeLabel(m, t),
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
                  for (int i = -7; i <= 7; i++) i: fifthsLabel(i, t),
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

String dotsLabel(int dots, Translations t) => dots == 0
    ? t.rightbar.dotNone
    : dots > 0
    ? t.editor.panel.digit.up(symbol: '', count: dots).replaceFirst(' · ', '')
    : t.editor.panel.digit
          .down(symbol: '', count: -dots)
          .replaceFirst(' · ', '');

class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.icon,
    required this.child,
  });
  final String label;
  final IconData icon;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: p.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .2,
                  color: p.muted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        child,
      ],
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onTap != null;
    return Material(
      color: selected ? p.teal : p.paper,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: selected ? null : p.mint.withValues(alpha: dark ? .45 : .7),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? p.teal : p.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: selected
                  ? p.onTeal
                  : enabled
                  ? p.ink
                  : p.muted.withValues(alpha: .45),
              fontFamily: 'Segoe UI',
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.tooltip,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final String? tooltip;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onTap != null;
    final fg = selected
        ? p.teal
        : enabled
        ? p.ink
        : p.muted.withValues(alpha: .45);
    return Tooltip(
      message: tooltip ?? label,
      child: Material(
        color: selected ? p.mint : p.paper,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: selected
              ? null
              : p.mint.withValues(alpha: dark ? .4 : .7),
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? p.teal : p.line,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        disabledForegroundColor: p.muted.withValues(alpha: .45),
        side: BorderSide(color: p.line),
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({
    required this.rows,
    required this.palette,
    required this.locked,
    required this.editing,
    required this.onEnable,
  });
  final List<Mark> rows;
  final Palette palette;
  final bool locked;
  final bool editing;
  final VoidCallback onEnable;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final first = rows.first;
    final digit = first.glyph.digit;
    final color = first.color(palette);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color(color).withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: Color(color).withValues(alpha: .35),
                  ),
                ),
                child: Text(
                  rows.length == 1 ? digitLabel(digit, t) : '×${rows.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: rows.length == 1 ? 20 : 15,
                    fontWeight: FontWeight.w800,
                    color: Color(color),
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rows.length == 1
                          ? first.pitch
                          : t.rightbar.selected(count: rows.length),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (first.staff != null)
                          t.rightbar.staff(staff: first.staff!),
                        if (first.bar != null) t.rightbar.bar(bar: first.bar!),
                        if (first.hand == 'left') t.editor.panel.handLeft,
                        if (first.hand == 'right') t.editor.panel.handRight,
                        if (locked) t.rightbar.locked,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!editing) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onEnable,
                icon: const Icon(Icons.edit_note_rounded, size: 17),
                label: Text(t.reader.editAnnotations),
                style: FilledButton.styleFrom(
                  backgroundColor: p.mint,
                  foregroundColor: p.teal,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.model,
    required this.editing,
    required this.onEnable,
  });
  final EditModel model;
  final bool editing;
  final VoidCallback onEnable;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: p.mint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.touch_app_rounded, color: p.teal, size: 27),
            ),
            const SizedBox(height: 14),
            Text(
              t.rightbar.emptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.rightbar.emptyHint,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: p.muted, height: 1.55),
            ),
            if (!editing) ...[
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: onEnable,
                icon: const Icon(Icons.edit_note_rounded, size: 17),
                label: Text(t.reader.editAnnotations),
                style: FilledButton.styleFrom(
                  backgroundColor: p.mint,
                  foregroundColor: p.teal,
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Visible notation text for a digit, built from the same strings the edit
/// panel uses so both surfaces stay consistent in Chinese and English.
String digitLabel(Digit digit, Translations t) {
  if (digit.dots == 0) return digit.symbol;
  return digit.dots > 0
      ? t.editor.panel.digit.up(symbol: digit.symbol, count: digit.dots)
      : t.editor.panel.digit.down(symbol: digit.symbol, count: -digit.dots);
}
