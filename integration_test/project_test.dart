import 'dart:io';
import 'dart:ui' as ui;

import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/data/database/workspace_database.dart';
import 'package:duoscore/data/repositories/editor.dart';
import 'package:duoscore/data/repositories/local_library.dart';
import 'package:duoscore/data/repositories/recognition_queue.dart';
import 'package:duoscore/data/services/pdf_service.dart';
import 'package:duoscore/data/services/pdf_export.dart';
import 'package:duoscore/data/services/project_package.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/use_cases/edit_marks.dart';
import 'package:duoscore/ui/features/editor/reader_model.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/support/annotation_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('P7 Windows save, preview, cancel, publish, conflict, D and H', (
    t,
  ) async {
    await pdfrxFlutterInitialize();
    const root = String.fromEnvironment('PROJECT_ROOT');
    const out = String.fromEnvironment('REPORT_DIR', defaultValue: 'P7');
    final dir = Directory('$root/artifacts/verification/$out')
      ..createSync(recursive: true);
    final work = dir.createTempSync('run');
    final db = WorkspaceDatabase.file(File('${work.path}/workspace.sqlite'));
    final lib = LocalLibrary(db, work, inspectPdf);
    final store = RecognitionStore(db);
    var engines = 0;
    final queue = RecognitionQueue(store, work, (_, _) {
      engines++;
      throw StateError('engine forbidden');
    });
    final input = File('$root/test/fixtures/p1/混合 旋转.pdf');
    final score = await lib.importPdf(input.path);
    final editor = Editor(db, score.id);
    Future<void> markPages(int start, int end) async {
      final job = 'd$start';
      for (var n = start; n <= end; n++) {
        final g = score.pages[n - 1];
        final k = (workspace: score.id, page: n, job: job);
        final points = [
          ...g.markers,
          Pt(g.width / 2 + 60, g.height / 2 - 18),
          Pt(g.width / 2 + 60, g.height / 2 + 18),
        ];
        final rows = await editor.marks(k);
        expect(rows.length, 7);
        await editor.patch(k, '定位与和弦', {
          for (final (i, m) in rows.indexed)
            m.id: {
              'x': points[i].x,
              'y': points[i].y,
              'size': 14.0,
              'number': i < 5
                  ? 4
                  : i == 5
                  ? 2
                  : 7,
              'alter': i == 6 ? -1 : 0,
              'font': i < 5 ? 'DuoScore' : fonts[n - 1],
              'bold': i == 6,
              'color': i < 5 ? 0xffff0033 : 0xff174bd4,
              'dots': i == 5
                  ? 2
                  : i == 6
                  ? -1
                  : 0,
              if (i >= 5) ...{'group': 'stack', 'ordinal': i - 5},
            },
        });
      }
    }

    List<Map<String, dynamic>> heads() => [
      for (var i = 0; i < 7; i++) fixtureHead(i, Pt(78.0 + 60 * i, 158)),
    ];
    await seed(store, score, [heads(), heads(), heads()], job: 'd1');
    await markPages(1, 3);
    final archive = '${work.path}/D.duoscore';
    final partial = File('${work.path}/partial.pdf');
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(lib),
        queueProvider.overrideWithValue(queue),
        destinationProvider.overrideWithValue(
          (_, ext) async => ext == 'pdf' ? partial.path : archive,
        ),
        pickerProvider.overrideWithValue(() async => archive),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await queue.close();
      await db.close();
    });
    final frame = GlobalKey();
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 400; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (ok()) return;
      }
      fail(
        'timeout ${t.widgetList<Text>(find.byType(Text)).map((e) => e.data).take(50)}',
      );
    }

    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(key);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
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
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    await key(LogicalKeyboardKey.keyS);
    await until(() => find.text('已写入工程文件').evaluate().isNotEmpty);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    await key(LogicalKeyboardKey.keyE);
    await until(() => find.text('返回处理').evaluate().isNotEmpty);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    expect(find.textContaining('第 4 页　未识别 1'), findsOneWidget);
    await t.tap(find.text('返回处理'));
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    expect(partial.existsSync(), false);
    await key(LogicalKeyboardKey.keyE);
    await until(() => find.text('按当前内容继续').evaluate().isNotEmpty);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    await t.tap(find.text('按当前内容继续'));
    await until(() => find.text('导出 PDF').evaluate().isNotEmpty);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    final layer =
        frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await layer.toImage();
    File('${dir.path}/preview.png').writeAsBytesSync(
      (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
          .asUint8List(),
    );
    image.dispose();
    await t.tap(find.text('导出 PDF'));
    await until(partial.existsSync);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    await partial.copy('${dir.path}/partial.pdf');
    expect((await inspectPdf(partial.path)).length, 4);
    final row = await db.byId(score.id).getSingle();
    expect(row.archivedRevision, row.revision);
    await seed(store, score, [heads(), heads(), heads(), heads()], job: 'd4');
    await markPages(4, 4);
    final plan = await ExportPlan.prepare(db, score);
    expect(plan.count, 28);
    final preview = await plan.render(
      Platform.environment['DUOSCORE_PYTHON'] ?? 'python.exe',
    );
    await preview.publish('${dir.path}/D.pdf');
    await preview.close();
    expect(await fileHash(input), score.digest);
    await key(LogicalKeyboardKey.keyO);
    await until(() => find.text('另开工程副本').evaluate().isNotEmpty);
    await t.pump(const Duration(milliseconds: 350));
    await t.tap(find.text('另开工程副本'));
    await until(() => container.read(readerProvider).score?.id != score.id);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    expect((await lib.recent().first).length, 2);
    final h = '${dir.path}/H/H.duoscore';
    await container.read(readerProvider.notifier).open(h);
    await t.pumpAndSettle(
      const Duration(milliseconds: 80),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );
    final restored = container.read(readerProvider).score!;
    expect(restored.name, 'mixed-book.pdf');
    for (var n = 1; n <= 3; n++) {
      final sheet = await editor.store.watch(restored.id, n).first;
      expect(sheet.marks, isNotEmpty);
    }
    expect(engines, 0);
    debugPrint('P7 Windows verified D=28 partial=21 H=3 OMR=0');
    await t.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 4)));
}
