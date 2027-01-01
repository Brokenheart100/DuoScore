import 'dart:convert';
import 'dart:io';

import 'package:duoscore/app/app_settings.dart';
import 'package:duoscore/app/duoscore.dart';
import 'package:duoscore/app/providers.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/i18n/translations.g.dart';
import 'package:duoscore/ui/labels.dart';
import 'package:duoscore/ui/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyLibrary implements LibraryRepository {
  @override
  Future<Score> importPdf(String path) => throw UnimplementedError();
  @override
  Future<Score> reopen(String id) => throw UnimplementedError();
  @override
  Stream<List<Recent>> recent() => Stream.value(const <Recent>[]);
  @override
  Stream<int> watchRevision(String id) => const Stream<int>.empty();
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + .05) / (lo + .05);
}

void _expectContrast(String name, Color fg, Color bg, {double min = 4.5}) {
  final ratio = _contrast(fg, bg);
  expect(ratio, greaterThanOrEqualTo(min), reason: '$name contrast: $ratio');
}

void _checkKeys(
  Map<String, dynamic> zh,
  Map<String, dynamic> en,
  String scope,
  List<String> problems,
) {
  final zhKeys = zh.keys.where((k) => !k.startsWith('@')).toSet();
  final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
  for (final key in zhKeys.difference(enKeys)) {
    problems.add('$scope.$key missing in en');
  }
  for (final key in enKeys.difference(zhKeys)) {
    problems.add('$scope.$key missing in zh');
  }
  for (final key in zhKeys.intersection(enKeys)) {
    final z = zh[key], e = en[key];
    if (z is Map && e is Map) {
      _checkKeys(
        z.cast<String, dynamic>(),
        e.cast<String, dynamic>(),
        '$scope.$key',
        problems,
      );
    } else if (z is! String || e is! String) {
      problems.add('$scope.$key has a non-string value');
    } else if (z.trim().isEmpty || e.trim().isEmpty) {
      problems.add('$scope.$key is empty');
    }
  }
}

