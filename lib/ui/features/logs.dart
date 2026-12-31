import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:talker_flutter/talker_flutter.dart';

import '../../app/providers.dart';
import '../../data/services/app_log.dart';
import '../../i18n/translations.g.dart';
import '../style.dart';

/// Opens the Talker log viewer from a button in the library or reader bar.
class LogButton extends ConsumerWidget {
  const LogButton({super.key, this.label});

  /// When set, renders a labeled text button instead of an icon button.
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = context.t;
    void open() => openLogViewer(context, ref);
    if (label case final text?) {
      return TextButton.icon(
        onPressed: open,
        style: TextButton.styleFrom(foregroundColor: c.muted),
        icon: const Icon(Icons.receipt_long_outlined, size: 18),
        label: Text(text),
      );
    }
    return IconButton(
      tooltip: t.logs.short,
      onPressed: open,
      icon: const Icon(Icons.receipt_long_outlined, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: c.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
    );
  }
}

void openLogViewer(BuildContext context, WidgetRef ref) {
  final log = ref.read(logProvider);
  final title = context.t.logs.title;
  final backTooltip = context.t.common.back;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'logs'),
      builder: (_) =>
          LogViewerPage(log: log, title: title, backTooltip: backTooltip),
    ),
  );
}

/// Hosts TalkerScreen, which is built with the Material UI package, inside a
/// nested app so its localization and theme requirements are met on the
/// current Flutter version while the rest of DuoScore keeps flutter/material.
/// The console view intentionally keeps its dark log palette in both themes.
class LogViewerPage extends StatelessWidget {
  const LogViewerPage({
    super.key,
    required this.log,
    required this.title,
    required this.backTooltip,
  });

  final AppLog log;
  final String title, backTooltip;

  @override
  Widget build(BuildContext context) {
    return mui.MaterialApp(
      debugShowCheckedModeBanner: false,
      title: title,
      theme: mui.ThemeData(
        brightness: mui.Brightness.dark,
        useMaterial3: true,
        colorScheme: mui.ColorScheme.fromSeed(
          seedColor: const mui.Color(0xff3fb8a6),
          brightness: mui.Brightness.dark,
        ),
      ),
      home: TalkerScreen(
        talker: log.talker,
        appBarTitle: title,
        theme: const TalkerScreenTheme(
          backgroundColor: Color(0xff0f1716),
          cardColor: Color(0xff172523),
          textColor: Color(0xffe7f0ee),
        ),
        appBarLeading: mui.IconButton(
          tooltip: backTooltip,
          icon: const mui.Icon(mui.Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
