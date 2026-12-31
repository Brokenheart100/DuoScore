import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/edit_model.dart';
import 'package:duoscore/ui/features/editor/edit_panel.dart';
import 'package:flutter/services.dart';
import 'package:duoscore/ui/features/editor/painters/mark_painter.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/support/annotation_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('P6 Windows gestures, focus, lock, undo and merge', (t) async {
    await pdfrxFlutterInitialize();
    const root = String.fromEnvironment('PROJECT_ROOT');
    const out = String.fromEnvironment('REPORT_DIR', defaultValue: 'P6/window');
    final dir = Directory('$root/artifacts/verification/$out')
      ..createSync(recursive: true);
    final work = dir.createTempSync('run');
    final db = WorkspaceDatabase.file(File('${work.path}/workspace.sqlite'));
    final library = LocalLibrary(db, work, inspectPdf);
    final store = RecognitionStore(db);
    final queue = RecognitionQueue(
      store,
      work,
      (_, _) => throw StateError('no rerun'),
    );
    final score = await library.importPdf('$root/test/fixtures/p0/B-1.pdf');
    await seed(store, score, [reference(root, 'B-1')]);
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(library),
        destinationProvider.overrideWithValue(
          (_, ext) async => '${work.path}/edited.$ext',
        ),
        queueProvider.overrideWithValue(queue),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await queue.close();
      await db.close();
    });
    final frame = GlobalKey();
    Future<void> shot(String name) async {
      await t.pump(const Duration(milliseconds: 200));
      final layer =
          frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await layer.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<void> until(bool Function() ok) async {
      for (int i = 0; i < 160; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (ok()) return;
      }
      await shot('timeout');
      fail('timeout');
    }

    await t.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: UncontrolledProviderScope(
          container: container,
          child: const DuoScore(),
        ),
      ),
    );
    await container.read(readerProvider.notifier).reopen(score.id);
    await t.pumpAndSettle();
    MarkPainter layer() =>
        t.widget<CustomPaint>(find.byKey(const Key('marks'))).painter!
            as MarkPainter;
    final c = t.widget<PageViewport>(find.byType(PageViewport)).controller;
    final editor = container.read(editorProvider(score.id));
    await until(() => layer().marks.length == 216);
    await t.tap(find.byTooltip('编辑标注'));
    await t.pumpAndSettle();
    c.scale(3);
    final original = layer().marks.firstWhere(
      (m) => m.staff == 1 && m.center.x > 90,
    );
    c.pan(
      Pt(c.size.width / 2, c.size.height / 2) - c.view.forward(original.center),
    );
    await t.pumpAndSettle();
    Offset screen(Pt p) {
      final q = c.view.forward(p);
      return t.getTopLeft(find.byType(PageViewport)) + Offset(q.x, q.y);
    }

    dynamic current() => layer().marks.singleWhere((m) => m.id == original.id);
    Future<void> key(
      LogicalKeyboardKey k, {
      bool ctrl = false,
      bool shift = false,
    }) async {
      if (ctrl) await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(k);
      if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      if (ctrl) await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pumpAndSettle();
    }

    await t.tapAt(screen(original.center));
    await t.pumpAndSettle();
    expect(layer().selected, original.id);
    await until(
      () => container
          .read(warningsProvider((workspace: score.id, page: 1, job: 'seed')))
          .hasValue,
    );
    await t.pumpAndSettle();
    await shot('panel');
    await t.dragFrom(screen(original.center), const Offset(36, 54));
    await until(() => current().manual == true);
    expect(editor.history.commands.length, 1);
    final moved = current().center as Pt;
    await key(LogicalKeyboardKey.arrowRight);
    await until(() => current().center.x == moved.x + .5);
    await key(LogicalKeyboardKey.arrowDown, shift: true);
    await until(() => current().center.y == moved.y + 5);
    await key(LogicalKeyboardKey.digit3);
    await until(() => current().glyph.digit.number == 3);
    await t.ensureVisible(find.byTooltip('#c22446'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('#c22446'));
    await until(() => current().style['color'] == 0xffc22446);
    await t.ensureVisible(find.text('加粗'));
    await t.pumpAndSettle();
    await t.tap(find.text('加粗'));
    await until(() => current().style['bold'] == true);
    await t.tap(find.byTooltip('DuoScore'));
    await t.pumpAndSettle();
    await t.tap(find.text('Georgia'));
    await t.pumpAndSettle();
    await until(() => current().style['font'] == 'Georgia');
    await shot('styled');
    await t.ensureVisible(find.text('补漏'));
    await t.pumpAndSettle();
    await key(LogicalKeyboardKey.keyL, ctrl: true);
    await until(() => current().locked == true);
    await key(LogicalKeyboardKey.delete);
    expect(layer().marks.length, 216);
    await key(LogicalKeyboardKey.keyL, ctrl: true);
    await until(() => !current().locked);
    await key(LogicalKeyboardKey.delete);
    await until(() => layer().marks.length == 215);
    await key(LogicalKeyboardKey.keyZ, ctrl: true);
    await until(() => layer().marks.length == 216);
    await key(LogicalKeyboardKey.keyY, ctrl: true);
    await until(() => layer().marks.length == 215);
    await key(LogicalKeyboardKey.keyZ, ctrl: true);
    await until(() => layer().marks.length == 216);
    await key(LogicalKeyboardKey.tab);
    expect(layer().selected, isNot(original.id));
    await key(LogicalKeyboardKey.tab, shift: true);
    expect(layer().selected, original.id);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.tapAt(
      screen(
        layer().marks
            .firstWhere(
              (m) => m.staff == 1 && m.center.x > original.center.x + 30,
            )
            .center,
      ),
    );
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(find.text('编辑 · 已选 2'), findsOneWidget);
    await t.tap(find.text('水平对齐'));
    await until(() => editor.history.commands.last.name == 'alignY');
    await t.pumpAndSettle();
    await t.dragFrom(
      screen(moved) - const Offset(130, 100),
      const Offset(290, 150),
    );
    await t.pumpAndSettle();
    final model = t.widget<EditPanel>(find.byType(EditPanel)).model;
    expect(model.selection.length, greaterThan(1));
    await shot('box');
    final origin = c.view.origin;
    await t.sendKeyDownEvent(LogicalKeyboardKey.space);
    await t.dragFrom(screen(moved), const Offset(-35, -50));
    await t.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(c.view.origin, isNot(origin));
    await t.pumpAndSettle();
    await t.tap(find.text('补漏'));
    await t.pumpAndSettle();
    await t.tapAt(screen(moved) + const Offset(80, 85));
    await t.pumpAndSettle();
    expect(find.byType(EditableText), findsOneWidget);
    final count = editor.history.commands.length;
    await key(LogicalKeyboardKey.delete);
    await key(LogicalKeyboardKey.digit2);
    expect(editor.history.commands.length, count);
    await t.enterText(find.byType(EditableText), 'F#4');
    await t.tap(find.text('确定'));
    await until(() => layer().marks.length == 217);
    await t.pumpAndSettle();
    await shot('added');
    await key(LogicalKeyboardKey.keyS, ctrl: true);
    await until(() => find.text('已写入工程文件').evaluate().isNotEmpty);
    expect(File('${work.path}/edited.duoscore').existsSync(), true);
    await shot('saved');
    final next = reference(root, 'B-1')
      ..removeWhere((h) => h['x'] == original.anchor.x && h['staff'] == 1);
    await seed(store, score, [next], job: 'fresh');
    await t.pumpAndSettle();
    void preview() =>
        previewMerge(t.element(find.byType(EditPanel)), editor, 1, 'fresh');
    preview();
    await until(() => find.text('确认合并').evaluate().isNotEmpty);
    await t.pumpAndSettle();
    await shot('preview');
    await t.tap(find.text('取消'));
    await t.pumpAndSettle();
    expect((await store.statuses(score.id).first).single.active, 'seed');
    preview();
    await until(() => find.text('确认合并').evaluate().isNotEmpty);
    await t.pumpAndSettle();
    await t.tap(find.text('确认合并'));
    await until(() => find.text('独立找回').evaluate().isNotEmpty);
    await t.pumpAndSettle();
    await shot('pending');
    await key(LogicalKeyboardKey.keyZ, ctrl: true);
    await until(() => layer().marks.length == 217);
    expect((await store.statuses(score.id).first).single.active, 'seed');
    debugPrint(
      'P6 gestures, keys, dialog focus, add, cancel, merge and undo verified',
    );
    await t.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 3)));
}
