import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../domain/library_repository.dart';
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
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('未提交 · $e')));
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
  ]) => IconButton(
    tooltip: tip,
    icon: Icon(icon, size: 20),
    onPressed: action,
    style: IconButton.styleFrom(
      foregroundColor: selected ? teal : ink,
      backgroundColor: selected ? mint : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    ),
  );

  @override
  Widget build(BuildContext context) {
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
              return const Center(child: Text('请放大窗口'));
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
                      '缩小',
                      () => c.scale(c.zoom / 1.25),
                    ),
                    PopupMenuButton<int>(
                      tooltip: '缩放比例',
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
                      '放大',
                      () => c.scale(c.zoom * 1.25),
                    ),
                    button(
                      Icons.fit_screen_outlined,
                      '适页',
                      () => c.fit(FitMode.page),
                      c.mode == FitMode.page,
                    ),
                    button(
                      Icons.swap_horiz_rounded,
                      '适宽',
                      () => c.fit(FitMode.width),
                      c.mode == FitMode.width,
                    ),
                    button(
                      Icons.gps_fixed_rounded,
                      '调试定位点 (F8)',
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
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: line)),
                      ),
                      child: Row(
                        children: [
                          Tooltip(
                            message: '最近打开',
                            child: InkWell(
                              onTap: widget.onHome,
                              child: Brand(compact: !wide),
                            ),
                          ),
                          const SizedBox(width: 12),
                          button(Icons.view_sidebar_outlined, '页面缩略图', () {
                            setState(() => sidebar = !show);
                            reveal();
                          }, show),
                          if (wide) ...[
                            const VerticalDivider(
                              indent: 18,
                              endIndent: 18,
                              width: 30,
                              color: line,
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
                                          style: const TextStyle(
                                            color: ink,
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
                              '编辑标注',
                              toggleEditor,
                              editing,
                            ),
                          if (files)
                            ProjectMenu(run: writing ? null : runFileAction),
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
                                label: Text(running ? '识别中' : '识别乐谱'),
                              ),
                            )
                          else if (enabled)
                            button(
                              running
                                  ? Icons.hourglass_top_rounded
                                  : Icons.graphic_eq_rounded,
                              '识别乐谱',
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
                              label: const Text('打开'),
                            )
                          else
                            button(
                              Icons.folder_open_rounded,
                              '打开 PDF 或工程',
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
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('保存配色失败 · $e')),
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
                                          '页面  ·  $count',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: muted,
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
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      border: Border.all(
                                                        color: selected
                                                            ? teal
                                                            : line,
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
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${i + 1}',
                                                style: TextStyle(
                                                  color: selected
                                                      ? teal
                                                      : muted,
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
                              color: const Color(0xffe2e8e8),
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
                                          '补漏 · 实际音高',
                                          'C4',
                                          hint: '例如 G4、Bb3 或 F#4',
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
                      color: Colors.white,
                      child: Row(
                        children: [
                          button(
                            Icons.chevron_left,
                            '上一页',
                            index == 0 ? null : () => turn(index - 1),
                          ),
                          Text(
                            '${index + 1} / $count',
                            style: const TextStyle(fontSize: 13),
                          ),
                          button(
                            Icons.chevron_right,
                            '下一页',
                            index + 1 == count ? null : () => turn(index + 1),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            percent,
                            style: const TextStyle(fontSize: 12, color: muted),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.debug
                                  ? (c.hit == null
                                        ? '定位模式 · 点击查看坐标'
                                        : '${c.hit!.x.toStringAsFixed(2)}, ${c.hit!.y.toStringAsFixed(2)} pt')
                                  : (wide
                                        ? 'Ctrl + 滚轮缩放    ·    拖动平移    ·    ← → 翻页'
                                        : ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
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
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(revisionProvider(id))
      .when(
        data: (rev) => Tooltip(
          message: '工作区 $id · 修订 $rev',
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, size: 15, color: teal),
              SizedBox(width: 5),
              Text(
                ref.watch(archiveStateProvider(id)).value == true
                    ? '已写入工程文件'
                    : '已在本机保存 · 未归档',
                style: const TextStyle(fontSize: 12, color: teal),
              ),
              SizedBox(width: 8),
            ],
          ),
        ),
        error: (_, _) => const Text('本机状态不可用'),
        loading: () => const Text('正在读取…'),
      );
}
