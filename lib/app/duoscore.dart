import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/features/editor/reader_model.dart';
import '../ui/features/editor/reader.dart';
import '../ui/features/library.dart';
import '../ui/style.dart';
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
  Future<void> open(String path) => ref
      .read(readerProvider.notifier)
      .open(
        path,
        choose: (local, revision) => showDialog<bool>(
          context: navigator.currentState!.overlay!.context,
          builder: (ctx) => AlertDialog(
            title: const Text('发现未归档的本机修改'),
            content: Text(
              '${local.name} 的本机修订为 ${local.revision}，工程文件为修订 $revision。另开副本会保留这两个版本。',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('另开工程副本'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('继续本机版本'),
              ),
            ],
          ),
        ),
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
        if (mounted) open(path);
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
    try {
      final path = await ref.read(pickerProvider)();
      if (path != null && mounted) {
        await open(path);
      }
    } catch (_) {
      if (mounted) ref.read(readerProvider.notifier).report('无法打开文件选择器。');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readerProvider);
    final vm = ref.read(readerProvider.notifier);
    final score = state.score;
    return MaterialApp(
      navigatorKey: navigator,
      title: 'DuoScore',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: paper,
        fontFamily: 'Microsoft YaHei UI',
        dividerColor: line,
        tooltipTheme: const TooltipThemeData(
          waitDuration: Duration(milliseconds: 450),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 42),
          ),
        ),
      ),
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyO, control: true): pick,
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
                        color: const Color(0xff9c3727),
                        borderRadius: BorderRadius.circular(8),
                        elevation: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: 16),
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                message,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            IconButton(
                              onPressed: vm.clearError,
                              tooltip: '关闭提示',
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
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
      ),
    );
  }
}
