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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    final dark = Theme.of(context).brightness == Brightness.dark;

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
        backgroundColor: c.paper,
        side: BorderSide(color: active ? c.teal : c.line),
        labelStyle: TextStyle(
          color: active ? c.teal : c.ink,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 16, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [c.hero, c.heroEnd],
                ),
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.mint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.tune_rounded, color: c.teal, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.settings.title,
                          style: TextStyle(
                            color: c.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                            letterSpacing: -.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t.settings.subtitle,
                          style: TextStyle(
                            color: c.muted,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: t.common.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    style: IconButton.styleFrom(
                      foregroundColor: c.muted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      icon: Icons.brightness_6_outlined,
                      label: t.settings.theme,
                    ),
                    const SizedBox(height: 10),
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
                    _SectionLabel(
                      icon: Icons.translate_rounded,
                      label: t.settings.language,
                    ),
                    const SizedBox(height: 10),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          dark
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          size: 15,
                          color: c.muted,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            t.settings.localHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: c.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(t.common.done),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Icon(icon, size: 16, color: c.teal),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: c.ink,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}
