import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/services/app_log.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/logs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(AppLog log, Widget home) => ProviderScope(
  overrides: [logProvider.overrideWithValue(log)],
  child: TranslationProvider(child: MaterialApp(home: home)),
);

void main() {
  testWidgets('log button opens the Talker viewer and returns', (tester) async {
    final log = AppLog.inMemory(session: 's-view');
    log.info('app.started', '测试启动完成', data: {'pages': 4});
    await tester.pumpWidget(
      _app(
        log,
        const Scaffold(
          body: Center(child: LogButton(label: '运行日志')),
        ),
      ),
    );
    await tester.tap(find.text('运行日志'));
    await tester.pumpAndSettle();
    expect(find.text('DuoScore 运行日志'), findsOneWidget);
    expect(find.textContaining('app.started'), findsWidgets);
    expect(find.textContaining('测试启动完成'), findsWidgets);
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('运行日志'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('icon log button keeps the reader toolbar style', (tester) async {
    final log = AppLog.inMemory(session: 's-icon');
    await tester.pumpWidget(
      _app(log, const Scaffold(body: Center(child: LogButton()))),
    );
    expect(find.byTooltip('运行日志'), findsOneWidget);
    await tester.tap(find.byTooltip('运行日志'));
    await tester.pumpAndSettle();
    expect(find.text('DuoScore 运行日志'), findsOneWidget);
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('运行日志'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
