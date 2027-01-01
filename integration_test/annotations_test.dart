import 'dart:io';
import 'dart:ui' as ui;
import 'dart:convert';

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/music_store.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/annotation_model.dart';
import 'package:duoscore/ui/features/editor/painters/mark_painter.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/rightbar.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/support/annotation_fixture.dart';

class CountedRaster implements RasterSource {
  CountedRaster(String path) : inner = PdfRasterCache(path);
  final PdfRasterCache inner;
  final counts = <int, int>{};
  @override
  Future<ui.Image?> render(int index, int width) {
    counts[index] = (counts[index] ?? 0) + 1;
    return inner.render(index, width);
  }

  @override
  Future<void> close() => inner.close();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'P4 Windows overlays, filters, navigation, isolated projections and disposal',
    (t) async {
      await pdfrxFlutterInitialize();
      const root = String.fromEnvironment('PROJECT_ROOT');
      const report = String.fromEnvironment(
        'REPORT_DIR',
        defaultValue: 'P4/ui',
      );
      final dir = Directory('$root/artifacts/verification/$report')
        ..createSync(recursive: true);
      final frames = Directory('${dir.path}/frames')..createSync();
      final work = dir.createTempSync('run');
      final db = WorkspaceDatabase.file(File('${work.path}/workspace.sqlite'));
      final library = LocalLibrary(db, work, inspectPdf);
      final store = RecognitionStore(db);
      final queue = RecognitionQueue(
        store,
        work,
        (_, _) => throw StateError('engine should not run'),
      );
      final a = await library.importPdf('$root/test/fixtures/p0/B-1.pdf');
      final b = await library.importPdf(
        '$root/test/fixtures/p0/mixed-book.pdf',
      );
      final raw = reference(root, 'B-1');
      await seed(store, a, [raw]);
      final pages = [for (int i = 1; i <= 3; i++) reference(root, 'H$i-1')];
      for (final page in pages) {
        page.first['step'] = 'C';
        page.first['octave'] = 1;
        page.first['pitch'] = 'C1';
      }
      await seed(store, b, pages);
      final sources = <String, CountedRaster>{};
      final container = ProviderContainer(
        overrides: [
          libraryProvider.overrideWithValue(library),
          queueProvider.overrideWithValue(queue),
          rasterProvider.overrideWith((ref, path) {
            final source = CountedRaster(path);
            sources[path] = source;
            ref.onDispose(source.close);
            return source;
          }),
        ],
      );
      final dao = container.read(annotationStoreProvider);
      final vm = container.read(readerProvider.notifier);
      final frame = GlobalKey();
      var seq = 0;
      Future<void> capture() async {
        await t.pump(const Duration(milliseconds: 90));
        final boundary =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('${frames.path}/${(seq++).toString().padLeft(3, '0')}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      }

      addTearDown(() async {
        container.dispose();
        await queue.close();
        await db.close();
      });
      await t.pumpWidget(
        RepaintBoundary(
          key: frame,
          child: UncontrolledProviderScope(
            container: container,
            child: const DuoScore(),
          ),
        ),
      );
      MarkPainter layer() =>
          t.widget<CustomPaint>(find.byKey(const Key('marks'))).painter!
              as MarkPainter;
      ViewportController view() =>
          t.widget<PageViewport>(find.byType(PageViewport)).controller;
      Future<void> ready(bool Function() condition) async {
        for (var i = 0; i < 100; i++) {
          await t.pump(const Duration(milliseconds: 40));
          if (condition()) return;
        }
        fail(
          'UI state timeout. marks=${layer().marks.length}, listeners=${dao.listeners}, selected=${layer().selected}, problem=${layer().problem}',
        );
      }

      await vm.reopen(a.id);
      await t.pumpAndSettle();
      await ready(() => layer().marks.length == raw.length);
      expect(dao.listeners, 1);
      await capture();
      final marks = layer().marks;
      final rows = await store.heads(a.id, 1, 'seed');
      final anchors = <Map<String, dynamic>>[];
      final mouse = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
      await mouse.addPointer();
      final c = view();
      Offset screen(Pt p) {
        final q = c.view.forward(p);
        return t.getTopLeft(find.byType(PageViewport)) + Offset(q.x, q.y);
      }

      for (final tag in ['single', 'chord', 'cross']) {
        final cases = rows
            .where((r) => r['tag'] == tag)
            .take(tag == 'cross' ? 8 : 12);
        for (final row in cases) {
          final m = marks.singleWhere((m) => m.id == row['uid']);
          final p = Pt(row['x'], row['y']);
          c.scale(3);
          c.pan(
            Pt(c.size.width / 2, c.size.height / 2 - 50) - c.view.forward(p),
          );
          await t.pump();
          for (final point in [p, m.center]) {
            await mouse.moveTo(screen(point));
            await t.pump();
            expect(layer().hover, m.id, reason: '$tag $point');
            if (anchors.length % 4 == 0) await capture();
          }
          anchors.add({
            'id': m.id,
            'tag': tag,
            'staff': m.staff,
            'head': [p.x, p.y],
            'digit': [m.center.x, m.center.y],
          });
        }
      }
      expect(anchors, hasLength(32));
      File('${dir.path}/anchors.json').writeAsStringSync(jsonEncode(anchors));
      debugPrint('32 anchors x 2 verified');
      await mouse.removePointer();
      c.fit(FitMode.page);
      await t.pumpAndSettle();
      Future<void> menu(String tooltip, String value) async {
        await t.tap(find.byTooltip(tooltip));
        await t.pumpAndSettle();
        await t.tap(find.text(value).last);
        await t.pumpAndSettle();
        await capture();
      }

      await menu('筛选谱表', '谱表 1');
      expect(
        layer().marks.map((m) => m.id),
        unorderedEquals(
          rows.where((r) => r['staff'] == 1).map((r) => r['uid']),
        ),
      );
      await menu('筛选声部', '声部 2');
      final ids = rows
          .where((r) => r['staff'] == 1 && r['voice'] == 2)
          .map((r) => r['uid'])
          .toSet();
      expect(ids, isNotEmpty);
      expect(layer().marks.map((m) => m.id), unorderedEquals(ids));
      await menu('标注配色', '单色');
      await ready(() => layer().palette == Palette.mono);
      expect(layer().marks.map((m) => m.id), unorderedEquals(ids));
      await menu('标注配色', '演奏手配色');
      await ready(() => layer().palette == Palette.hand);
      expect(layer().marks.every((m) => m.hand == null), isTrue);
      final selected = layer().marks.first;
      await t.tapAt(screen(selected.center));
      await t.pump();
      expect(layer().selected, selected.id);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(layer().selected, layer().marks[1].id);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pump();
      expect(layer().selected, selected.id);
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await capture();
      expect(layer().marks, isEmpty);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await capture();
      expect(layer().selected, selected.id);
      expect(layer().marks.map((m) => m.id), unorderedEquals(ids));
      final hold = await t.startGesture(
        t.getCenter(find.byTooltip('按住对照原谱 (V)')),
      );
      await t.pump();
      expect(layer().marks, isEmpty);
      await hold.up();
      await t.pump();
      expect(layer().marks.map((m) => m.id), unorderedEquals(ids));
      debugPrint(
        'filtered ${ids.length}, compare restored selection ${selected.id}',
      );

      await vm.reopen(b.id);
      await t.pumpAndSettle();
      final bIds = (await store.heads(
        b.id,
        1,
        'seed',
      )).map((h) => h['uid']).toSet();
      await ready(
        () => layer().marks.length == bIds.length && dao.listeners == 1,
      );
      expect(layer().marks.map((m) => m.id), unorderedEquals(bIds));
      final before = dao.projections;
      await dao.setPalette(a.id, Palette.mono);
      await t.pumpAndSettle();
      await capture();
      expect(layer().palette, Palette.staff);
      expect(layer().marks.map((m) => m.id), unorderedEquals(bIds));
      expect(dao.projections, before);
      final music = MusicStore(db);
      final issues = await dao.issues(b.id).first;
      expect(issues, hasLength(3));
      for (final page in [1, 2, 1, 2, 3]) {
        if (page == 1 && layer().problem != null) {
          await t.tap(find.byTooltip('上一处疑点 (Shift+F3)'));
        } else {
          await t.sendKeyEvent(LogicalKeyboardKey.f3);
        }
        final issue = issues[page - 1];
        await ready(
          () =>
              layer().selected == issue.uid &&
              layer().problem == issue.position,
        );
        expect(
          view().view
              .forward(issue.position)
              .distanceTo(Pt(view().size.width / 2, view().size.height / 2)),
          lessThan(.1),
        );
        expect(find.textContaining(issue.problem.label), findsOneWidget);
        expect(
          layer().marks.map((m) => m.id),
          unorderedEquals(
            (await store.heads(b.id, page, 'seed')).map((r) => r['uid']),
          ),
        );
        await capture();
      }
      // “Review selected” now opens the right bar's pitch-review tab; the
      // former modal dialog is gone and notehead details render inline.
      await t.tap(find.text('校对所选'));
      await t.pumpAndSettle();
      await ready(
        () => find.textContaining(issues.last.uid).evaluate().isNotEmpty,
      );
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(RightBar), findsOneWidget);
      expect(find.text('调整唱名或音高'), findsOneWidget);
      expect(find.text('符头详情'), findsOneWidget);
      await capture();
      // Collapse the right bar again so the remaining checks use the wider canvas.
      await t.tap(find.byTooltip('收起简谱栏'));
      await t.pumpAndSettle();
      expect(find.byType(RightBar), findsNothing);
      final renders = Map.of(sources[b.source]!.counts);
      for (final (i, issue) in issues.reversed.indexed) {
        final page = await music.open(issue.key);
        final correct = reference(root, 'H${issue.key.page}-1').first['pitch'];
        await music.save(page, MusicEdit.pitch(issue.uid, correct));
        await ready(() => find.text('疑点 ${2 - i}').evaluate().isNotEmpty);
        await capture();
        if (i == 0) {
          expect(sources[b.source]!.counts, renders);
          debugPrint(
            'raster calls before=$renders after=${sources[b.source]!.counts}',
          );
        }
      }
      expect((await dao.issues(b.id).first), isEmpty);
      for (final tip in ['上一处疑点 (Shift+F3)', '下一处疑点 (F3)']) {
        expect(
          t
              .widget<IconButton>(
                find.byWidgetPredicate(
                  (w) => w is IconButton && w.tooltip == tip,
                ),
              )
              .onPressed,
          isNull,
        );
      }
      vm.home();
      await t.pumpAndSettle();
      await ready(() => dao.listeners == 0);
      debugPrint(
        'issues 3 -> 2 -> 1 -> 0, listeners ${dao.listeners}, projections ${dao.projections}, frames $seq',
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
