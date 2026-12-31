import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../i18n/translations.g.dart';
import '../style.dart';

/// Opens the appearance and language dialog from the library or reader bar.
class AppSettingsButton extends ConsumerWidget {
  const AppSettingsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.t;
    return IconButton(
      tooltip: t.settings.openSettings,
      onPressed: () => showAppSettingsDialog(context),
      icon: const Icon(Icons.tune_rounded, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: c.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
    );
  }
}

Future<void> showAppSettingsDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const AppSettingsDialog(),
);

/// Lets the user pick light/dark/system theme and Chinese/English language.
/// Every change applies immediately and is persisted locally.
class AppSettingsDialog extends ConsumerWidget {
  const AppSettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.t;
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);

    Widget choice<T>({
      required T value,
      required T selected,
      required String label,
      required ValueChanged<T> onSelected,
    }) {
      final active = value == selected;
      return ChoiceChip(
        label: Text(label),
        selected: active,
        showCheckmark: false,
        onSelected: (_) => onSelected(value),
        selectedColor: c.mint,
        backgroundColor: c.surface,
        side: BorderSide(color: active ? c.teal : c.line),
        labelStyle: TextStyle(
          color: active ? c.teal : c.ink,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        visualDensity: VisualDensity.compact,
      );
    }

    return AlertDialog(
      title: Text(
        t.settings.title,
        style: TextStyle(color: c.ink, fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.settings.subtitle,
                style: TextStyle(color: c.muted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              Text(
                t.settings.theme,
                style: TextStyle(color: c.ink, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (mode, label) in [
                    (ThemeMode.system, t.settings.themeSystem),
                    (ThemeMode.light, t.settings.themeLight),
                    (ThemeMode.dark, t.settings.themeDark),
                  ])
                    choice<ThemeMode>(
                      value: mode,
                      selected: settings.themeMode,
                      label: label,
                      onSelected: controller.setThemeMode,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                t.settings.language,
                style: TextStyle(color: c.ink, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (locale, label) in [
                    (AppLocale.zh, t.settings.languageZh),
                    (AppLocale.en, t.settings.languageEn),
                  ])
                    choice<AppLocale>(
                      value: locale,
                      selected: settings.locale,
                      label: label,
                      onSelected: controller.setLocale,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.done),
        ),
      ],
    );
  }
}
