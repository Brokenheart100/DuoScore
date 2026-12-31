import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/app_log.dart';

/// Sends Riverpod provider failures to [AppLog]. Successful provider adds,
/// updates and disposals are intentionally not logged to keep the history
/// focused on diagnosable events.
final class LoggingProviderObserver extends ProviderObserver {
  LoggingProviderObserver(this.log);

  final AppLog log;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    log.error(
      'riverpod.provider_failed',
      'Riverpod provider 失败',
      data: {'provider': context.provider.toString()},
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Installs process-wide error hooks that record Flutter framework errors and
/// uncaught asynchronous errors in [log]. Call after
/// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`.
///
/// The previous [FlutterError.onError] handler is chained so the usual red
/// error screen and console report are preserved. Uncaught async errors are
/// logged and then delegated to the previous platform handler when present.
void installErrorHooks(AppLog log, {bool chainFlutterErrors = true}) {
  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    log.error(
      'app.flutter_error',
      'Flutter 框架错误',
      data: {
        'library': ?details.library,
        'context': ?details.context?.toString(),
      },
      error: details.exception,
      stackTrace: details.stack,
    );
    if (chainFlutterErrors) {
      (previousFlutterError ?? FlutterError.presentError)(details);
    }
  };
  final previousPlatformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    log.error(
      'app.platform_error',
      '未捕获的异步错误',
      error: error,
      stackTrace: stack,
    );
    return previousPlatformError?.call(error, stack) ?? true;
  };
}
