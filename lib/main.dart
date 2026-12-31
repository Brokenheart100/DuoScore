import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app/providers.dart';
import 'app/duoscore.dart';
import 'data/database/workspace_database.dart';
import 'data/repositories/local_library.dart';
import 'data/services/pdf_service.dart';
import 'data/database/recognition_store.dart';
import 'data/repositories/recognition_queue.dart';
import 'data/services/audiveris.dart';
import 'ui/features/recognition/recognition_model.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await pdfrxFlutterInitialize();
    final customRoot = Platform.environment['DUOSCORE_DATA_DIR']?.trim();
    final root = customRoot == null || customRoot.isEmpty
        ? await getApplicationSupportDirectory()
        : Directory(customRoot).absolute;
    await root.create(recursive: true);
    final db = WorkspaceDatabase(
      driftDatabase(
        name: 'workspace',
        native: DriftNativeOptions(
          databasePath: () async => p.join(root.path, 'workspace.sqlite'),
        ),
      ),
    );
    final library = LocalLibrary(db, root, inspectPdf);
    final store = RecognitionStore(db);
    await store.recover();
    final assets = Directory(
      p.join(
        p.dirname(Platform.resolvedExecutable),
        'data',
        'flutter_assets',
        'assets',
        'omr',
      ),
    );
    final queue = RecognitionQueue(
      store,
      root,
      (paths, work) => Audiveris(paths, assets, work),
    );
    runApp(
      ProviderScope(
        overrides: [
          libraryProvider.overrideWithValue(library),
          queueProvider.overrideWithValue(queue),
        ],
        child: DuoScore(
          initialPath: args.firstOrNull,
          onClose: () async {
            try {
              await queue.close();
            } finally {
              await db.close();
            }
          },
        ),
      ),
    );
  } catch (e) {
    stderr.writeln(e);
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('启动失败，请检查工作区版本、本机存储权限及 PDFium 安装。')),
        ),
      ),
    );
  }
}
