import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/ui/features/editor/painters/mark_painter.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';

import '../test/support/annotation_fixture.dart';

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

/// Sample actual composited pixels, not the expected location from the model.
Future<(Pt, Pt)> centroids(
  RenderRepaintBoundary boundary,
  Offset center,
  double dpr,
) async {
  final rect = Rect.fromCenter(center: center, width: 64, height: 64);
  final image = await (boundary.debugLayer! as OffsetLayer).toImage(
    rect,
    pixelRatio: dpr,
  );
  final bytes = (await image.toByteData())!;
  var red = const Pt(0, 0), blue = red;
  int n = 0, m = 0;
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      final i = (y * image.width + x) * 4;
      final r = bytes.getUint8(i), b = bytes.getUint8(i + 2);
      final pt = Pt((x + .5) / dpr + rect.left, (y + .5) / dpr + rect.top);
      if (r > 180 && b < 80) {
        red += pt;
        n++;
      }
      if (b > 165 && r < 75) {
        blue += pt;
        m++;
      }
    }
  }
  image.dispose();
  expect(n, greaterThan(0), reason: 'missing red original');
  expect(m, greaterThan(0), reason: 'missing blue locator');
  return (red * (1 / n), blue * (1 / m));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Windows PDFium, failure recovery, M2 and Drift restart', (
    t,
  ) async {
    await pdfrxFlutterInitialize();
    const root = String.fromEnvironment('PROJECT_ROOT', defaultValue: '.');
    const reportDir = String.fromEnvironment('REPORT_DIR', defaultValue: 'P1');
    final report = Directory('$root/artifacts/verification/$reportDir');
    report.createSync(recursive: true);
    final folder = await Directory.systemTemp.createTemp('双谱 阅读器 ');
    final dbFile = File('${folder.path}/workspace.sqlite');
    var db = WorkspaceDatabase.file(dbFile);
    final repo = LocalLibrary(db, folder, inspectPdf);
    const annotations = bool.fromEnvironment('CHECK_MARKS');
    final queue = RecognitionQueue(
      RecognitionStore(db),
      folder,
      (_, _) => throw UnsupportedError('M2'),
    );
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(repo),
        if (annotations) queueProvider.overrideWithValue(queue),
      ],
    );
    bool disposed = false;
    addTearDown(() async {
      t.view.resetDevicePixelRatio();
      if (!disposed) container.dispose();
      await queue.close();
      await db.close();
      await folder.delete(recursive: true);
    });
    final recording = GlobalKey();
    final frames = Directory('${report.path}/frames')..createSync();
    var sequence = 0;
    await t.pumpWidget(
      RepaintBoundary(
        key: recording,
        child: UncontrolledProviderScope(
          container: container,
          child: const DuoScore(),
        ),
      ),
    );
    // Record just this test window. Do not capture the user's desktop.
    Future<void> capture() async {
      await t.pump(const Duration(milliseconds: 100));
      final layer =
          recording.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await layer.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final name = (sequence++).toString().padLeft(3, '0');
      await File('${frames.path}/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    }

    final model = container.read(readerProvider.notifier);
    Future<void> open(String path) async {
      final pending = model.open('$root/test/fixtures/$path');
      await capture();
      await pending;
      await t.pumpAndSettle();
      for (int frame = 0; frame < 7; frame++) {
        await capture();
      }
    }

    await open('p0/A2-1.pdf');
    ReaderState state() => container.read(readerProvider);
    expect(state().error, isNull);
    final first = state().score!;
    expect(first.pages.length, 1);
    for (final (path, msg) in [('损坏', '损坏'), ('加密', '密码'), ('无效', '找不到')]) {
      await open('p1/$path.pdf');
      expect(state().error, contains(msg));
      expect(state().score, first);
      expect(find.textContaining(msg), findsOneWidget);
      debugPrint('P1.3 $path ${state().error}');
    }
    await open('p1/混合 旋转.pdf');
    expect(state().error, isNull);
    final score = state().score!;
    expect(score.pages.map((p) => p.rotation), [0, 90, 180, 270]);
    expect(score.pages.first.crop, (
      left: 30.0,
      bottom: 40.0,
      right: 630.0,
      top: 840.0,
    ));
    expect(score.pages.first.media, (
      left: 0.0,
      bottom: 0.0,
      right: 660.0,
      top: 880.0,
    ));
    expect(await Directory('${folder.path}/sources').list().length, 2);
    final c = t.widget<PageViewport>(find.byType(PageViewport)).controller;
    final preview = find.byKey(const Key('preview'));
    if (annotations) {
      await seed(queue.store, score, [
        for (final g in score.pages)
          [for (final (i, p) in g.markers.indexed) fixtureHead(i + 1, p)],
      ]);
      await t.pumpAndSettle();
    }
    final hover = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
    if (annotations) await hover.addPointer();
    c.toggle();
    final rows = ['dpr,zoom,rotation,point,roundtrip_pt,centers_px,hit_px'];
    double worst = 0, delta = 0, pointer = 0;
    debugPrint('Native display DPR ${t.view.devicePixelRatio}');
    for (final dpr in [1.0, 1.5, 2.0]) {
      t.view.resetDevicePixelRatio();
      if (t.view.devicePixelRatio != dpr) t.view.devicePixelRatio = dpr;
      await t.pumpAndSettle();
      for (final zoom in [.5, 1.0, 2.0, 5.0]) {
        const buttons = annotations && !bool.fromEnvironment('KEYBOARD_MATRIX');
        if (buttons) {
          for (int back = score.pages.indexOf(c.geometry); back > 0; back--) {
            await t.tap(find.byTooltip('上一页'));
            await t.pumpAndSettle();
          }
        } else {
          await t.sendKeyEvent(LogicalKeyboardKey.home);
        }
        await t.pumpAndSettle();
        for (final (i, g) in score.pages.indexed) {
          if (i > 0) {
            if (buttons) {
              await t.tap(find.byTooltip('下一页'));
            } else {
              await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
            }
          }
          c.scale(zoom);
          await t.pumpAndSettle();
          expect(
            c.geometry,
            g,
            reason:
                'dpr=$dpr zoom=$zoom page=$i rotation=${c.geometry.rotation}',
          );
          final expectedWidth = min(
            min((g.width * zoom * dpr).ceil(), 4096),
            sqrt(12000000 * g.width / g.height).floor(),
          );
          final raw = find.descendant(
            of: preview,
            matching: find.byType(RawImage),
          );
          for (int attempt = 0; attempt < 150; attempt++) {
            if (raw.evaluate().isNotEmpty &&
                t.widget<RawImage>(raw).image!.width == expectedWidth) {
              break;
            }
            await t.pump(const Duration(milliseconds: 30));
          }
          final raster = t.widget<RawImage>(raw).image!;
          expect(raster.width, expectedWidth);
          final image = g.raster(raster.width, raster.height);
          for (final (j, p) in g.markers.indexed) {
            final target = Pt(100.0 + 2 * j, 100.0 + 4 * j);
            c.hit = null;
            c.pan(target - c.view.forward(p));
            await t.pump();
            final boundary = t.renderObject<RenderRepaintBoundary>(preview);
            final (red, blue) = await centroids(
              boundary,
              Offset(target.x, target.y),
              dpr,
            );
            final diff = red.distanceTo(blue);
            final pos = boundary.localToGlobal(Offset(red.x, red.y));
            if (annotations) {
              MarkPainter layer() =>
                  t.widget<CustomPaint>(find.byKey(const Key('marks'))).painter!
                      as MarkPainter;
              expect(layer().marks, hasLength(5));
              final mark = layer().marks.singleWhere((m) => m.anchor == p);
              await hover.moveTo(pos);
              await t.pump();
              expect(layer().hover, mark.id);
              if (j == 4 && i == 0) await capture();
            }
            if (!annotations) {
              final mouse = await t.startGesture(
                pos,
                kind: ui.PointerDeviceKind.mouse,
              );
              await mouse.up();
              await t.pump();
            }
            final miss =
                (annotations ? c.view.inverse(red) : c.hit!).distanceTo(p) *
                zoom;
            final error = [
              g.fromPdf(g.toPdf(p)),
              image.inverse(image.forward(p)),
              c.view.inverse(c.view.forward(p)),
            ].map(p.distanceTo).reduce(max);
            rows.add('$dpr,$zoom,${g.rotation},$j,$error,$diff,$miss');
            delta = max(delta, diff);
            worst = max(worst, error);
            pointer = max(pointer, miss);
          }
        }
        debugPrint(
          'M2 $dpr × $zoom, worst=$worst centers=$delta pointer=$pointer',
        );
        await File('${report.path}/M2.csv').writeAsString(rows.join('\n'));
      }
    }
    if (annotations) await hover.removePointer();
    expect(rows.length, 241);
    expect(worst, lessThanOrEqualTo(.1));
    expect(delta, lessThanOrEqualTo(1));
    expect(pointer, lessThanOrEqualTo(1));
    model.home();
    await t.pumpAndSettle();
    debugPrint("Closing workspace");
    await t.pumpWidget(const SizedBox.shrink());
    container.dispose();
    disposed = true;
    await db.close().timeout(const Duration(seconds: 10));
    debugPrint("Reopening workspace");
    await dbFile.copy('${report.path}/workspace_v${db.schemaVersion}.sqlite');
    db = WorkspaceDatabase.file(dbFile);
    final resumed = LocalLibrary(db, folder, inspectPdf);
    expect((await resumed.recent().first).map((p) => p.id), [
      score.id,
      first.id,
    ]);
    final result = await resumed.reopen(score.id);
    expect(result.digest, score.digest);
    expect(result.pages.map((g) => g.rotation), [0, 90, 180, 270]);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
