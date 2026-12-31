import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/translations.g.dart';

const themeModePrefKey = 'appearance.themeMode';
const localePrefKey = 'appearance.locale';

/// User-selectable appearance and language preferences. Both are stored
/// locally and applied immediately; defaults keep the original Chinese UI
/// and follow the operating system's light/dark setting.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = AppLocale.zh,
  });

  final ThemeMode themeMode;
  final AppLocale locale;

  AppSettings copyWith({ThemeMode? themeMode, AppLocale? locale}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(themeMode, locale);
}

ThemeMode parseThemeMode(String? raw) => switch (raw) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

AppLocale parseAppLocale(String? raw) =>
    raw == AppLocale.en.name ? AppLocale.en : AppLocale.zh;

/// Small storage seam so preference tests do not need platform channels.
abstract interface class AppSettingsStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

class PrefsSettingsStore implements AppSettingsStore {
  PrefsSettingsStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences;

  final SharedPreferencesAsync? _preferences;
  late final SharedPreferencesAsync _prefs =
      _preferences ?? SharedPreferencesAsync();

  @override
  Future<String?> readString(String key) => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String value) =>
      _prefs.setString(key, value);
}

/// In-memory store for tests and deterministic fallbacks.
class MemorySettingsStore implements AppSettingsStore {
  MemorySettingsStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;
  int writes = 0;

  @override
  Future<String?> readString(String key) async => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    values[key] = value;
    writes++;
  }
}

/// Reads persisted preferences, falling back to defaults if storage fails.
Future<AppSettings> loadAppSettings(AppSettingsStore store) async {
  try {
    final theme = await store.readString(themeModePrefKey);
    final locale = await store.readString(localePrefKey);
    return AppSettings(
      themeMode: parseThemeMode(theme),
      locale: parseAppLocale(locale),
    );
  } catch (_) {
    return const AppSettings();
  }
}

class AppSettingsController extends Notifier<AppSettings> {
  AppSettingsController({
    this.initial = const AppSettings(),
    AppSettingsStore? store,
  }) : _store = store ?? PrefsSettingsStore();

  final AppSettings initial;
  final AppSettingsStore _store;

  @override
  AppSettings build() {
    if (LocaleSettings.currentLocale != initial.locale) {
      LocaleSettings.setLocale(initial.locale);
    }
    return initial;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    try {
      await _store.writeString(themeModePrefKey, mode.name);
    } catch (_) {
      // Keep the in-memory choice when preferences are unavailable.
    }
  }

  Future<void> setLocale(AppLocale locale) async {
    if (state.locale == locale) return;
    final pending = LocaleSettings.setLocale(locale);
    state = state.copyWith(locale: locale);
    await pending;
    try {
      await _store.writeString(localePrefKey, locale.name);
    } catch (_) {
      // Keep the in-memory choice when preferences are unavailable.
    }
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );
