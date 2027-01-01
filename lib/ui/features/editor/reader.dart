import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../domain/library_repository.dart';
import '../../../i18n/translations.g.dart';
import '../../style.dart';
import '../recognition/recognition_model.dart';
import '../recognition/recognition_panel.dart';
import '../recognition/heads_overlay.dart';
import '../music/music_model.dart';
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/page_geometry.dart';
import '../../../data/database/annotation_store.dart';
import 'annotation_bar.dart';
import 'layout_dialog.dart';
import 'annotation_layer.dart';
import 'annotation_model.dart';
import 'edit_model.dart';
import 'edit_panel.dart';
import '../../../domain/use_cases/edit_marks.dart';
import 'viewport.dart';
import 'raster.dart';
import 'project_actions.dart';
import 'rightbar.dart';

class Reader extends ConsumerStatefulWidget {
  const Reader({super.key, required this.score, required this.onOpen});
  final Score score;
  final VoidCallback onOpen;
  @override
  ConsumerState<Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<Reader> {
  bool writing = false;
  void runFileAction(FileAction action) {
    if (writing) return;
    setState(() => writing = true);
    submit(() async {
      try {
        await projectAction(context, ref, widget.score, annotations, action);
      } finally {
        if (mounted) setState(() => writing = false);
      }
    });
  }

  final annotations = EditModel();
  Future<void> submit(Future<void> Function() action) async {
    final log = ref.read(logProvider);
    final t = context.t;
    try {
      await action();
    } catch (e, st) {
      log.warning('editor.action_failed', '操作未提交', error: e, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.reader.notSaved(e: e))));
      }
    } finally {
      if (mounted) {
        keyboard.requestFocus();
        refresh();
      }
    }
  }

  void toggleEditor() {
    setState(() {
      annotations.editing = !annotations.editing;
      annotations.adding = false;
      annotations.clearGesture();
      annotations.multi = {};
      recognition = false;
    });
    keyboard.requestFocus();
  }

  /// Shows or hides the persistent right bar. It is independent
  /// of the full editor panel: toggling it never discards the selection.
  void toggleRightBar() {
    setState(() => rightbar = !rightbar);
    keyboard.requestFocus();
  }

  /// Opens the right bar's pitch-review tab for [focus] (a notehead uid) or
  /// the current canvas selection. Pitch review and notehead details used
  /// to be modal dialogs; they now live in the right bar, so an open
  /// recognition panel yields to it. On windows too narrow for the bar a
  /// snack bar asks the user to widen the window instead of failing silently.
  void openReview({String? focus, required bool available}) {
    if (!available) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.t.rightbar.widenHint)));
      return;
    }
    setState(() {
      recognition = false;
      rightbar = true;
      rightbarMode = RightBarMode.review;
      rightbarFocus = focus;
      rightbarRequest++;
    });
    keyboard.requestFocus();
  }

  /// Opens the full annotation editor from the right bar. Kept as a
  /// separate entry so the top bar still has exactly one edit toggle.
  void openFullEditor() {
    if (!annotations.editing) {
      toggleEditor();
    } else {
      keyboard.requestFocus();
    }
  }

  void toggleRecognition() {
    setState(() {
      recognition = !recognition;
      annotations.editing = false;
      annotations.multi = {};
      annotations.clearGesture();
    });
  }

  void refresh() => setState(() {});
  void jump(List<Concern> rows, int delta) {
    final target = annotations.next(rows, index + 1, delta);
    if (target != null) focusIssue(target);
  }

  void focusIssue(Concern target) {
    turn(target.key.page - 1);
    annotations.focus(target);
    c.scale(max(2.0, c.zoom));
    c.pan(
      Pt(c.size.width / 2, c.size.height / 2) - c.view.forward(target.position),
    );
  }

  final scroll = ScrollController();
  final keyboard = FocusNode();
  @override
  void initState() {
    super.initState();
    annotations.addListener(refresh);
    keyboard.requestFocus();
  }

  late final c = ViewportController(widget.score.pages.first);
  bool? sidebar;
  bool recognition = false;
  bool rightbar = true;
  RightBarMode rightbarMode = RightBarMode.notation;
  String? rightbarFocus;
  int rightbarRequest = 0;
  int index = 0;
  int get count => widget.score.pages.length;
  static const extent = 166.0;
  @override
  void dispose() {
    annotations.dispose();
    c.dispose();
    keyboard.dispose();
    scroll.dispose();
    super.dispose();
  }

  void reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final pos = scroll.position;
      if (index * extent < pos.pixels ||
          (index + 1) * extent > pos.pixels + pos.viewportDimension) {
        scroll.jumpTo((index * extent).clamp(0.0, pos.maxScrollExtent));
      }
    });
  }

  void turn(int i) {
    if (i < 0 || i >= count || index == i) return;
    annotations.resetPage();
    setState(() => index = i);
    c.turn(widget.score.pages[i]);
    reveal();
  }

  Widget button(
    IconData icon,
    String tip,
    VoidCallback? action, [
    bool selected = false,
  ]) {
    final p = context.colors;
    return IconButton(
      tooltip: tip,
      icon: Icon(icon, size: 20),
      onPressed: action,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: selected ? p.teal : p.ink,
        backgroundColor: selected ? p.mint : null,
        disabledForegroundColor: p.muted.withValues(alpha: .38),
        minimumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final score = widget.score;
    final source = ref.watch(rasterProvider(score.source));
    final files = ref.watch(archiveProvider) != null;
    final enabled = ref.watch(queueProvider) != null;
    final job = enabled ? ref.watch(progressProvider).value : null;
    final running = job != null && job.workspace == score.id;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final setup = enabled ? ref.watch(prepareMarksProvider(score.id)) : null;
    final projection = enabled
        ? ref.watch(sheetProvider((score.id, index + 1)))
        : null;
    final concerns = enabled ? ref.watch(concernsProvider(score.id)) : null;
    final issues = concerns?.value ?? const <Concern>[];
    final sheet = projection?.value;
    final all = sheet?.marks ?? const <Mark>[];
    final visible = annotations.visible(all);
    final editing = annotations.editing && sheet?.job != null;
    final editor = enabled ? ref.watch(editorProvider(score.id)) : null;
    final pageKey = (
      workspace: score.id,
      page: index + 1,
      job: sheet?.job ?? '',
    );
    final chosen = annotations.chosen(visible);
    void shift(Pt offset) {
      final rows = annotations.chosen(visible);
      submit(
        () => editor!.patch(
          pageKey,
          '移动标注',
          annotations.moveChanges(rows, offset),
        ),
      );
    }

    Pt point(Offset pos) => c.view.inverse(Pt(pos.dx, pos.dy));
    final focused = issues
        .where(
          (e) =>
              e == annotations.issue &&
              e.key.page == index + 1 &&
              e.key.job == sheet?.job,
        )
        .firstOrNull;
    // Runs an undo/redo step and refreshes the review data shown in the
    // persistent right bar; the bar stays open instead of being recreated.
    Future<void> historyMove(Future<void> Function() move) async {
      await submit(move);
      if (mounted) {
        ref.invalidate(musicProvider(pageKey));
        ref.invalidate(musicHeadsProvider(pageKey));
      }
    }

    final selected =
        focused?.uid ??
        all
            .where((m) => m.aliases.contains(annotations.selected))
            .firstOrNull
            ?.id;
    void selectRelative(int delta) {
      if (visible.isEmpty) return;
      final i = visible.indexWhere((m) => m.id == selected);
      final next =
          visible[i < 0
              ? (delta == 1 ? 0 : visible.length - 1)
              : (i + delta) % visible.length];
      annotations.select(next.id);
      final p = c.view.forward(next.center);
      if (p.x < 20 ||
          p.x > c.size.width - 20 ||
          p.y < 20 ||
          p.y > c.size.height - 20) {
        c.pan(Pt(c.size.width / 2, c.size.height / 2) - p);
      }
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.pageDown): () =>
            turn(index + 1),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => turn(index - 1),
        if (enabled) ...{
          // Undo/redo can also revert pitch or solfège corrections, so the
          // right bar's review tab must refetch its page after history moves.
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
              historyMove(editor!.history.undo),
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
              historyMove(editor!.history.redo),
        },
        if (files) ...{
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
              runFileAction(FileAction.save),
          const SingleActivator(
            LogicalKeyboardKey.keyS,
            control: true,
            shift: true,
          ): () =>
              runFileAction(FileAction.saveAs),
          const SingleActivator(LogicalKeyboardKey.keyE, control: true): () =>
              runFileAction(FileAction.export),
        },
        if (!editing || chosen.isEmpty)
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              turn(index + 1),
        if (!editing || chosen.isEmpty)
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              turn(index - 1),
        const SingleActivator(LogicalKeyboardKey.home): () => turn(0),
        const SingleActivator(LogicalKeyboardKey.end): () => turn(count - 1),
        const SingleActivator(LogicalKeyboardKey.f8): c.toggle,
        if (enabled) ...{
          const SingleActivator(LogicalKeyboardKey.f3): () => jump(issues, 1),
          const SingleActivator(LogicalKeyboardKey.f3, shift: true): () =>
              jump(issues, -1),
        },
      },
      child: Focus(
        focusNode: keyboard,
        onFocusChange: (focus) {
          if (!focus) annotations.compare(false);
        },
        onKeyEvent: (_, event) {
          final key = event.logicalKey;
          if (editing && keyboard.hasPrimaryFocus && event is! KeyUpEvent) {
            final hardware = HardwareKeyboard.instance;
            if (key == LogicalKeyboardKey.escape) {
              annotations.adding = false;
              annotations.clearGesture();
              annotations.select(null);
              return KeyEventResult.handled;
            }
            if (hardware.isControlPressed && key == LogicalKeyboardKey.keyA) {
              annotations.selectSet(visible.map((m) => m.id).toSet());
              return KeyEventResult.handled;
            }
            if (chosen.isNotEmpty) {
              final step = hardware.isShiftPressed ? 5.0 : 0.5;
              final offset = {
                LogicalKeyboardKey.arrowLeft: Pt(-step, 0),
                LogicalKeyboardKey.arrowRight: Pt(step, 0),
                LogicalKeyboardKey.arrowUp: Pt(0, -step),
                LogicalKeyboardKey.arrowDown: Pt(0, step),
              }[key];
              if (offset != null) {
                shift(offset);
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.delete ||
                  key == LogicalKeyboardKey.keyL && hardware.isControlPressed) {
                final action = key == LogicalKeyboardKey.delete
                    ? ToolAction.delete
                    : chosen.any((m) => m.locked)
                    ? ToolAction.unlock
                    : ToolAction.lock;
                submit(
                  () => editor!.patch(
                    pageKey,
                    action.name,
                    transformMarks(chosen, action, sheet!.palette),
                  ),
                );
                return KeyEventResult.handled;
              }
              final digit = int.tryParse(key.keyLabel);
              if (digit != null &&
                  digit >= 1 &&
                  digit <= 7 &&
                  !hardware.isControlPressed) {
                submit(
                  () => editor!.patch(pageKey, '仅改数字', {
                    for (final m in chosen) m.id: {'number': digit},
                  }),
                );
                return KeyEventResult.handled;
              }
            }
          }
          if (event.logicalKey == LogicalKeyboardKey.tab &&
              keyboard.hasPrimaryFocus &&
              visible.isNotEmpty &&
              !HardwareKeyboard.instance.isControlPressed) {
            if (event is! KeyUpEvent) {
              selectRelative(HardwareKeyboard.instance.isShiftPressed ? -1 : 1);
            }
            return KeyEventResult.handled;
          }
          if (enabled &&
              event.logicalKey == LogicalKeyboardKey.keyV &&
              (!HardwareKeyboard.instance.isControlPressed ||
                  event is KeyUpEvent)) {
            annotations.compare(event is! KeyUpEvent);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 900;
            final panel = recognition || editing
                ? min(322.0, box.maxWidth * .72)
                : 0.0;
            // The right bar (notation quick edit + pitch review) lives beside
            // the canvas whenever there is a recognised sheet and no
            // full-height editor/recognition panel occupies the right side.
            // The notation tab needs a wide reader area; an explicitly opened
            // review tab stays available on narrower windows.
            final hasSheet = enabled && sheet?.job != null;
            final reviewing = rightbarMode == RightBarMode.review;
            final rightbarAvailable =
                box.maxWidth >= 960 || (reviewing && box.maxWidth >= 720);
            final showRightbar =
                hasSheet &&
                rightbar &&
                !recognition &&
                !editing &&
                rightbarAvailable;
            final rightbarWidth = showRightbar
                ? min(296.0, box.maxWidth * .32)
                : 0.0;
            final show =
                (sidebar ?? box.maxWidth >= 720) &&
                box.maxWidth - panel - rightbarWidth >= 520;
            const top = 58.0, bottom = 36.0;
            final rail = show ? min(172.0, box.maxWidth * .36) : 0.0;
            final showBar = enabled && box.maxHeight >= 200;
            final height = max(
              0.0,
              box.maxHeight - top - bottom - (showBar ? 44 : 0),
            );
            c.layout(Size(box.maxWidth - rail - panel - rightbarWidth, height));
            if (box.maxHeight < 130 || box.maxWidth < 280) {
              return Center(child: Text(t.app.resizeWindow));
            }
            return ListenableBuilder(
              listenable: c,
              builder: (context, _) {
                final percent = '${(c.zoom * 100).round()}%';
                final tools = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ToolGroup(
                      children: [
                        button(
                          Icons.remove_rounded,
                          t.reader.zoomOut,
                          () => c.scale(c.zoom / 1.25),
                        ),
                        PopupMenuButton<int>(
                          tooltip: t.reader.zoomLevel,
                          padding: EdgeInsets.zero,
                          onSelected: (v) => c.scale(v / 100),
                          itemBuilder: (_) => [
                            for (final i in [
                              25,
                              50,
                              75,
                              100,
                              125,
                              150,
                              200,
                              300,
                              500,
                            ])
                              PopupMenuItem(value: i, child: Text('$i%')),
                          ],
                          child: SizedBox(
                            width: 56,
                            height: 36,
                            child: Center(
                              child: Text(
                                percent,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: p.ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        button(
                          Icons.add_rounded,
                          t.reader.zoomIn,
                          () => c.scale(c.zoom * 1.25),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    _ToolGroup(
                      children: [
                        button(
                          Icons.fit_screen_outlined,
                          t.reader.fitPage,
                          () => c.fit(FitMode.page),
                          c.mode == FitMode.page,
                        ),
                        button(
                          Icons.swap_horiz_rounded,
                          t.reader.fitWidth,
                          () => c.fit(FitMode.width),
                          c.mode == FitMode.width,
                        ),
                        button(
                          Icons.gps_fixed_rounded,
                          t.reader.debugLocator,
                          c.toggle,
                          c.debug,
                        ),
                      ],
                    ),
                  ],
                );
                return Column(
                  children: [
                    Container(
                      height: top,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            p.surface,
                            Color.lerp(p.surface, p.paper, .55)!,
                          ],
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: p.line.withValues(alpha: .8),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Navigation lives in the leftbar; this bar starts
                          // with the document itself to avoid duplicate
                          // collapse/home buttons next to the rail's own.
                          Expanded(
                            child: box.maxWidth < 720
                                ? SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: tools,
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 10,
                                            right: 8,
                                          ),
                                          child: Text(
                                            score.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: p.ink,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -.1,
                                            ),
                                          ),
                                        ),
                                      ),
                                      tools,
                                    ],
                                  ),
                          ),
                          // A single restore control when the user closed the
                          // notation right bar; its own header has the close
                          // button while open, so there is never a duplicate.
                          if (hasSheet &&
                              !rightbar &&
                              !recognition &&
                              !editing &&
                              rightbarAvailable)
                            button(
                              Icons.view_sidebar_rounded,
                              t.rightbar.show,
                              toggleRightBar,
                            ),
                          if (enabled && sheet?.job != null)
                            button(
                              Icons.edit_note_rounded,
                              t.reader.editAnnotations,
                              toggleEditor,
                              editing,
                            ),
                          if (files)
                            ProjectMenu(run: writing ? null : runFileAction),
                          if (enabled) ...[
                            const SizedBox(width: 6),
                            if (wide)
                              FilledButton.tonalIcon(
                                onPressed: toggleRecognition,
                                style: FilledButton.styleFrom(
                                  backgroundColor: p.mint,
                                  foregroundColor: p.teal,
                                  minimumSize: const Size(0, 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                icon: running
                                    ? SizedBox.square(
                                        dimension: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: p.teal,
                                        ),
                                      )
                                    : Icon(Icons.graphic_eq_rounded, size: 18),
                                label: Text(
                                  running
                                      ? t.reader.recognizingPercent(
                                          percent: job.percent,
                                        )
                                      : t.reader.recognize,
                                ),
                              )
                            else
                              button(
                                running
                                    ? Icons.hourglass_top_rounded
                                    : Icons.graphic_eq_rounded,
                                running
                                    ? t.reader.recognizingPercent(
                                        percent: job.percent,
                                      )
                                    : t.reader.recognize,
                                toggleRecognition,
                                recognition || running,
                              ),
                          ],
                          const SizedBox(width: 8),
                          if (wide)
                            FilledButton.icon(
                              onPressed: widget.onOpen,
                              style: FilledButton.styleFrom(
                                backgroundColor: p.teal,
                                foregroundColor: p.onTeal,
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                elevation: 1,
                                shadowColor: p.teal.withValues(alpha: .3),
                              ),
                              icon: const Icon(
                                Icons.folder_open_rounded,
                                size: 18,
                              ),
                              label: Text(t.common.open),
                            )
                          else
                            button(
                              Icons.folder_open_rounded,
                              t.reader.openFile,
                              widget.onOpen,
                            ),
                        ],
                      ),
                    ),
                    if (showBar)
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: p.paper,
                          border: Border(
                            bottom: BorderSide(
                              color: p.line.withValues(alpha: .75),
                            ),
                          ),
                        ),
                        child: AnnotationBar(
                          configure: sheet?.job == null || all.isEmpty
                              ? null
                              : () => configureLayout(
                                  context,
                                  ref,
                                  score,
                                  index + 1,
                                  sheet!,
                                  all
                                      .where(
                                        (m) => m.aliases.contains(selected),
                                      )
                                      .firstOrNull,
                                ),
                          model: annotations,
                          sheet: sheet,
                          issues: issues,
                          jump: (d) => jump(issues, d),
                          locate: focusIssue,
                          failed:
                              setup?.hasError == true ||
                              projection?.hasError == true ||
                              concerns?.hasError == true,
                          review: sheet?.job == null || selected == null
                              ? null
                              : () => openReview(
                                  focus: selected,
                                  available: box.maxWidth >= 720,
                                ),
                          changeColor: (value) async {
                            try {
                              if (sheet?.job == null) return;
                              await editor!.history.run(
                                pageKey,
                                '配色',
                                () => editor.store.setPalette(score.id, value),
                                only: {'project_settings'},
                              );
                            } catch (e, st) {
                              if (context.mounted) {
                                ref
                                    .read(logProvider)
                                    .warning(
                                      'editor.palette_failed',
                                      '保存配色失败',
                                      error: e,
                                      stackTrace: st,
                                    );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(t.reader.paletteFailed(e: e)),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    Expanded(
                      child: Row(
                        children: [
                          if (show)
                            Container(
                              width: rail,
                              decoration: BoxDecoration(
                                color: p.surface.withValues(alpha: .55),
                                border: Border(
                                  right: BorderSide(
                                    color: p.line.withValues(alpha: .7),
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  if (height > 125)
                                    SizedBox(
                                      height: 44,
                                      child: Row(
                                        children: [
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              t.reader.pageCount(count: count),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: p.muted,
                                                fontSize: 11.5,
                                                letterSpacing: .4,
                                              ),
                                            ),
                                          ),
                                          // The only thumbnails toggle: it sits
                                          // inside the rail header it controls.
                                          Tooltip(
                                            message: t.reader.thumbnails,
                                            child: InkWell(
                                              onTap: () => setState(
                                                () => sidebar = false,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: SizedBox(
                                                width: 30,
                                                height: 30,
                                                child: Icon(
                                                  Icons.view_carousel_outlined,
                                                  size: 18,
                                                  color: p.muted,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                      ),
                                    ),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: scroll,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      itemCount: count,
                                      itemExtent: extent,
                                      itemBuilder: (context, i) {
                                        final g = score.pages[i];
                                        final selected = index == i;
                                        final dark =
                                            Theme.of(context).brightness ==
                                            Brightness.dark;
                                        return InkWell(
                                          onTap: () => turn(i),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 136,
                                                child: Center(
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 180,
                                                    ),
                                                    curve: Curves.easeOut,
                                                    decoration: BoxDecoration(
                                                      color: selected
                                                          ? p.mint
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                      boxShadow: selected
                                                          ? [
                                                              BoxShadow(
                                                                color: p.teal
                                                                    .withValues(
                                                                      alpha:
                                                                          .24,
                                                                    ),
                                                                blurRadius: 16,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      4,
                                                                    ),
                                                              ),
                                                            ]
                                                          : null,
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 10,
                                                        ),
                                                    child: Center(
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          color: p.page,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                5,
                                                              ),
                                                          border: Border.all(
                                                            color: selected
                                                                ? p.teal
                                                                : p.line,
                                                            width: selected
                                                                ? 2
                                                                : 1,
                                                          ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors
                                                                  .black
                                                                  .withValues(
                                                                    alpha: dark
                                                                        ? .4
                                                                        : .14,
                                                                  ),
                                                              blurRadius: 8,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    3,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                        padding:
                                                            const EdgeInsets.all(
                                                              2,
                                                            ),
                                                        child:
                                                            SizedBox.fromSize(
                                                              size: applyBoxFit(
                                                                BoxFit.contain,
                                                                Size(
                                                                  g.width,
                                                                  g.height,
                                                                ),
                                                                Size(
                                                                  rail * .58,
                                                                  106,
                                                                ),
                                                              ).destination,
                                                              child: PageRaster(
                                                                source: source,
                                                                index: i,
                                                                pixels:
                                                                    (112 * dpr)
                                                                        .ceil(),
                                                                log: ref.read(
                                                                  logProvider,
                                                                ),
                                                              ),
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 180,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 9,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: selected
                                                      ? p.teal
                                                      : Colors.transparent,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  '${i + 1}',
                                                  style: TextStyle(
                                                    color: selected
                                                        ? p.onTeal
                                                        : p.muted,
                                                    fontSize: 11.5,
                                                    fontWeight: selected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                    fontFamily: 'Segoe UI',
                                                    height: 1.35,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment.center,
                                  radius: .9,
                                  colors: [
                                    Color.lerp(p.canvas, p.surface, .5)!,
                                    p.canvas,
                                  ],
                                ),
                              ),
                              child: AnnotationLayer(
                                view: c.view,
                                marks: annotations.preview(visible),
                                more: annotations.multi,
                                box: annotations.box,
                                palette: sheet?.palette ?? Palette.staff,
                                selected: annotations.selected,
                                problem: annotations.hidden
                                    ? null
                                    : focused?.position,
                                child: HeadsOverlay(
                                  enabled:
                                      enabled &&
                                      (recognition || c.debug) &&
                                      !annotations.hidden,
                                  id: score.id,
                                  page: index + 1,
                                  view: c.view,
                                  onInspect: (uid) => openReview(
                                    focus: uid,
                                    available: box.maxWidth >= 720,
                                  ),
                                  child: (inspect) => PageViewport(
                                    controller: c,
                                    source: source,
                                    index: index,
                                    log: ref.read(logProvider),
                                    // Digits can be dragged freely at any time:
                                    // pressing a mark starts a move, dragging
                                    // empty canvas pans the page. Only full
                                    // editing mode turns empty-space drags
                                    // into box selection.
                                    // Grab (pan or pick up a digit) while reading;
                                    // precise (select/move) inside full edit mode.
                                    cursor: editing
                                        ? SystemMouseCursors.precise
                                        : SystemMouseCursors.grab,
                                    dragStart: (pos) {
                                      keyboard.requestFocus();
                                      annotations.begin(
                                        point(pos),
                                        visible,
                                        box: editing,
                                      );
                                    },
                                    dragUpdate: (e) {
                                      if (annotations.start == null) {
                                        c.pan(Pt(e.delta.dx, e.delta.dy));
                                      } else {
                                        annotations.update(
                                          point(e.localPosition),
                                          visible,
                                          c.zoom,
                                        );
                                      }
                                    },
                                    dragEnd: () {
                                      if (annotations.start != null) {
                                        annotations.finish(visible, shift);
                                      }
                                    },
                                    dragCancel: () {
                                      if (annotations.start != null) {
                                        setState(annotations.clearGesture);
                                      }
                                    },
                                    inspect: (pos) async {
                                      keyboard.requestFocus();
                                      final p = c.view.inverse(
                                        Pt(pos.dx, pos.dy),
                                      );
                                      final hit = hitTestMarks(visible, p);
                                      if (editing && annotations.adding) {
                                        setState(
                                          () => annotations.adding = false,
                                        );
                                        final pitch = await askValue(
                                          context,
                                          t.reader.addNoteTitle,
                                          'C4',
                                          hint: t.reader.addNoteHint,
                                        );
                                        if (pitch != null && mounted) {
                                          await submit(() async {
                                            final id = await editor!.add(
                                              pageKey,
                                              p,
                                              pitch,
                                            );
                                            if (mounted) annotations.select(id);
                                          });
                                        }
                                        return;
                                      }
                                      annotations.click(hit?.id);
                                      if (hit == null ||
                                          hit.head.containsPoint(p)) {
                                        inspect(pos);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (editing)
                            _SidePanel(
                              width: panel,
                              child: EditPanel(
                                page: pageKey,
                                model: annotations,
                                rows: chosen,
                                palette: sheet!.palette,
                                submit: submit,
                                turn: turn,
                                close: toggleEditor,
                              ),
                            ),
                          if (recognition)
                            _SidePanel(
                              width: panel,
                              child: RecognitionPanel(
                                score: score,
                                page: index + 1,
                                turn: turn,
                                close: () =>
                                    setState(() => recognition = false),
                              ),
                            ),
                          if (showRightbar)
                            _SidePanel(
                              width: rightbarWidth,
                              child: RightBar(
                                page: pageKey,
                                model: annotations,
                                rows: chosen,
                                palette: sheet!.palette,
                                submit: submit,
                                editing: annotations.editing,
                                onEnableEditing: openFullEditor,
                                onMore: toggleEditor,
                                onClose: toggleRightBar,
                                initialMode: rightbarMode,
                                focusUid: rightbarFocus,
                                modeRequest: rightbarRequest,
                                onModeChanged: (next) =>
                                    setState(() => rightbarMode = next),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      height: bottom,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border(
                          top: BorderSide(color: p.line.withValues(alpha: .8)),
                        ),
                      ),
                      child: Row(
                        children: [
                          _ToolGroup(
                            children: [
                              button(
                                Icons.chevron_left_rounded,
                                t.reader.previousPage,
                                index == 0 ? null : () => turn(index - 1),
                              ),
                              SizedBox(
                                width: 58,
                                child: Center(
                                  child: Text(
                                    '${index + 1} / $count',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                      fontFamily: 'Segoe UI',
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              button(
                                Icons.chevron_right_rounded,
                                t.reader.nextPage,
                                index + 1 == count
                                    ? null
                                    : () => turn(index + 1),
                              ),
                            ],
                          ),
                          // Brings the thumbnail rail back when it was closed
                          // via the rail's own header button or hidden by a
                          // narrow window. The top bar no longer duplicates it.
                          if (!show && box.maxWidth - panel >= 520) ...[
                            const SizedBox(width: 6),
                            button(
                              Icons.view_carousel_outlined,
                              t.reader.thumbnails,
                              () {
                                setState(() => sidebar = true);
                                reveal();
                              },
                            ),
                          ],
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.mint,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              percent,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: p.teal,
                                fontFamily: 'Segoe UI',
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.debug
                                  ? (c.hit == null
                                        ? t.reader.locatorHint
                                        : t.reader.locatorPoint(
                                            x: c.hit!.x.toStringAsFixed(2),
                                            y: c.hit!.y.toStringAsFixed(2),
                                          ))
                                  : (wide ? t.reader.navigationHint : ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: p.muted),
                            ),
                          ),
                          if (box.maxWidth > 580) _Revision(id: score.id),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// A rounded, low-contrast container that groups related toolbar buttons.
class _ToolGroup extends StatelessWidget {
  const _ToolGroup({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: dark
            ? p.paper.withValues(alpha: .55)
            : p.paper.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line.withValues(alpha: .75)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// Gives side panels a subtle lift and a rounded, inset edge.
/// Gives side panels a fixed width, a subtle lift and a rounded, inset edge.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.width, required this.child});
  final double width;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: p.line.withValues(alpha: .8))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .3 : .08),
            blurRadius: 18,
            offset: const Offset(-6, 0),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Revision extends ConsumerWidget {
  const _Revision({required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.colors;
    final t = context.t;
    return ref
        .watch(revisionProvider(id))
        .when(
          data: (rev) => Tooltip(
            message: t.reader.revisionTooltip(id: id, rev: rev),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.mint,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    ref.watch(archiveStateProvider(id)).value == true
                        ? Icons.cloud_done_outlined
                        : Icons.save_outlined,
                    size: 14,
                    color: p.teal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ref.watch(archiveStateProvider(id)).value == true
                        ? t.reader.archived
                        : t.reader.unarchived,
                    style: TextStyle(
                      fontSize: 12,
                      color: p.teal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          error: (_, _) => Text(t.reader.stateUnavailable),
          loading: () => Text(t.reader.reading),
        );
  }
}