void main() {
  test('light and dark palettes keep readable contrast', () {
    for (final (name, p) in [
      ('light', AppPalette.light),
      ('dark', AppPalette.dark),
    ]) {
      _expectContrast('$name ink/paper', p.ink, p.paper);
      _expectContrast('$name ink/surface', p.ink, p.surface);
      _expectContrast('$name muted/paper', p.muted, p.paper);
      _expectContrast('$name muted/surface', p.muted, p.surface);
      _expectContrast('$name muted/hero', p.muted, p.hero);
      _expectContrast('$name teal/paper', p.teal, p.paper);
      _expectContrast('$name teal/surface', p.teal, p.surface);
      _expectContrast('$name teal/mint', p.teal, p.mint);
      _expectContrast('$name onTeal/teal', p.onTeal, p.teal);
      _expectContrast('$name warning/surface', p.warning, p.surface);
      _expectContrast('$name error/surface', p.error, p.surface);
      _expectContrast('$name onDanger/danger', p.onDanger, p.danger);
      _expectContrast('$name ink/mint', p.ink, p.mint);
      _expectContrast('$name ink/hero', p.ink, p.hero);
      _expectContrast('$name ink/heroEnd', p.ink, p.heroEnd);
      _expectContrast('$name muted/heroEnd', p.muted, p.heroEnd);
      _expectContrast('$name teal/heroEnd', p.teal, p.heroEnd);
      _expectContrast('$name ink/surfaceAlt', p.ink, p.surfaceAlt);
      _expectContrast('$name muted/surfaceAlt', p.muted, p.surfaceAlt);
      _expectContrast('$name teal/surfaceAlt', p.teal, p.surfaceAlt);
      _expectContrast('$name accent/paper', p.accent, p.paper);
      _expectContrast('$name accent/surface', p.accent, p.surface);
      _expectContrast('$name ink/accentSoft', p.ink, p.accentSoft);
      expect(p.page, Colors.white);
    }
  });

  test('buildAppTheme attaches matching palettes and ColorScheme roles', () {
    final light = buildAppTheme(Brightness.light);
    final dark = buildAppTheme(Brightness.dark);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<AppPalette>(), same(AppPalette.light));
    expect(dark.extension<AppPalette>(), same(AppPalette.dark));
    expect(light.scaffoldBackgroundColor, AppPalette.light.paper);
    expect(dark.scaffoldBackgroundColor, AppPalette.dark.paper);
    expect(light.colorScheme.primary, AppPalette.light.teal);
    expect(dark.colorScheme.primary, AppPalette.dark.teal);
    expect(light.colorScheme.onPrimary, AppPalette.light.onTeal);
    expect(dark.colorScheme.onPrimary, AppPalette.dark.onTeal);
    expect(light.dividerColor, AppPalette.light.line);
    expect(dark.dividerColor, AppPalette.dark.line);
    expect(dark.dialogTheme.backgroundColor, AppPalette.dark.surface);
    expect(light.dialogTheme.backgroundColor, AppPalette.light.surface);
    for (final (name, theme, p) in [
      ('light', light, AppPalette.light),
      ('dark', dark, AppPalette.dark),
    ]) {
      expect(theme.colorScheme.secondaryContainer, p.mint, reason: name);
      expect(theme.colorScheme.onSecondaryContainer, p.ink, reason: name);
      expect(theme.inputDecorationTheme.fillColor, p.paper, reason: name);
      expect(theme.chipTheme.selectedColor, p.mint, reason: name);
      expect(theme.chipTheme.backgroundColor, p.paper, reason: name);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(theme.tooltipTheme.decoration, isA<BoxDecoration>());
      expect(theme.tooltipTheme.textStyle?.color, p.paper, reason: name);
      expect(theme.dialogTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.progressIndicatorTheme.color, p.teal, reason: name);
      final extension = theme.extension<AppPalette>()!;
      expect(extension.heroEnd, p.heroEnd);
      expect(extension.accentSoft, p.accentSoft);
      expect(extension.surfaceAlt, p.surfaceAlt);
      expect(extension.accent, p.accent);
    }
  });

  test('preferences are parsed, validated and persisted', () async {
    final store = MemorySettingsStore({
      themeModePrefKey: 'dark',
      localePrefKey: 'en',
    });
    expect(
      await loadAppSettings(store),
      const AppSettings(themeMode: ThemeMode.dark, locale: AppLocale.en),
    );
    expect(
      await loadAppSettings(
        MemorySettingsStore({themeModePrefKey: 'bogus', localePrefKey: 'fr'}),
      ),
      const AppSettings(),
    );

    final container = ProviderContainer(
      overrides: [
        appSettingsProvider.overrideWith(
          () => AppSettingsController(
            initial: const AppSettings(
              themeMode: ThemeMode.dark,
              locale: AppLocale.en,
            ),
            store: store,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() async => LocaleSettings.setLocale(AppLocale.zh));
    expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);
    expect(LocaleSettings.currentLocale, AppLocale.en);
    final controller = container.read(appSettingsProvider.notifier);
    await controller.setThemeMode(ThemeMode.light);
    await controller.setLocale(AppLocale.zh);
    expect(container.read(appSettingsProvider).themeMode, ThemeMode.light);
    expect(container.read(appSettingsProvider).locale, AppLocale.zh);
    expect(store.values[themeModePrefKey], 'light');
    expect(store.values[localePrefKey], 'zh');
    expect(store.writes, 2);
    expect(LocaleSettings.currentLocale, AppLocale.zh);
  });

  test('translation catalogs have matching non-empty keys in zh and en', () {
    final dir = Directory('lib/i18n');
    final files = dir
        .listSync()
        .whereType<File>()
        .map((f) => f.path)
        .where((p) => p.endsWith('.i18n.json'))
        .toList();
    final zhFiles = files.where((p) => p.contains('_zh.i18n.json')).toList();
    final enFiles = files.where((p) => p.contains('_en.i18n.json')).toList();
    expect(zhFiles, isNotEmpty);
    expect(zhFiles.length, enFiles.length);
    final problems = <String>[];
    for (final zhPath in zhFiles) {
      final enPath = zhPath.replaceAll('_zh.i18n.json', '_en.i18n.json');
      expect(File(enPath).existsSync(), isTrue, reason: enPath);
      final zh = (jsonDecode(File(zhPath).readAsStringSync()) as Map)
          .cast<String, dynamic>();
      final en = (jsonDecode(File(enPath).readAsStringSync()) as Map)
          .cast<String, dynamic>();
      _checkKeys(zh, en, zhPath.split(RegExp(r'[\\/]')).last, problems);
    }
    expect(problems, isEmpty);
  });

  test('domain labels localize in UI helpers without changing domain data', () {
    final zh = AppLocale.zh.buildSync();
    final en = AppLocale.en.buildSync();
    expect(problemLabel(Problem.clefConflict, zh), '谱号识别结果不一致');
    expect(problemLabel(Problem.clefConflict, en), 'Conflicting clef results');
    expect(problemLabel(Problem.layoutLimit, zh), '页面边界或偏移限制内无解');
    expect(digitLabel(const Digit(1, 1, 1), zh), '♯1 · 上1点');
    expect(digitLabel(const Digit(1, 1, 1), en), '♯1 · 1 octave dot above');
    expect(digitLabel(const Digit(2, 0, 2), zh), '2 · 上2点');
    expect(digitLabel(const Digit(2, 0, 2), en), '2 · 2 octave dots above');
    expect(digitLabel(const Digit(3, -1, -1), en), '♭3 · 1 octave dot below');
    expect(statusLabel('review', zh), '待校对');
    expect(statusLabel('review', en), 'Needs review');
    expect(statusLabel('mystery', zh), 'mystery');
  });

  test('Slang generated locales and Flutter delegates support zh and en', () {
    expect(AppLocale.values, [AppLocale.zh, AppLocale.en]);
    expect(AppLocale.zh.flutterLocale.languageCode, 'zh');
    expect(AppLocale.en.flutterLocale.languageCode, 'en');
    expect(AppLocaleUtils.supportedLocales, contains(const Locale('zh')));
    expect(AppLocaleUtils.supportedLocales, contains(const Locale('en')));
    for (final locale in AppLocale.values) {
      expect(
        GlobalMaterialLocalizations.delegate.isSupported(locale.flutterLocale),
        isTrue,
      );
    }
    expect(AppLocale.zh.buildSync().common.cancel, '取消');
    expect(AppLocale.en.buildSync().common.cancel, 'Cancel');
    expect(AppLocale.zh.buildSync().settings.title, '外观与语言');
    expect(AppLocale.en.buildSync().settings.title, 'Appearance & Language');
  });

  testWidgets('app starts in dark English and switches live to light Chinese', (
    tester,
  ) async {
    final store = MemorySettingsStore();
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWithValue(_EmptyLibrary()),
        appSettingsProvider.overrideWith(
          () => AppSettingsController(
            initial: const AppSettings(
              themeMode: ThemeMode.dark,
              locale: AppLocale.en,
            ),
            store: store,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() async => LocaleSettings.setLocale(AppLocale.zh));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DuoScore()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open a score'), findsOneWidget);
    expect(find.text('Open PDF or project'), findsOneWidget);
    expect(find.text('No recently opened scores'), findsOneWidget);
    var theme = Theme.of(tester.element(find.text('Open a score')));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppPalette.dark.paper);
    expect(find.byTooltip('Appearance & language'), findsOneWidget);

    await tester.tap(find.byTooltip('Appearance & language'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Language'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);

    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();
    expect(find.text('外观与语言'), findsOneWidget);
    expect(find.text('打开一份乐谱'), findsOneWidget);
    expect(find.text('打开 PDF 或工程'), findsOneWidget);
    expect(store.values[localePrefKey], 'zh');
    expect(LocaleSettings.currentLocale, AppLocale.zh);

    await tester.tap(find.text('浅色'));
    await tester.pumpAndSettle();
    expect(store.values[themeModePrefKey], 'light');
    theme = Theme.of(tester.element(find.text('外观与语言')));
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppPalette.light.paper);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('打开一份乐谱'), findsOneWidget);
    expect(find.text('Appearance & Language'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
