import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app/app_settings.dart';
import 'app/duoscore.dart';
import 'app/logging.dart';
import 'app/providers.dart';
import 'data/database/recognition_store.dart';
import 'data/database/workspace_database.dart';
import 'data/repositories/local_library.dart';
import 'data/repositories/recognition_queue.dart';
import 'data/services/app_log.dart';
import 'data/services/audiveris.dart';
import 'data/services/pdf_service.dart';
import 'i18n/translations.g.dart';
import 'ui/features/recognition/recognition_model.dart';
import 'ui/style.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLog? logger;
  try {
    final customRoot = Platform.environment['DUOSCORE_DATA_DIR']?.trim();
    final root = customRoot == null || customRoot.isEmpty
        ? await getApplicationSupportDirectory()
        : Directory(customRoot).absolute;
    await root.create(recursive: true);
    final log = logger = AppLog.open(
      directory: Directory(p.join(root.path, 'logs')),
      console: !kReleaseMode,
    );
    installErrorHooks(log);
    log.info(
      'app.starting',
      '正在启动 DuoScore',
      data: {
        'data_dir': root.path,
        'log_dir': log.logDirectory,
        'pid': pid,
        'os': Platform.operatingSystemVersion,
        'initial_path': args.firstOrNull,
      },
    );
    final settingsStore = PrefsSettingsStore();
    final initialSettings = await loadAppSettings(settingsStore);
    await LocaleSettings.setLocale(initialSettings.locale);
    log.info(
      'app.settings_loaded',
      '已加载外观与语言设置',
      data: {
        'theme_mode': initialSettings.themeMode.name,
        'locale': initialSettings.locale.name,
      },
    );
    await pdfrxFlutterInitialize();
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
    final recovered = await store.recover();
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
      log: log,
    );
    log.info(
      'app.started',
      'DuoScore 已就绪',
      data: {
        'recovered_pages': recovered,
        'bundled_engine': EnginePaths.defaults().bundled,
      },
    );
    runApp(
      ProviderScope(
        observers: [LoggingProviderObserver(log)],
        overrides: [
          libraryProvider.overrideWithValue(library),
          queueProvider.overrideWithValue(queue),
          logProvider.overrideWithValue(log),
          appSettingsProvider.overrideWith(
            () => AppSettingsController(
              initial: initialSettings,
              store: settingsStore,
            ),
          ),
        ],
        child: DuoScore(
          initialPath: args.firstOrNull,
          onClose: () async {
            log.info('app.stopping', '应用正在退出');
            try {
              try {
                await queue.close();
              } finally {
                await db.close();
              }
              log.info('app.stopped', '应用已退出');
            } catch (e, st) {
              log.error(
                'app.stop_failed',
                '应用退出清理失败',
                error: e,
                stackTrace: st,
              );
              rethrow;
            } finally {
              await log.close();
            }
          },
        ),
      ),
    );
  } catch (e, st) {
    if (logger case final log?) {
      log.error('app.start_failed', '应用启动失败', error: e, stackTrace: st);
      await log.close();
    }
    stderr.writeln(e);
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
        ),
        home: Scaffold(body: Center(child: Text(t.app.startupFailed))),
      ),
    );
  }
}
