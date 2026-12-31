import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/translations.g.dart';
import '../ui/features/editor/reader_model.dart';
import '../ui/features/editor/reader.dart';
import '../ui/features/library.dart';
import '../ui/style.dart';
import 'app_settings.dart';
import 'providers.dart';

class DuoScore extends ConsumerStatefulWidget {
  const DuoScore({super.key, this.initialPath, this.onClose});
  final String? initialPath;
  final Future<void> Function()? onClose;
  @override
  ConsumerState<DuoScore> createState() => _DuoScoreState();
}

class _DuoScoreState extends ConsumerState<DuoScore> {
  final navigator = GlobalKey<NavigatorState>();
  Future<void> open(String path, {String entry = 'picker'}) => ref
      .read(readerProvider.notifier)
      .open(
        path,
        entry: entry,
        choose: (local, revision) async {
          final log = ref.read(logProvider);
          final keepLocal = await showDialog<bool>(
            context: navigator.currentState!.overlay!.context,
            builder: (ctx) {
              final t = ctx.t;
              return AlertDialog(
                title: Text(t.app.unarchivedTitle),
                content: Text(
                  t.app.unarchivedBody(
                    name: local.name,
                    localRevision: local.revision,
                    archiveRevision: revision,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(t.common.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(t.app.openCopy),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(t.app.keepLocal),
                  ),
                ],
              );
            },
          );
          log.info(
            'library.open_conflict',
            switch (keepLocal) {
              null => '已取消打开存在本机修改的工程',
              true => '选择继续本机版本',
              false => '选择另开工程副本',
            },
            data: {
              'workspace': local.workspaceId,
              'name': local.name,
              'local_revision': local.revision,
              'archive_revision': revision,
              'decision': switch (keepLocal) {
                null => 'cancel',
                true => 'keep_local',
                false => 'open_copy',
              },
            },
          );
          return keepLocal;
        },
      );
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await widget.onClose?.call();
        return AppExitResponse.exit;
      },
    );
    if (widget.initialPath case final path?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) open(path, entry: 'cli');
      });
    }
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    if (ref.read(readerProvider).busy) return;
    final log = ref.read(logProvider);
    String? path;
    try {
      path = await ref.read(pickerProvider)();
    } catch (e, st) {
      log.error(
        'app.file_picker_failed',
        '无法打开文件选择器',
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        ref.read(readerProvider.notifier).report(t.app.pickerFailed);
      }
      return;
    }
    if (path != null && mounted) await open(path);
  }

  @override
  Widget build(BuildContext context) {
    return TranslationProvider(
      child: Builder(
        builder: (context) {
          final state = ref.watch(readerProvider);
          final vm = ref.read(readerProvider.notifier);
          final score = state.score;
          final settings = ref.watch(appSettingsProvider);
          return MaterialApp(
            navigatorKey: navigator,
            title: 'DuoScore',
            debugShowCheckedModeBanner: false,
            locale: settings.locale.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildAppTheme(Brightness.light),
            darkTheme: buildAppTheme(Brightness.dark),
            themeMode: settings.themeMode,
            home: Builder(
              builder: (context) {
                final c = context.colors;
                final t = context.t;
                return CallbackShortcuts(
                  bindings: {
                    const SingleActivator(
                      LogicalKeyboardKey.keyO,
                      control: true,
                    ): pick,
                  },
                  child: Focus(
                    autofocus: true,
                    child: Scaffold(
                      body: Stack(
                        children: [
                          Positioned.fill(
                            child: score == null
                                ? LibraryScreen(onOpen: pick)
                                : Reader(
                                    key: ValueKey(score.id),
                                    score: score,
                                    onOpen: pick,
                                    onHome: vm.home,
                                  ),
                          ),
                          if (state.busy)
                            const Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: LinearProgressIndicator(minHeight: 3),
                            ),
                          if (state.error case final message?)
                            Positioned(
                              top: 12,
                              left: 12,
                              right: 12,
                              child: Center(
                                child: Material(
                                  color: c.danger,
                                  borderRadius: BorderRadius.circular(8),
                                  elevation: 4,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(width: 16),
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: c.onDanger,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          message,
                                          style: TextStyle(color: c.onDanger),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: vm.clearError,
                                        tooltip: t.app.closeErrorTip,
                                        icon: Icon(
                                          Icons.close,
                                          color: c.onDanger,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
