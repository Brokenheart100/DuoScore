import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/editor/edit_model.dart';
import 'package:duoscore/ui/features/editor/edit_panel.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/rightbar.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/annotation_fixture.dart';

class _Images implements RasterSource {
  @override
  Future<ui.Image?> render(int index, int width) async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    final picture = recorder.endRecording();
    final result = picture.toImageSync(12, 5);
    picture.dispose();
    return result;
  }

  @override
  Future<void> close() async {}
}

class _UnusedEngine implements PageEngine {
  @override
  Future<String> initialize(StopToken token) async => 'test';
  @override
  Future<Json> recognize({
    required String source,
    required String sha,
    required int page,
    required Directory folder,
    required RecognitionOptions options,
    required StopToken token,
    required void Function(String) progress,
    required CacheReader cached,
  }) async => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async => LocaleSettings.setLocale(AppLocale.zh));

  void desktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<({ProviderContainer container, Score score})> pumpReader(
    WidgetTester tester,
  ) async {
    // In-memory database + runAsync for real file IO: testWidgets runs in a
    // FakeAsync zone where awaiting real IO before pumping would stall.
    final work = Directory.systemTemp.createTempSync('duoscore rightbar ');
    final db = WorkspaceDatabase(NativeDatabase.memory());
    final library = LocalLibrary(db, work, (_) async {
      const box = (left: 0.0, bottom: 0.0, right: 600.0, top: 800.0);
      return [const PageGeometry(box, box, 0)];
    });
    final store = RecognitionStore(db);
    final queue = RecognitionQueue(
      store,
      work,
      (paths, folder) => _UnusedEngine(),
    );
    late Score score;
    await tester.runAsync(() async {
      score = await library.importPdf('test/fixtures/p0/A1-1.pdf');
      await seed(store, score, [
        [
          for (int i = 0; i < 8; i++)
            fixtureHead(i, Pt(70.0 + i * 55.0, 120.0)),
        ],
      ]);
    });
    addTearDown(() async {
      await queue.close();
      await db.close();
      work.deleteSync(recursive: true);
    });
    final container = ProviderContainer.test(
      overrides: [
        libraryProvider.overrideWithValue(library),
        queueProvider.overrideWithValue(queue),
        rasterProvider.overrideWith((ref, path) => _Images()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DuoScore()),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => container.read(readerProvider.notifier).reopen(score.id),
    );
    await tester.pumpAndSettle();
    return (container: container, score: score);
  }

  Future<List<Mark>> marks(ProviderContainer container, Score score) =>
      container.read(editorProvider(score.id)).marks((
        workspace: score.id,
        page: 1,
        job: 'seed',
      ));

  Offset screenOf(WidgetTester tester, Mark m) {
    final c = tester.widget<PageViewport>(find.byType(PageViewport)).controller;
    final q = c.view.forward(m.center);
    return tester.getTopLeft(find.byType(PageViewport)) + Offset(q.x, q.y);
  }

  testWidgets('right bar shows its empty state and opens the full editor', (
    tester,
  ) async {
    desktop(tester);
    await pumpReader(tester);
    expect(find.byType(RightBar), findsOneWidget);
    expect(find.text('简谱修改'), findsOneWidget);
    expect(find.text('未选中标注'), findsOneWidget);
    expect(find.text('数字'), findsNothing);
    // The right bar can enable annotation editing on the canvas.
    await tester.tap(find.text('编辑标注'));
    await tester.pumpAndSettle();
    expect(find.byType(EditPanel), findsOneWidget);
    expect(find.byType(RightBar), findsNothing);
    expect(find.text('编辑 · 已选 0'), findsOneWidget);
    // Closing the editor brings the notation bar back.
    await tester.tap(find.byTooltip('结束编辑'));
    await tester.pumpAndSettle();
    expect(find.byType(EditPanel), findsNothing);
    expect(find.byType(RightBar), findsOneWidget);
    expect(find.text('未选中标注'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selecting a mark edits its numbered notation from the right bar',
    (tester) async {
      desktop(tester);
      final (:container, :score) = await pumpReader(tester);
      final before = await marks(container, score);
      final target = before.first;
      final originalDigit = target.glyph.digit;
      await tester.tapAt(screenOf(tester, target));
      await tester.pumpAndSettle();
      // A selection replaces the empty state with the notation controls.
      expect(find.text('未选中标注'), findsNothing);
      expect(find.text('数字'), findsOneWidget);
      expect(find.text('升降号'), findsOneWidget);
      expect(find.text('八度点'), findsOneWidget);
      // Visible digit.
      final nextNumber = originalDigit.number == 5 ? 6 : 5;
      await tester.tap(find.widgetWithText(InkWell, '$nextNumber'));
      await tester.pumpAndSettle();
      expect(
        (await marks(
          container,
          score,
        )).singleWhere((m) => m.id == target.id).glyph.digit.number,
        nextNumber,
      );
      // Visible accidental: sharp.
      await tester.tap(find.byTooltip('升号'));
      await tester.pumpAndSettle();
      expect(
        (await marks(
          container,
          score,
        )).singleWhere((m) => m.id == target.id).glyph.digit.alter,
        1,
      );
      // Octave dots.
      await tester.tap(find.byTooltip('增加八度点'));
      await tester.pumpAndSettle();
      expect(
        (await marks(
          container,
          score,
        )).singleWhere((m) => m.id == target.id).glyph.digit.dots,
        1,
      );
      await tester.tap(find.byTooltip('减少八度点'));
      await tester.pumpAndSettle();
      expect(
        (await marks(
          container,
          score,
        )).singleWhere((m) => m.id == target.id).glyph.digit.dots,
        0,
      );
      // Restore the displayed solfège back to the automatic value.
      await tester.tap(find.widgetWithText(OutlinedButton, '恢复唱名'));
      await tester.pumpAndSettle();
      final restored = (await marks(
        container,
        score,
      )).singleWhere((m) => m.id == target.id).glyph.digit;
      expect(restored.number, originalDigit.number);
      expect(restored.alter, originalDigit.alter);
      expect(restored.dots, originalDigit.dots);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('collapsing the right bar leaves a single restore control', (
    tester,
  ) async {
    desktop(tester);
    await pumpReader(tester);
    expect(find.byTooltip('收起简谱栏'), findsOneWidget);
    expect(find.byTooltip('展开简谱栏'), findsNothing);
    await tester.tap(find.byTooltip('收起简谱栏'));
    await tester.pumpAndSettle();
    expect(find.byType(RightBar), findsNothing);
    expect(find.byTooltip('展开简谱栏'), findsOneWidget);
    await tester.tap(find.byTooltip('展开简谱栏'));
    await tester.pumpAndSettle();
    expect(find.byType(RightBar), findsOneWidget);
    expect(find.byTooltip('展开简谱栏'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('right bar adapts to narrow windows without overflowing', (
    tester,
  ) async {
    desktop(tester);
    await pumpReader(tester);
    for (final size in [
      const Size(1280, 720),
      const Size(1000, 700),
      const Size(960, 620),
      const Size(900, 600),
      const Size(570, 440),
      const Size(320, 260),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'size $size');
      if (size.width < 960) {
        expect(find.byType(RightBar), findsNothing, reason: 'size $size');
      }
    }
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(find.byType(RightBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pitch review lives in the right bar tab, not in a dialog', (
    tester,
  ) async {
    desktop(tester);
    await pumpReader(tester);
    expect(find.byType(RightBar), findsOneWidget);
    expect(find.text('简谱'), findsOneWidget);
    expect(find.text('音高校对'), findsOneWidget);
    await tester.tap(find.text('音高校对'));
    await tester.pumpAndSettle();
    // No modal dialog: review content is rendered inside the right bar.
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.descendant(
        of: find.byType(RightBar),
        matching: find.textContaining('符头'),
      ),
      findsWidgets,
    );
    expect(find.text('调整唱名或音高'), findsOneWidget);
    // Notehead details are shown inline (former “符头详情” dialog).
    expect(find.text('符头详情'), findsOneWidget);
    expect(find.textContaining('Bravura'), findsWidgets);
    // Opening the pitch edit dialog returns to the right bar after apply.
    await tester.tap(find.text('调整唱名或音高'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(RightBar), findsOneWidget);
    // Switching back restores the notation controls for the selection.
    await tester.tap(find.text('简谱'));
    await tester.pumpAndSettle();
    expect(find.text('未选中标注'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the annotation bar opens review inside the right bar', (
    tester,
  ) async {
    desktop(tester);
    final (:container, :score) = await pumpReader(tester);
    final target = (await marks(container, score)).first;
    await tester.tapAt(screenOf(tester, target));
    await tester.pumpAndSettle();
    expect(find.text('校对所选'), findsOneWidget);
    await tester.tap(find.text('校对所选'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(RightBar), findsOneWidget);
    expect(find.text('调整唱名或音高'), findsOneWidget);
    // The review list focuses the selected mark's head.
    expect(
      find.descendant(
        of: find.byType(RightBar),
        matching: find.textContaining(target.id),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('digits can be dragged freely without entering edit mode', (
    tester,
  ) async {
    desktop(tester);
    final (:container, :score) = await pumpReader(tester);
    final before = await marks(container, score);
    final target = before.first;
    final original = target.center;
    // No edit mode: RightBar shows its empty state and EditPanel is absent.
    expect(find.byType(EditPanel), findsNothing);
    // Drag by an arbitrary, non-grid offset that does not line up with any
    // other notehead or mark.
    const offset = Offset(37, -23);
    await tester.dragFrom(screenOf(tester, target), offset);
    await tester.pumpAndSettle();
    final moved = (await marks(
      container,
      score,
    )).singleWhere((m) => m.id == target.id);
    final c = tester.widget<PageViewport>(find.byType(PageViewport)).controller;
    final expected = original + Pt(offset.dx / c.zoom, offset.dy / c.zoom);
    expect(moved.manual, isTrue);
    expect(moved.center.x, closeTo(expected.x, 0.75));
    expect(moved.center.y, closeTo(expected.y, 0.75));
    // A single committed move in history, undoable back to the original spot.
    final editor = container.read(editorProvider(score.id));
    expect(editor.history.commands, hasLength(1));
    await editor.history.undo();
    await tester.pumpAndSettle();
    final restored = (await marks(
      container,
      score,
    )).singleWhere((m) => m.id == target.id);
    expect(restored.center.x, closeTo(original.x, 1e-6));
    expect(restored.center.y, closeTo(original.y, 1e-6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging empty canvas outside edit mode still pans', (
    tester,
  ) async {
    desktop(tester);
    final (:container, :score) = await pumpReader(tester);
    final before = await marks(container, score);
    final c = tester.widget<PageViewport>(find.byType(PageViewport)).controller;
    final origin = c.view.origin;
    // Drag from an empty area well away from any mark.
    final empty =
        tester.getBottomRight(find.byType(PageViewport)) - const Offset(40, 40);
    await tester.dragFrom(empty, const Offset(-40, -30));
    await tester.pumpAndSettle();
    expect(c.view.origin, isNot(origin));
    final after = await marks(container, score);
    for (final m in before) {
      final n = after.singleWhere((x) => x.id == m.id);
      expect(n.center, m.center);
      expect(n.manual, m.manual);
    }
    expect(container.read(editorProvider(score.id)).history.commands, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit mode can still turn snapping on for alignment', (
    tester,
  ) async {
    desktop(tester);
    await pumpReader(tester);
    await tester.tap(find.byTooltip('编辑标注'));
    await tester.pumpAndSettle();
    final panel = tester.widget<EditPanel>(find.byType(EditPanel));
    // Snapping is off by default for free movement but remains available.
    expect(panel.model.snap, isFalse);
    final toggle = find.descendant(
      of: find.byType(EditPanel),
      matching: find.byType(Switch),
    );
    expect(toggle, findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(panel.model.snap, isTrue);
    expect(tester.takeException(), isNull);
  });
}
