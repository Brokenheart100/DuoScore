import 'dart:ui' as ui;

import 'package:duoscore/app/app_settings.dart';
import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _box = (left: 10.0, bottom: 20.0, right: 610.0, top: 820.0);

Score _score(String id) => Score(id, '$id.pdf', id, id, [
  const PageGeometry(_box, _box, 0),
  const PageGeometry(_box, _box, 90),
]);

class _Library implements LibraryRepository {
  _Library({this.entries = const []});
  final List<Recent> entries;
  final opened = <String>[];
  @override
  Future<Score> importPdf(String path) async {
    opened.add(path);
    return _score(path);
  }

  @override
  Future<Score> reopen(String id) => importPdf(id);
  @override
  Stream<List<Recent>> recent() => Stream.value(entries);
  @override
  Stream<int> watchRevision(String id) => const Stream<int>.empty();
}

class _Images implements RasterSource {
  @override
  Future<ui.Image?> render(int index, int width) async => _image();
  static ui.Image _image() {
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

  /// Use a typical desktop window so the wide library layout and recent list
  /// are on screen; the default 800x600 test surface is a compact window.
  void useDesktopWindow(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('library home shows the refreshed hero, keycaps and empty state', (
    tester,
  ) async {
    useDesktopWindow(tester);
    final container = ProviderContainer.test(
      overrides: [libraryProvider.overrideWithValue(_Library())],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DuoScore()),
    );
    await tester.pumpAndSettle();
    expect(find.text('DuoScore'), findsOneWidget);
    expect(find.text('本地离线乐谱工作台'), findsOneWidget);
    expect(find.text('打开一份乐谱'), findsOneWidget);
    expect(find.text('打开 PDF 或工程'), findsOneWidget);
    expect(find.text('Ctrl'), findsOneWidget);
    expect(find.text('O'), findsOneWidget);
    expect(find.text('从这里继续最近的乐谱'), findsOneWidget);
    expect(find.text('暂无最近打开的乐谱'), findsOneWidget);
    expect(find.text('打开 PDF 或工程后，会显示在这里，方便下次继续。'), findsOneWidget);
    expect(find.text('乐谱与修改只保存在本机 · 支持离线使用'), findsOneWidget);
    // On wide windows the log entry is labeled; the settings entry is an icon.
    expect(find.text('运行日志'), findsOneWidget);
    expect(find.byTooltip('外观与语言'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('library home localizes its refreshed copy to English', (
    tester,
  ) async {
    useDesktopWindow(tester);
    final store = MemorySettingsStore();
    final localized = ProviderContainer.test(
      overrides: [
        libraryProvider.overrideWithValue(_Library()),
        appSettingsProvider.overrideWith(
          () => AppSettingsController(
            initial: const AppSettings(
              themeMode: ThemeMode.light,
              locale: AppLocale.en,
            ),
            store: store,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: localized, child: const DuoScore()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Local offline sheet music studio'), findsOneWidget);
    expect(find.text('Open a score'), findsOneWidget);
    expect(find.text('Open PDF or project'), findsOneWidget);
    expect(find.text('Pick up where you left off'), findsOneWidget);
    expect(find.text('No recently opened scores'), findsOneWidget);
    expect(
      find.text(
        'Scores you open will appear here so you can continue next time.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Scores and edits stay on this device · Works offline'),
      findsOneWidget,
    );
    expect(find.text('Logs'), findsOneWidget);
    expect(find.byTooltip('Appearance & language'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'recent scores render as tappable rows and reopen the workspace',
    (tester) async {
      useDesktopWindow(tester);
      final library = _Library(
        entries: [
          (id: 'abcdef123456', name: '练习曲.pdf', opened: 1700000000000000),
          (id: '123456abcdef', name: '奏鸣曲.pdf', opened: 1700003600000000),
        ],
      );
      final container = ProviderContainer.test(
        overrides: [
          libraryProvider.overrideWithValue(library),
          rasterProvider.overrideWith((ref, path) => _Images()),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DuoScore(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('练习曲.pdf'), findsOneWidget);
      expect(find.text('奏鸣曲.pdf'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('暂无最近打开的乐谱'), findsNothing);
      await tester.tap(find.text('练习曲.pdf'));
      await tester.pumpAndSettle();
      expect(library.opened, ['abcdef123456']);
      expect(find.byType(PageViewport), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reader chrome keeps tools reachable across window sizes', (
    tester,
  ) async {
    useDesktopWindow(tester);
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
    await tester.tap(find.text('打开 PDF 或工程'));
    await tester.pumpAndSettle();
    expect(find.byType(PageViewport), findsOneWidget);
    // Tool groups remain reachable through their tooltips and keep page navigation working.
    expect(find.byTooltip('缩小'), findsOneWidget);
    expect(find.byTooltip('放大'), findsOneWidget);
    expect(find.byTooltip('适宽'), findsOneWidget);
    expect(find.byTooltip('上一页'), findsOneWidget);
    expect(find.byTooltip('下一页'), findsOneWidget);
    expect(find.byTooltip('运行日志'), findsOneWidget);
    expect(find.byTooltip('外观与语言'), findsOneWidget);
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byTooltip('上一页'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    // Light and dark chrome both derive from the shared palette extension.
    for (final brightness in Brightness.values) {
      final theme = buildAppTheme(brightness);
      expect(theme.brightness, brightness);
      expect(theme.extension<AppPalette>(), isNotNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [
      const Size(1280, 720),
      const Size(570, 440),
      const Size(320, 260),
      const Size(200, 100),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
