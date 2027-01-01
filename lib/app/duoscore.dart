import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/translations.g.dart';
import '../ui/features/editor/reader_model.dart';
import '../ui/features/editor/reader.dart';
import '../ui/features/leftbar.dart';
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
  bool barCollapsed = false;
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
          final windowWidth = MediaQuery.sizeOf(context).width;
          // Narrow windows force the icon-only rail; only windows wide
          // enough for the expanded rail plus content can toggle it.
          // The rail is 224 wide expanded and 72 collapsed; below 960 there is
          // not enough room for the expanded rail plus a usable reader.
          final forceCollapsed = windowWidth < 960;
          final barCollapsedNow = forceCollapsed || barCollapsed;
          final canToggle = !forceCollapsed;
          // Below 320 logical pixels there is no room for a rail beside the
          // content (and both screens show their resize hint), so hide it.
          final showBar = windowWidth >= AppLeftBar.minWindowWidth;
          final barWidth = showBar
              ? (barCollapsedNow
                    ? AppLeftBar.collapsedWidth
                    : AppLeftBar.expandedWidth)
              : 0.0;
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
            themeAnimationDuration: const Duration(milliseconds: 260),
            themeAnimationCurve: Curves.easeOutCubic,
            home: Builder(
              builder: (context) {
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
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showBar)
                                  AppLeftBar(
                                    collapsed: barCollapsedNow,
                                    onToggle: canToggle
                                        ? () => setState(
                                            () => barCollapsed = !barCollapsed,
                                          )
                                        : null,
                                    onHome: vm.home,
                                    onOpen: pick,
                                    currentName: score?.name,
                                  ),
                                Expanded(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 240),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                    child: score == null
                                        ? LibraryScreen(
                                            key: const ValueKey('library'),
                                            onOpen: pick,
                                          )
                                        : Reader(
                                            key: ValueKey(score.id),
                                            score: score,
                                            onOpen: pick,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (state.busy)
                            Positioned(
                              top: 0,
                              left: barWidth,
                              right: 0,
                              child: const ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(6),
                                ),
                                child: LinearProgressIndicator(minHeight: 3),
                              ),
                            ),
                          if (state.error case final message?)
                            Positioned(
                              top: 14,
                              left: barWidth + 16,
                              right: 16,
                              child: Center(
                                child: _ErrorBanner(
                                  message: message,
                                  onClose: vm.clearError,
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

/// Floating, rounded error toast shown above the active screen.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onClose});
  final String message;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.t;
    return Material(
      color: c.danger,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: .35),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, color: c.onDanger, size: 20),
            const SizedBox(width: 10),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  message,
                  style: TextStyle(
                    color: c.onDanger,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onClose,
              tooltip: t.app.closeErrorTip,
              icon: Icon(Icons.close_rounded, color: c.onDanger, size: 18),
              style: IconButton.styleFrom(
                foregroundColor: c.onDanger,
                minimumSize: const Size(36, 36),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
