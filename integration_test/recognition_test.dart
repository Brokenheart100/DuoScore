import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/ui/features/editor/annotation_model.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/editor/rightbar.dart';
import 'package:duoscore/ui/features/editor/viewport.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:duoscore/ui/features/recognition/recognition_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'real Windows reading, background recognition and symbol inspection',
    (t) async {
      await pdfrxFlutterInitialize();
      const root = String.fromEnvironment('PROJECT_ROOT');
      const report = String.fromEnvironment('REPORT_DIR', defaultValue: 'P3');
      final dir = Directory('$root/artifacts/verification/$report');
      await dir.create(recursive: true);
      final work = await dir.createTemp('window ');
      final db = WorkspaceDatabase.file(File('${work.path}/workspace.sqlite'));
      final library = LocalLibrary(db, work, inspectPdf);
      final store = RecognitionStore(db);
      var launches = 0;
      final queue = RecognitionQueue(
        store,
        work,
        (paths, folder) => Audiveris(
          paths,
          Directory(
            '${File(Platform.resolvedExecutable).parent.path}/data/flutter_assets/assets/omr',
          ),
          folder,
          onStart: (_, _) => launches++,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          libraryProvider.overrideWithValue(library),
          queueProvider.overrideWithValue(queue),
        ],
      );
      final frame = GlobalKey();
      Future<void> capture(String name) async {
        await t.pump(const Duration(milliseconds: 250));
        final layer =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await layer.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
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
      await container
          .read(readerProvider.notifier)
          .open('$root/test/fixtures/p0/mixed-book.pdf');
      await t.pumpAndSettle();
      final score = container.read(readerProvider).score!;
      await t.tap(find.text('识别乐谱'));
      await t.pumpAndSettle();
      await container.read(enginePathsProvider.future);
      await container.read(settingsProvider(score.id).future);
      await t.pumpAndSettle();
      await capture('panel');
      await t.tap(find.text('开始识别'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump();
      expect(queue.current?.workspace, score.id);
      await t.tap(find.byTooltip('收起识别面板'));
      await t.pump(const Duration(milliseconds: 250));
      await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await t.pump(const Duration(milliseconds: 250));
      await t.tap(find.byTooltip('放大'));
      await t.pump(const Duration(milliseconds: 300));
      final c = t.widget<PageViewport>(find.byType(PageViewport)).controller;
      expect(find.text('2 / 3'), findsOneWidget);
      expect(c.mode, FitMode.manual);
      expect(queue.current, isNotNull);
      await capture('reading');
      // The top-bar progress label now carries the percentage (e.g. 识别中 40%).
      await t.tap(find.textContaining('识别中'));
      await t.pump(const Duration(milliseconds: 300));
      // The reopened panel shows the overall percentage as its primary readout.
      expect(find.byKey(const Key('recognition-percent')), findsOneWidget);
      final percent = t
          .widget<Text>(find.byKey(const Key('recognition-percent')))
          .data!;
      expect(RegExp(r'^\d{1,3}%$').hasMatch(percent), isTrue, reason: percent);
      await t.sendKeyEvent(LogicalKeyboardKey.home);
      await t.pump(const Duration(milliseconds: 300));
      await capture('progress');
      for (int i = 0; i < 700 && queue.current != null; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.pumpAndSettle();
      final rows = await store.statuses(score.id).first;
      debugPrint(
        'result ${rows.map((r) => [r.number, r.state, r.selected, r.failure])}',
      );
      final page = rows.single;
      expect(page.number, 1);
      expect(page.selected, 'Bravura');
      final notes = await store.heads(score.id, 1, page.active!);
      expect(notes.length, 102);
      expect(await db.select(db.pageMasks).get(), hasLength(1));
      final auto = await container
          .read(annotationStoreProvider)
          .watch(score.id, 1)
          .first;
      expect(auto.marks, hasLength(102));
      expect(
        auto.marks.every((m) => m.side != null && m.conflict == null),
        isTrue,
      );
      final note = notes[notes.length ~/ 2];
      await t.pumpAndSettle();
      c.scale(1.75);
      final point = Pt(note['x'], note['y']);
      c.pan(Pt(c.size.width / 2, c.size.height / 2) - c.view.forward(point));
      await t.pumpAndSettle();
      await capture('heads');
      final pos = t.getCenter(find.byType(PageViewport));
      await t.tapAt(pos);
      await t.pumpAndSettle();
      // Tapping a notehead box with the overlay active no longer opens a
      // modal details dialog: the right bar switches to its pitch-review tab
      // and shows the notehead details inline, focused on that note.
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(RightBar), findsOneWidget);
      expect(find.byType(RecognitionPanel), findsNothing);
      await capture('details');
      expect(find.textContaining(note['uid']), findsOneWidget);
      expect(find.text('符头详情'), findsOneWidget);
      expect(find.textContaining('Bravura'), findsWidgets);
      final calls = launches;
      for (int i = 0; i < 40 && find.text('调整唱名或音高').evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining(note['uid']), findsOneWidget);
      await capture('music');
      await t.tap(find.text('调整唱名或音高'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('唱名方式')));
      await t.pumpAndSettle();
      await t.tap(find.text('自定义调').last);
      await t.pumpAndSettle();
      expect(
        t
            .widgetList<EditableText>(find.byType(EditableText))
            .map((w) => w.controller.text),
        contains('G4'),
      );
      await capture('edit');
      await t.tap(find.text('应用修改'));
      await t.pumpAndSettle();
      for (
        int i = 0;
        i < 60 && find.textContaining('1 = G4').evaluate().isEmpty;
        i++
      ) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('1 = G4'), findsOneWidget);
      expect(launches, calls);
      debugPrint(
        'P3 changed naming to G4, Audiveris calls $calls -> $launches',
      );
      await capture('custom');
      // Collapse the right bar, then restore it from the single top-bar
      // button: the review tab stays active and shows the persisted edit.
      await t.tap(find.byTooltip('收起简谱栏'));
      await t.pumpAndSettle();
      expect(find.byType(RightBar), findsNothing);
      await t.tap(find.byTooltip('展开简谱栏'));
      await t.pumpAndSettle();
      for (int i = 0; i < 40 && find.text('调整唱名或音高').evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('调整唱名或音高'), findsOneWidget);
      expect(find.textContaining('1 = G4'), findsOneWidget);
      expect(launches, calls);
      debugPrint('symbol ${note["uid"]} at ${note["x"]} ${note["y"]}');
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
