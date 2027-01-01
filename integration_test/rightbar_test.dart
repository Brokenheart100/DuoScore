import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/edit_model.dart';
import 'package:duoscore/ui/features/editor/edit_panel.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/rightbar.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/support/annotation_fixture.dart';

/// Real Windows integration check for the notation right bar. It drives the
/// app through WidgetTester inside the process; it never moves the user's
/// system mouse or steals desktop focus.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Windows right bar edits numbered notation in process', (
    t,
  ) async {
    await pdfrxFlutterInitialize();
    const root = String.fromEnvironment('PROJECT_ROOT');
    const out = String.fromEnvironment('REPORT_DIR', defaultValue: 'rightbar');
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
      await t.pump(const Duration(milliseconds: 250));
      final layer =
          frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await layer.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    Future<bool> until(bool Function() ok) async {
      for (var i = 0; i < 160; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (ok()) return true;
      }
      return false;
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
    expect(
      await until(() => find.byType(RightBar).evaluate().isNotEmpty),
      isTrue,
    );
    await t.pumpAndSettle();
    await shot('01-empty');

    final editor = container.read(editorProvider(score.id));
    final c = t.widget<PageViewport>(find.byType(PageViewport)).controller;
    final pageKey = (workspace: score.id, page: 1, job: 'seed');
    final initial = await editor.marks(pageKey);
    final target = initial.firstWhere((m) => m.staff == 1 && m.center.x > 90);
    // Bring the target into view and select it with an in-process tap.
    c.pan(
      Pt(c.size.width / 2, c.size.height / 2) - c.view.forward(target.center),
    );
    await t.pumpAndSettle();
    Offset screen(Pt p) {
      final q = c.view.forward(p);
      return t.getTopLeft(find.byType(PageViewport)) + Offset(q.x, q.y);
    }

    await t.tapAt(screen(target.center));
    expect(await until(() => find.text('数字').evaluate().isNotEmpty), isTrue);
    await t.pumpAndSettle();
    await shot('02-selected');

    // Visible digit, accidental and octave dots through the right bar.
    final next = target.glyph.digit.number == 5 ? 6 : 5;
    await t.tap(find.widgetWithText(InkWell, '$next'));
    expect(
      await until(
        () =>
            t
                .widget<InkWell>(
                  find.ancestor(
                    of: find.text('$next').last,
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap !=
            null,
      ),
      isTrue,
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('升号'));
    await t.pumpAndSettle();
    final expectedDots = target.glyph.digit.dots + 1;
    await t.tap(find.byTooltip('增加八度点'));
    await t.pumpAndSettle();
    expect(find.textContaining('上').evaluate().isNotEmpty, isTrue);
    await shot('03-edited');

    var current = (await editor.marks(pageKey))
        .singleWhere((m) => m.id == target.id);
    expect(current.glyph.digit.number, next);
    expect(current.glyph.digit.alter, 1);
    expect(current.glyph.digit.dots, expectedDots);
    // Undo the three committed notation edits to prove history integration.
    for (var i = 0; i < 3; i++) {
      await editor.history.undo();
    }
    current = (await editor.marks(pageKey))
        .singleWhere((m) => m.id == target.id);
    expect(current.glyph.digit.number, target.glyph.digit.number);
    expect(current.glyph.digit.alter, target.glyph.digit.alter);
    expect(current.glyph.digit.dots, target.glyph.digit.dots);
    await t.pumpAndSettle();

    // The full editor opens from the right bar and returns to it.
    await t.tap(find.text('更多编辑…'));
    expect(
      await until(() => find.byType(EditPanel).evaluate().isNotEmpty),
      isTrue,
    );
    await t.pumpAndSettle();
    expect(find.byType(RightBar), findsNothing);
    await shot('04-full-editor');
    await t.tap(find.byTooltip('结束编辑'));
    expect(
      await until(() => find.byType(RightBar).evaluate().isNotEmpty),
      isTrue,
    );
    await t.pumpAndSettle();

    // Collapse and restore from the single top-bar restore control.
    await t.tap(find.byTooltip('收起简谱栏'));
    expect(await until(() => find.byType(RightBar).evaluate().isEmpty), isTrue);
    await t.pumpAndSettle();
    expect(find.byTooltip('展开简谱栏'), findsOneWidget);
    expect(find.byType(RightBar), findsNothing);
    await shot('05-collapsed');
    await t.tap(find.byTooltip('展开简谱栏'));
    expect(
      await until(() => find.byType(RightBar).evaluate().isNotEmpty),
      isTrue,
    );
    await t.pumpAndSettle();
    expect(find.byTooltip('展开简谱栏'), findsNothing);

    // Pitch review now lives in the right bar's second tab. Switching tabs
    // shows the page's noteheads, the selected note's details and the inline
    // notehead metadata without any modal dialog.
    await t.tap(find.text('音高校对'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('调整唱名或音高'), findsOneWidget);
    expect(find.text('符头详情'), findsOneWidget);
    expect(find.textContaining('Bravura'), findsWidgets);
    expect(find.byType(AlertDialog), findsNothing);
    await shot('06-review');

    // Adjust the selected note's sounding pitch through the nested edit
    // dialog and confirm the persisted change shows up in the review tab.
    await t.ensureVisible(find.text('调整唱名或音高'));
    await t.pumpAndSettle();
    await t.tap(find.text('调整唱名或音高'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    final reviewed = (await editor.marks(pageKey))
        .singleWhere((m) => m.id == target.id);
    final shifted = Pitch.parse(reviewed.pitch).shift(1).toString();
    await t.tap(find.byKey(const ValueKey('修改内容')));
    await t.pumpAndSettle();
    await t.tap(find.text('实际音高').last);
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, '实际音高，例如 F#4'), shifted);
    await t.pumpAndSettle();
    await t.tap(find.text('应用修改'));
    await t.pumpAndSettle();
    for (var i = 0; i < 80; i++) {
      if (find.textContaining('实际 $shifted').evaluate().isNotEmpty) break;
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('实际 $shifted'), findsOneWidget);
    expect(find.textContaining('已更新'), findsOneWidget);
    final afterPitch = (await editor.marks(pageKey))
        .singleWhere((m) => m.id == target.id);
    expect(afterPitch.pitch, shifted);
    await shot('07-review-edited');

    // Switching back to the notation tab keeps the quick notation controls.
    await t.tap(find.text('简谱'));
    await t.pumpAndSettle();
    expect(find.text('数字'), findsOneWidget);
    debugPrint(
      'RightBar Windows integration verified: notation tabs, review in right bar, pitch edit, no dialogs',
    );
    await t.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 3)));
}
