import 'package:duoscore/app/providers.dart';
import 'package:duoscore/data/services/app_log.dart';
import 'package:duoscore/data/services/audiveris.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';
import 'package:duoscore/domain/recognition_status.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/features/recognition/recognition_model.dart';
import 'package:duoscore/ui/features/recognition/recognition_panel.dart';
import 'package:duoscore/ui/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _box = (left: 10.0, bottom: 20.0, right: 610.0, top: 820.0);
Score _score(String id) => Score(id, '$id.pdf', id, id, [
  const PageGeometry(_box, _box, 0),
  const PageGeometry(_box, _box, 0),
  const PageGeometry(_box, _box, 0),
  const PageGeometry(_box, _box, 0),
]);

class _Engine extends EngineSettings {
  @override
  Future<EnginePaths> build() async =>
      const EnginePaths('unused', 'unused', 'unused');
}

void main() {
  tearDown(() async => LocaleSettings.setLocale(AppLocale.zh));

  Future<void> pumpPanel(
    WidgetTester tester,
    Score score,
    JobProgress job,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer.test(
      overrides: [
        progressProvider.overrideWith((ref) => Stream.value(job)),
        statusesProvider(score.id)
            .overrideWith((ref) => Stream.value(const <RecognitionStatus>[])),
        settingsProvider(score.id)
            .overrideWith((ref) async => const RecognitionOptions()),
        enginePathsProvider.overrideWith(_Engine.new),
        logProvider.overrideWithValue(AppLog.inMemory()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp(
            theme: buildAppTheme(Brightness.light),
            home: Scaffold(
              body: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 322,
                  child: RecognitionPanel(
                    score: score,
                    page: job.number > 0 ? job.number : 1,
                    turn: (_) {},
                    close: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('recognition panel shows the overall percentage prominently', (
    tester,
  ) async {
    final score = _score('a');
    await pumpPanel(tester, score, const JobProgress('a', 2, 1, 4, '准备页面'));
    final percent = tester.widget<Text>(
      find.byKey(const Key('recognition-percent')),
    );
    expect(percent.data, '28%');
    // Percentage, current page/stage and completed page count are all shown.
    expect(find.textContaining('第 2 页'), findsWidgets);
    expect(find.textContaining('准备页面'), findsWidgets);
    expect(find.text('1 / 4'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(.275, 1e-9));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('percentage updates as pages complete and localizes to English', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.en);
    final score = _score('b');
    await pumpPanel(tester, score, const JobProgress('b', 3, 2, 4, 'Bravura'));
    expect(
      tester.widget<Text>(find.byKey(const Key('recognition-percent'))).data,
      '60%',
    );
    expect(find.text('2 / 4'), findsOneWidget);
    expect(find.textContaining('Page 3'), findsWidgets);
    // All pages done: the readout reaches 100%.
    await pumpPanel(tester, score, const JobProgress('b', 4, 4, 4, '提交识别结果'));
    expect(
      tester.widget<Text>(find.byKey(const Key('recognition-percent'))).data,
      '100%',
    );
    expect(find.text('4 / 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });
}
