import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/leftbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _box = (left: 10.0, bottom: 20.0, right: 610.0, top: 820.0);

class _Library implements LibraryRepository {
  @override
  Future<Score> importPdf(String path) async => Score(
    path,
    path,
    path,
    path,
    const [PageGeometry(_box, _box, 0), PageGeometry(_box, _box, 90)],
  );

  @override
  Future<Score> reopen(String id) => importPdf(id);
  @override
  Stream<List<Recent>> recent() => Stream.value(const <Recent>[]);
  @override
  Stream<int> watchRevision(String id) => const Stream<int>.empty();
}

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

void main() {
  tearDown(() async => LocaleSettings.setLocale(AppLocale.zh));

  void setWindow(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    final container = ProviderContainer.test(
      overrides: [
        libraryProvider.overrideWithValue(_Library()),
        pickerProvider.overrideWithValue(() async => 'picked.pdf'),
        rasterProvider.overrideWith((ref, path) => _Images()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DuoScore()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'leftbar carries brand, navigation, logs and appearance on home',
    (tester) async {
      setWindow(tester, const Size(1440, 900));
      await pumpApp(tester);
      expect(find.byType(AppLeftBar), findsOneWidget);
      expect(
        tester.getSize(find.byType(AppLeftBar)).width,
        AppLeftBar.expandedWidth,
      );
      expect(find.text('导航'), findsOneWidget);
      expect(find.text('首页'), findsOneWidget);
      expect(find.text('打开乐谱'), findsOneWidget);
      expect(find.text('运行日志'), findsOneWidget);
      expect(find.text('外观'), findsOneWidget);
      expect(find.byTooltip('收起侧边栏'), findsOneWidget);
      expect(find.byTooltip('外观与语言'), findsOneWidget);
      // Log viewer opens from the rail and returns to the same screen.
      await tester.tap(find.text('运行日志'));
      await tester.pumpAndSettle();
      expect(find.text('DuoScore 运行日志'), findsOneWidget);
      await tester.tap(find.byTooltip('返回'));
      await tester.pumpAndSettle();
      expect(find.text('打开一份乐谱'), findsOneWidget);
      // Appearance dialog opens from the rail.
      await tester.tap(find.text('外观'));
      await tester.pumpAndSettle();
      expect(find.text('外观与语言'), findsOneWidget);
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(find.text('打开一份乐谱'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leftbar collapses to icons and expands again', (tester) async {
    setWindow(tester, const Size(1440, 900));
    await pumpApp(tester);
    await tester.tap(find.byTooltip('收起侧边栏'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AppLeftBar)).width,
      AppLeftBar.collapsedWidth,
    );
    expect(find.text('导航'), findsNothing);
    expect(find.text('打开乐谱'), findsNothing);
    // Icons keep their accessible names through tooltips.
    expect(find.byTooltip('打开乐谱'), findsOneWidget);
    expect(find.byTooltip('运行日志'), findsOneWidget);
    expect(find.byTooltip('外观与语言'), findsOneWidget);
    expect(find.byTooltip('展开侧边栏'), findsOneWidget);
    await tester.tap(find.byTooltip('外观与语言'));
    await tester.pumpAndSettle();
    expect(find.text('外观与语言'), findsOneWidget);
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('展开侧边栏'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AppLeftBar)).width,
      AppLeftBar.expandedWidth,
    );
    expect(find.text('打开乐谱'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'leftbar shows the current score and opens files from the reader',
    (tester) async {
      setWindow(tester, const Size(1440, 900));
      final container = await pumpApp(tester);
      await tester.tap(find.text('打开 PDF 或工程'));
      await tester.pumpAndSettle();
      expect(find.byType(PageViewport), findsOneWidget);
      expect(find.text('当前乐谱'), findsOneWidget);
      // The rail shows the file stem; the reader top bar keeps the full name.
      expect(find.text('picked'), findsOneWidget);
      expect(find.text('picked.pdf'), findsOneWidget);
      expect(find.byTooltip('picked.pdf'), findsOneWidget);
      // The reader top bar no longer duplicates the log/settings entries.
      expect(find.byType(AppLeftBar), findsOneWidget);
      expect(find.byTooltip('运行日志'), findsOneWidget);
      expect(find.byTooltip('外观与语言'), findsOneWidget);
      // Only the rail's own collapse arrow exists; the reader top bar no
      // longer adds a second home/collapse pair next to the rail.
      expect(find.byTooltip('收起侧边栏'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      // Thumbnails toggle lives in the rail header it controls; no second
      // toggle is rendered in the reader top bar.
      expect(find.byTooltip('页面缩略图'), findsOneWidget);
      expect(find.byType(PageViewport), findsOneWidget);
      // Closing the rail from its header hides it and exposes the bottom-bar
      // restore action instead.
      await tester.tap(find.byTooltip('页面缩略图'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('页面缩略图'), findsOneWidget);
      expect(find.byType(PageViewport), findsOneWidget);
      // The single thumbnails toggle now restores the rail.
      await tester.tap(find.byTooltip('页面缩略图'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('页面缩略图'), findsOneWidget);
      await tester.tap(find.byTooltip('外观与语言'));
      await tester.pumpAndSettle();
      expect(find.text('外观与语言'), findsOneWidget);
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      // Home in the rail returns to the library.
      await tester.tap(find.text('首页'));
      await tester.pumpAndSettle();
      expect(find.byType(PageViewport), findsNothing);
      expect(find.text('打开一份乐谱'), findsOneWidget);
      expect(container.read(readerProvider).score, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leftbar adapts to narrow windows without overflowing', (
    tester,
  ) async {
    setWindow(tester, const Size(1440, 900));
    await pumpApp(tester);
    // Below 960 the rail is forced to icons and cannot be expanded.
    tester.view.physicalSize = const Size(800, 600);
    await tester.pumpAndSettle();
    expect(find.byType(AppLeftBar), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppLeftBar)).width,
      AppLeftBar.collapsedWidth,
    );
    expect(find.byTooltip('展开侧边栏'), findsNothing);
    expect(find.byTooltip('打开乐谱'), findsOneWidget);
    // Below 320 the rail is hidden entirely so the resize hint has room.
    tester.view.physicalSize = const Size(300, 240);
    await tester.pumpAndSettle();
    expect(find.byType(AppLeftBar), findsNothing);
    expect(find.byType(PageViewport), findsNothing);
    expect(find.text('打开一份乐谱'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Restoring a wide window brings the expanded rail back.
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(find.byType(AppLeftBar), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppLeftBar)).width,
      AppLeftBar.expandedWidth,
    );
    expect(tester.takeException(), isNull);
  });
}
