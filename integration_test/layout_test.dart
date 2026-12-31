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
import 'package:duoscore/ui/features/editor/annotation_model.dart';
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
  testWidgets(
    'P5 Windows: PDFium fallback, protected chord scope, navigate every conflict and recover',
    (t) async {
      await pdfrxFlutterInitialize();
      const root = String.fromEnvironment('PROJECT_ROOT');
      const out = String.fromEnvironment(
        'REPORT_DIR',
        defaultValue: 'P5/window',
      );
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
        await t.pump(const Duration(milliseconds: 200));
        final layer =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await layer.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('${dir.path}/$name.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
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
      final dao = container.read(annotationStoreProvider);
      await until(() => layer().marks.length == 216);
      final target = layer().marks.firstWhere(
        (m) => m.staff == 8 && m.ordinal == 2,
      );
      void focus(Pt p) {
        c.scale(2.5);
        c.pan(Pt(c.size.width / 2, c.size.height / 2) - c.view.forward(p));
      }

      Future<void> open() async {
        await t.tap(find.text('排版'));
        await until(() => find.text('应用排版').evaluate().isNotEmpty);
        await t.pumpAndSettle();
      }

      Future<void> apply() async {
        await t.tap(find.text('应用排版'));
        await until(() => find.text('应用排版').evaluate().isEmpty);
        await t.pumpAndSettle();
      }

      focus(const Pt(320, 110));
      await t.pumpAndSettle();
      await shot('before');
      await open();
      await shot('settings');
      await apply();
      await until(() => layer().marks.every((m) => m.side != null));
      expect(await db.select(db.pageMasks).get(), hasLength(1));
      await shot('after');
      final now = layer().marks.singleWhere((m) => m.id == target.id);
      focus(now.center);
      await t.pumpAndSettle();
      final pos = c.view.forward(now.center);
      await t.tapAt(
        t.getTopLeft(find.byType(PageViewport)) + Offset(pos.x, pos.y),
      );
      await t.pump();
      expect(layer().selected, target.id);
      await open();
      expect(find.text('所在小节'), findsOneWidget);
      await t.enterText(find.byType(EditableText).first, '24');
      for (final box in find.byType(Checkbox).evaluate().toList()) {
        await t.tap(find.byWidget(box.widget));
      }
      await t.pumpAndSettle();
      await shot('forced');
      await apply();
      await until(() => layer().marks.length == 213);
      final problems = await dao.issues(score.id).first;
      expect(problems, hasLength(3));
      for (final issue in problems) {
        await t.tap(find.byTooltip('下一处疑点 (F3)'));
        await t.pumpAndSettle();
        expect(layer().problem, issue.position);
        expect(layer().selected, issue.uid);
        expect(find.textContaining(issue.problem.label), findsOneWidget);
      }
      await shot('pending');
      await t.tap(find.text('疑点 3/3'));
      await t.pumpAndSettle();
      await t.tap(find.text('只看排版冲突 · 3'));
      await t.pumpAndSettle();
      await shot('conflicts');
      await t.tap(find.byType(ListTile).first);
      await t.pumpAndSettle();
      expect(layer().problem, problems.first.position);
      expect(layer().selected, problems.first.uid);
      expect(find.text('调整排版'), findsOneWidget);
      await open();
      expect(
        t.widget<EditableText>(find.byType(EditableText).first).controller.text,
        '24.0',
      );
      await t.enterText(find.byType(EditableText).first, '');
      await apply();
      await until(() => layer().marks.length == 216);
      expect(await dao.issues(score.id).first, isEmpty);
      await shot('restored');
      debugPrint(
        'P5 page 216, forced group 3/3 pending and navigable, recovered 216',
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
