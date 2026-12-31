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
import '../../../domain/engines/layout/annotations.dart';
import '../../../domain/page_geometry.dart';
import '../../../data/database/annotation_store.dart';
import '../music/music_review.dart';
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
import '../logs.dart';
import '../settings.dart';

class Reader extends ConsumerStatefulWidget {
  const Reader({
    super.key,
    required this.score,
    required this.onOpen,
    required this.onHome,
  });
  final Score score;
  final VoidCallback onOpen, onHome;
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
      style: IconButton.styleFrom(
        foregroundColor: selected ? p.teal : p.ink,
        backgroundColor: selected ? p.mint : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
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
    final running =
        enabled && ref.watch(progressProvider).value?.workspace == score.id;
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
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
              submit(editor!.history.undo),
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
              submit(editor!.history.redo),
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
            final show =
                (sidebar ?? box.maxWidth >= 720) && box.maxWidth - panel >= 520;
            const top = 62.0, bottom = 32.0;
            final rail = show ? min(160.0, box.maxWidth * .36) : 0.0;
            final showBar = enabled && box.maxHeight >= 200;
            final height = max(
              0.0,
              box.maxHeight - top - bottom - (showBar ? 42 : 0),
            );
            c.layout(Size(box.maxWidth - rail - panel, height));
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
                    button(
                      Icons.remove_rounded,
                      t.reader.zoomOut,
                      () => c.scale(c.zoom / 1.25),
                    ),
                    PopupMenuButton<int>(
                      tooltip: t.reader.zoomLevel,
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
                        width: 62,
                        height: 38,
                        child: Center(
                          child: Text(
                            percent,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    button(
                      Icons.add_rounded,
                      t.reader.zoomIn,
                      () => c.scale(c.zoom * 1.25),
                    ),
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
                );
                return Column(
                  children: [
                    Container(
                      height: top,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border(bottom: BorderSide(color: p.line)),
                      ),
                      child: Row(
                        children: [
                          Tooltip(
                            message: t.reader.recent,
                            child: InkWell(
                              onTap: widget.onHome,
                              child: Brand(compact: !wide),
                            ),
                          ),
                          const SizedBox(width: 12),
                          button(
                            Icons.view_sidebar_outlined,
                            t.reader.thumbnails,
                            () {
                              setState(() => sidebar = !show);
                              reveal();
                            },
                            show,
                          ),
                          if (wide) ...[
                            VerticalDivider(
                              indent: 18,
                              endIndent: 18,
                              width: 30,
                              color: p.line,
                            ),
                          ],
                          Expanded(
                            child: box.maxWidth < 720
                                ? SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: tools,
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          score.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.ink,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      tools,
                                    ],
                                  ),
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
                          if (box.maxWidth >= 520) ...[
                            const LogButton(),
                            const AppSettingsButton(),
                          ],
                          if (enabled && wide)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: FilledButton.tonalIcon(
                                onPressed: toggleRecognition,
                                icon: Icon(
                                  running
                                      ? Icons.hourglass_top_rounded
                                      : Icons.graphic_eq_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  running
                                      ? t.reader.recognizing
                                      : t.reader.recognize,
                                ),
                              ),
                            )
                          else if (enabled)
                            button(
                              running
                                  ? Icons.hourglass_top_rounded
                                  : Icons.graphic_eq_rounded,
                              t.reader.recognize,
                              toggleRecognition,
                              recognition || running,
                            ),
                          const SizedBox(width: 10),
                          if (wide)
                            FilledButton.icon(
                              onPressed: widget.onOpen,
                              icon: const Icon(
                                Icons.folder_open_rounded,
                                size: 19,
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
                      SizedBox(
                        height: 42,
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
                              : () => reviewMusic(context, (
                                  workspace: score.id,
                                  page: index + 1,
                                  job: sheet!.job!,
                                ), focus: selected),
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
                            SizedBox(
                              width: rail,
                              child: Column(
                                children: [
                                  if (height > 125)
                                    SizedBox(
                                      height: 46,
                                      child: Center(
                                        child: Text(
                                          t.reader.pageCount(count: count),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: p.muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: scroll,
                                      itemCount: count,
                                      itemExtent: extent,
                                      itemBuilder: (context, i) {
                                        final g = score.pages[i];
                                        final selected = index == i;
                                        return InkWell(
                                          onTap: () => turn(i),
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 136,
                                                child: Center(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: p.surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      border: Border.all(
                                                        color: selected
                                                            ? p.teal
                                                            : p.line,
                                                        width: selected ? 2 : 1,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    child: SizedBox.fromSize(
                                                      size: applyBoxFit(
                                                        BoxFit.contain,
                                                        Size(g.width, g.height),
                                                        Size(rail * .66, 122),
                                                      ).destination,
                                                      child: PageRaster(
                                                        source: source,
                                                        index: i,
                                                        pixels: (112 * dpr)
                                                            .ceil(),
                                                        log: ref.read(
                                                          logProvider,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${i + 1}',
                                                style: TextStyle(
                                                  color: selected
                                                      ? p.teal
                                                      : p.muted,
                                                  fontSize: 13,
                                                  fontWeight: selected
                                                      ? FontWeight.bold
                                                      : null,
                                                ),
                                              ),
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
                            child: ColoredBox(
                              color: p.canvas,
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
                                  child: (inspect) => PageViewport(
                                    controller: c,
                                    source: source,
                                    index: index,
                                    log: ref.read(logProvider),
                                    dragStart: !editing
                                        ? null
                                        : (pos) {
                                            keyboard.requestFocus();
                                            annotations.begin(
                                              point(pos),
                                              visible,
                                            );
                                          },
                                    dragUpdate: !editing
                                        ? null
                                        : (e) {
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
                                    dragEnd: !editing
                                        ? null
                                        : () => annotations.finish(
                                            visible,
                                            shift,
                                          ),
                                    dragCancel: !editing
                                        ? null
                                        : () => setState(
                                            annotations.clearGesture,
                                          ),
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
                            SizedBox(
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
                            SizedBox(
                              width: panel,
                              child: RecognitionPanel(
                                score: score,
                                page: index + 1,
                                turn: turn,
                                close: () =>
                                    setState(() => recognition = false),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      height: bottom,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      color: p.surface,
                      child: Row(
                        children: [
                          button(
                            Icons.chevron_left,
                            t.reader.previousPage,
                            index == 0 ? null : () => turn(index - 1),
                          ),
                          Text(
                            '${index + 1} / $count',
                            style: const TextStyle(fontSize: 13),
                          ),
                          button(
                            Icons.chevron_right,
                            t.reader.nextPage,
                            index + 1 == count ? null : () => turn(index + 1),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            percent,
                            style: TextStyle(fontSize: 12, color: p.muted),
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
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, size: 15, color: p.teal),
                const SizedBox(width: 5),
                Text(
                  ref.watch(archiveStateProvider(id)).value == true
                      ? t.reader.archived
                      : t.reader.unarchived,
                  style: TextStyle(fontSize: 12, color: p.teal),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          error: (_, _) => Text(t.reader.stateUnavailable),
          loading: () => Text(t.reader.reading),
        );
  }
}
