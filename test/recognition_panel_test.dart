import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:duoscore/ui/features/recognition/recognition_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _box = (left: 10.0, bottom: 20.0, right: 610.0, top: 820.0);

Score _score(String id) => Score(id, '$id.pdf', id, id, [
  const PageGeometry(_box, _box, 0),
  const PageGeometry(_box, _box, 90),
]);

class _Library implements LibraryRepository {
  @override
  Future<Score> importPdf(String path) async => _score(path);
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

class _Engine extends EngineSettings {
  @override
  Future<EnginePaths> build() async =>
      const EnginePaths('unused', 'unused', 'unused');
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
  tearDown(() async => LocaleSettings.setLocale(AppLocale.zh));

  testWidgets(
    'opening the recognition panel keeps its width and does not overflow',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = WorkspaceDatabase(NativeDatabase.memory());
      // Use synchronous IO: testWidgets runs in a FakeAsync zone where awaiting
      // real file IO before the first pump would never complete.
      final work = Directory.systemTemp.createTempSync('duoscore-panel ');
      final store = RecognitionStore(db);
      final queue = RecognitionQueue(
        store,
        work,
        (paths, folder) => _UnusedEngine(),
      );
      addTearDown(() async {
        await queue.close();
        await db.close();
        work.deleteSync(recursive: true);
      });
      final container = ProviderContainer.test(
        overrides: [
          libraryProvider.overrideWithValue(_Library()),
          pickerProvider.overrideWithValue(() async => 'picked.pdf'),
          rasterProvider.overrideWith((ref, path) => _Images()),
          queueProvider.overrideWithValue(queue),
          enginePathsProvider.overrideWith(_Engine.new),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DuoScore(),
        ),
      );
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
      await tester.tap(find.text('打开 PDF 或工程'));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
      expect(find.byType(PageViewport), findsOneWidget);
      // Regression: the recognition entry used to open an unbounded panel and
      // crash with a RenderFlex/ListView constraint error on this tap.
      await tester.tap(find.text('识别乐谱'));
      // Bounded pumps: the panel may show an indeterminate progress bar while
      // configuration loads, which would make pumpAndSettle wait forever.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.byType(RecognitionPanel), findsOneWidget);
      final panel = tester.getSize(find.byType(RecognitionPanel));
      // Panel width is min(322, available*0.72) minus the 1px left border.
      expect(panel.width, closeTo(322.0, 1.5));
      expect(panel.height, greaterThan(0));
      final viewport = tester.getSize(find.byType(PageViewport));
      expect(viewport.width, lessThan(1440));
      expect(viewport.width, greaterThan(0));
      // The panel must also survive compact windows without overflowing.
      for (final size in [
        const Size(1280, 720),
        const Size(900, 600),
        const Size(570, 440),
        const Size(320, 260),
        const Size(200, 100),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: 'size $size');
      }
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.byTooltip('收起识别面板'));
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
      expect(find.byType(RecognitionPanel), findsNothing);
      expect(find.byType(PageViewport), findsOneWidget);
      // Dispose the scope and flush Drift's zero-duration stream-close timer so
      // the test binding does not report a pending timer after teardown.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull);
    },
  );
}
