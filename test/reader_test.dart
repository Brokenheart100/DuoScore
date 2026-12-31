import 'dart:async';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const box = (left: 10.0, bottom: 20.0, right: 610.0, top: 820.0);
Score score(String id) => Score(id, '$id.pdf', id, id, [
  const PageGeometry(box, box, 0),
  const PageGeometry(box, box, 90),
]);

class FakeLibrary implements LibraryRepository {
  final pending = Completer<Score>();
  final revision = <String, StreamController<int>>{};
  @override
  Future<Score> importPdf(String path) async => switch (path) {
    'fail' => throw const LibraryError('无效文件'),
    'slow' => pending.future,
    _ => score(path),
  };
  @override
  Future<Score> reopen(String id) => importPdf(id);
  @override
  Stream<List<Recent>> recent() => Stream.value([]);
  @override
  Stream<int> watchRevision(String id) =>
      (revision[id] ??= StreamController<int>.broadcast()).stream;
}

class FakeImages implements RasterSource {
  FakeImages(this.wait);
  final bool wait;
  int calls = 0;
  final tasks = <Completer<ui.Image?>>[];
  @override
  Future<ui.Image?> render(int index, int width) async {
    calls++;
    if (wait) {
      final task = Completer<ui.Image?>();
      tasks.add(task);
      return task.future;
    }
    return image(index + 10);
  }

  static ui.Image image(int w) {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    final picture = recorder.endRecording();
    final result = picture.toImageSync(w, 5);
    picture.dispose();
    return result;
  }

  @override
  Future<void> close() async {}
}

void main() {
  test('VM: loading, success, failure and obsolete completion', () async {
    final fake = FakeLibrary();
    final container = ProviderContainer.test(
      overrides: [libraryProvider.overrideWithValue(fake)],
    );
    final model = container.read(readerProvider.notifier);
    expect(container.read(readerProvider).score, isNull);
    final late = model.open('slow');
    expect(container.read(readerProvider).busy, isTrue);
    await model.open('new');
    fake.pending.complete(score('slow'));
    await late;
    expect(container.read(readerProvider).score!.id, 'new');
    await model.open('fail');
    final s = container.read(readerProvider);
    expect(s.error, '无效文件');
    expect(s.busy, isFalse);
    expect(s.score!.id, 'new');
  });
  test('rotation uses cropped coordinates, zoom anchored to cursor', () {
    const expected = [Pt(0, 0), Pt(1600, 0), Pt(1200, 1600), Pt(0, 1200)];
    for (final (i, point) in expected.indexed) {
      final g = PageGeometry(box, box, i * 90, unit: 2);
      expect(g.fromPdf(const Pt(10, 820)), point);
      expect(g.toPdf(point), const Pt(10, 820));
    }
    const view = PlaneTransform.view(2, Pt(20, 18)), cursor = Pt(53, 127);
    expect(view.atZoom(5, cursor).inverse(cursor), view.inverse(cursor));
  });
  testWidgets('navigation, responsive sizes, late images & old subscription', (
    tester,
  ) async {
    final fake = FakeLibrary(), a = FakeImages(true), b = FakeImages(false);
    int picks = 0;
    final container = ProviderContainer.test(
      overrides: [
        libraryProvider.overrideWithValue(fake),
        pickerProvider.overrideWithValue(() async => ++picks == 1 ? 'A' : null),
        rasterProvider.overrideWith((ref, path) => path == 'A' ? a : b),
      ],
    );
    final model = container.read(readerProvider.notifier);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DuoScore()),
    );
    await tester.pumpAndSettle();
    expect(find.text('打开 PDF 或工程'), findsOneWidget);
    Future<void> pick() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    await pick();
    await tester.pump();
    expect(fake.revision['A']!.hasListener, isTrue);
    await model.open('B');
    await tester.pumpAndSettle();
    expect(fake.revision['A']!.hasListener, isFalse);
    expect(fake.revision['B']!.hasListener, isTrue);
    final initial = b.calls;
    for (final task in a.tasks) {
      task.complete(FakeImages.image(77));
    }
    fake.revision['A']!.add(99);
    await tester.pumpAndSettle();
    expect(b.calls, initial);
    expect(
      tester
          .widgetList<RawImage>(find.byType(RawImage))
          .map((r) => r.image!.width),
      isNot(contains(77)),
    );
    expect(find.text('B.pdf'), findsOneWidget);
    await pick();
    expect(picks, 2);
    expect(find.text('B.pdf'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byTooltip('适宽'));
    await tester.pumpAndSettle();
    final c = tester.widget<PageViewport>(find.byType(PageViewport)).controller;
    expect(c.mode, FitMode.width);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    final before = c.view.origin;
    await tester.drag(find.byType(PageViewport), const Offset(-32, -60));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(c.view.origin, isNot(before));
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
    model.home();
    await tester.pumpAndSettle();
    expect(fake.revision['B']!.hasListener, isFalse);
    debugPrint(
      'M6 A renders=${a.calls}, B before/after obsolete A=$initial/$initial, active=1/1/0',
    );
  });
}
