import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../i18n/translations.g.dart';
import '../style.dart';
import 'logs.dart';
import 'settings.dart';

/// Persistent, collapsible application rail shown beside both the library and
/// the reader. It carries the brand, primary navigation, the current score and
/// utility entries (logs and appearance), so those stay reachable at any size.
class AppLeftBar extends ConsumerWidget {
  const AppLeftBar({
    super.key,
    required this.collapsed,
    required this.onToggle,
    required this.onHome,
    required this.onOpen,
    this.currentName,
  });

  final bool collapsed;

  /// Collapses or expands the rail. Null when the window is too narrow to
  /// show the expanded rail at all.
  final VoidCallback? onToggle;
  final VoidCallback onHome;
  final VoidCallback onOpen;

  /// Name of the score open in the reader, or null while on the library.
  final String? currentName;

  static const expandedWidth = 224.0;
  static const collapsedWidth = 72.0;

  /// Narrowest window width at which the rail is shown at all.
  static const minWindowWidth = 320.0;

  /// Rail width below which items switch to the centered icon-only layout.
  static const compactBelow = 112.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.colors;
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final inReader = currentName != null;
    final scoreLabel = inReader ? _scoreStem(currentName!) : '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: collapsed ? collapsedWidth : expandedWidth,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.surface, Color.lerp(p.surface, p.paper, .45)!],
        ),
        border: Border(right: BorderSide(color: p.line.withValues(alpha: .85))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .26 : .06),
            blurRadius: 18,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: LayoutBuilder(
          builder: (context, box) {
            // Layout follows the *actual* width on every frame of the
            // animation, so intermediate widths can never overflow.
            final compact = box.maxWidth < compactBelow;
            final brand = Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 0 : 16,
                16,
                compact ? 0 : 8,
                compact ? 0 : 6,
              ),
              child: compact
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BrandButton(onTap: onHome, collapsed: true),
                        if (onToggle != null) ...[
                          const SizedBox(height: 6),
                          _ToggleButton(collapsed: true, onToggle: onToggle),
                        ],
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _BrandButton(onTap: onHome, collapsed: false),
                        ),
                        if (onToggle != null)
                          _ToggleButton(collapsed: false, onToggle: onToggle),
                      ],
                    ),
            );

            final nav = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionLabel(label: t.leftbar.navigation, compact: compact),
                _RailItem(
                  icon: Icons.home_rounded,
                  label: t.leftbar.home,
                  selected: !inReader,
                  onTap: onHome,
                ),
                _RailItem(
                  icon: Icons.folder_open_rounded,
                  label: t.leftbar.open,
                  onTap: onOpen,
                ),
                if (inReader) ...[
                  _SectionLabel(label: t.leftbar.current, compact: compact),
                  _RailItem(
                    icon: Icons.library_music_rounded,
                    label: scoreLabel,
                    tooltip: currentName,
                    selected: true,
                  ),
                ],
              ],
            );

            final utilities = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 1,
                  margin: EdgeInsets.fromLTRB(
                    compact ? 16 : 18,
                    6,
                    compact ? 16 : 18,
                    8,
                  ),
                  color: p.line.withValues(alpha: .8),
                ),
                _RailItem(
                  icon: Icons.receipt_long_outlined,
                  label: t.logs.short,
                  onTap: () => openLogViewer(context, ref),
                ),
                _RailItem(
                  icon: Icons.tune_rounded,
                  label: t.leftbar.appearance,
                  tooltip: t.settings.openSettings,
                  onTap: () => showAppSettingsDialog(context),
                ),
                SizedBox(height: compact ? 10 : 14),
              ],
            );

            // Very short windows scroll the whole rail instead of pinning
            // utility entries, so nothing ever overflows vertically.
            if (box.maxHeight < 360) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [brand, nav, utilities],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                brand,
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: nav,
                    ),
                  ),
                ),
                utilities,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// File name without its extension; the reader top bar already shows the full
/// name, so the rail stays compact and avoids duplicating it verbatim.
String _scoreStem(String name) => p.basenameWithoutExtension(name);

class _BrandButton extends StatelessWidget {
  const _BrandButton({required this.onTap, required this.collapsed});
  final VoidCallback onTap;
  final bool collapsed;
  @override
  Widget build(BuildContext context) {
    // No Tooltip here: the brand acts as a home shortcut, and a 'DuoScore'
    // tooltip would collide with the font-picker tooltip of the same name.
    return Semantics(
      button: true,
      label: 'DuoScore',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Align(
            alignment: collapsed ? Alignment.center : Alignment.centerLeft,
            // Scale the wordmark down instead of overflowing when the
            // platform font or a translation renders wider than expected.
            child: collapsed
                ? Brand(compact: true)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Brand(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({required this.collapsed, required this.onToggle});
  final bool collapsed;
  final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    return IconButton(
      tooltip: collapsed ? t.leftbar.expand : t.leftbar.collapse,
      onPressed: onToggle,
      icon: Icon(
        collapsed
            ? Icons.keyboard_double_arrow_right_rounded
            : Icons.keyboard_double_arrow_left_rounded,
        size: 18,
      ),
      style: IconButton.styleFrom(
        foregroundColor: p.muted,
        minimumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.compact});
  final String label;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            width: 24,
            height: 1,
            color: p.line.withValues(alpha: .8),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 16, 8),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: p.muted,
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    this.tooltip,
    this.selected = false,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String? tooltip;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = selected
        ? p.teal
        : onTap == null
        ? p.muted
        : p.ink;
    // Decide the layout from the actual rail width, so intermediate frames of
    // the expand/collapse animation never overflow.
    return LayoutBuilder(
      builder: (context, constraints) {
        final iconOnly = constraints.maxWidth < AppLeftBar.compactBelow;
        return Semantics(
          selected: selected,
          button: onTap != null,
          child: Tooltip(
            message: tooltip ?? label,
            waitDuration: const Duration(milliseconds: 450),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: iconOnly ? 12 : 10,
                vertical: 2,
              ),
              child: Material(
                color: selected ? p.mint : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  hoverColor: selected
                      ? null
                      : p.mint.withValues(alpha: dark ? .35 : .5),
                  splashColor: p.teal.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(11),
                  child: SizedBox(
                    height: 40,
                    child: iconOnly
                        ? Center(child: Icon(icon, size: 20, color: foreground))
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 11),
                            child: Row(
                              children: [
                                Icon(icon, size: 20, color: foreground),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      letterSpacing: -.1,
                                      color: foreground,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
