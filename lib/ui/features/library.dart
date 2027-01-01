import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../i18n/translations.g.dart';
import '../style.dart';
import 'editor/reader_model.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key, required this.onOpen});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.colors;
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final recent = ref.watch(recentProvider);
    final busy = ref.watch(readerProvider).busy;
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 280) {
          return Center(child: Text(t.app.resizeWindow));
        }
        final wide = c.maxWidth > 700;
        final recentCount = recent.value?.length ?? 0;
        return Stack(
          children: [
            Positioned.fill(child: _Backdrop(dark: dark)),
            SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 56 : 20,
                      wide ? 34 : 18,
                      wide ? 56 : 20,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Hero(wide: wide, busy: busy, onOpen: onOpen),
                        SizedBox(height: wide ? 36 : 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.library.recentTitle,
                                    style: TextStyle(
                                      fontSize: wide ? 20 : 17,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.2,
                                      color: p.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    t.library.recentSubtitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: p.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (recentCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.mint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$recentCount',
                                  style: TextStyle(
                                    color: p.teal,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Segoe UI',
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        recent.when(
                          loading: () => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: const LinearProgressIndicator(),
                            ),
                          ),
                          error: (_, _) => Text(
                            t.library.recentError,
                            style: TextStyle(color: p.error),
                          ),
                          data: (entries) => entries.isEmpty
                              ? _EmptyRecent(wide: wide)
                              : _RecentList(
                                  entries: entries,
                                  wide: wide,
                                  busy: busy,
                                  onOpen: (id) => ref
                                      .read(readerProvider.notifier)
                                      .reopen(id),
                                ),
                        ),
                        if (wide) ...[
                          const SizedBox(height: 26),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 13,
                                color: p.muted.withValues(alpha: .85),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  t.library.privacyNote,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.muted.withValues(alpha: .9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Soft radial light pools behind the home content. They follow the theme
/// and stay static so the page never distracts from the library list.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.dark});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: p.paper),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-.85, -.95),
                radius: 1.35,
                colors: [
                  p.teal.withValues(alpha: dark ? .17 : .12),
                  p.teal.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(.95, 1.05),
                radius: 1.1,
                colors: [
                  p.accent.withValues(alpha: dark ? .10 : .09),
                  p.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide, required this.busy, required this.onOpen});
  final bool wide, busy;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.hero, p.heroEnd],
        ),
        borderRadius: BorderRadius.circular(wide ? 28 : 22),
        border: Border.all(color: p.line.withValues(alpha: dark ? .75 : .9)),
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: .38)
                : const Color(0xff1c4d44).withValues(alpha: .12),
            blurRadius: 34,
            offset: const Offset(0, 18),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -100,
            top: -120,
            child: _Glow(
              size: 380,
              color: p.teal.withValues(alpha: dark ? .22 : .14),
            ),
          ),
          Positioned(
            right: 180,
            bottom: -170,
            child: _Glow(
              size: 300,
              color: p.accent.withValues(alpha: dark ? .12 : .12),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 46 : 24),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: dark
                              ? p.surface.withValues(alpha: .72)
                              : Colors.white.withValues(alpha: .72),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: p.teal.withValues(alpha: .24),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 13,
                              color: p.teal,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                t.library.eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: .2,
                                  color: p.teal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: wide ? 22 : 16),
                      Text(
                        t.library.heroTitle,
                        style: TextStyle(
                          fontSize: wide ? 42 : 27,
                          height: 1.16,
                          letterSpacing: wide ? -1.1 : -.5,
                          color: p.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 470),
                        child: Text(
                          t.library.heroBody,
                          style: TextStyle(
                            color: p.muted,
                            fontSize: wide ? 15 : 13.5,
                            height: 1.7,
                          ),
                        ),
                      ),
                      SizedBox(height: wide ? 28 : 20),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: busy ? null : onOpen,
                            style: FilledButton.styleFrom(
                              backgroundColor: p.teal,
                              foregroundColor: p.onTeal,
                              disabledBackgroundColor: p.teal.withValues(
                                alpha: .45,
                              ),
                              disabledForegroundColor: p.onTeal.withValues(
                                alpha: .8,
                              ),
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 2,
                              shadowColor: p.teal.withValues(alpha: .38),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: busy
                                ? SizedBox.square(
                                    dimension: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: p.onTeal,
                                    ),
                                  )
                                : const Icon(
                                    Icons.folder_open_rounded,
                                    size: 19,
                                  ),
                            label: Text(
                              busy ? t.library.importing : t.library.openAction,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _KeyCap('Ctrl'),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Text(
                                  '+',
                                  style: TextStyle(
                                    color: p.muted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const _KeyCap('O'),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (wide) ...[
                  const SizedBox(width: 24),
                  const Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 262,
                      child: CustomPaint(painter: _Sheets()),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small keyboard keycap used for shortcut hints.
class _KeyCap extends StatelessWidget {
  const _KeyCap(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? p.surface : Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: .3)
                : const Color(0x1a0e242d),
            offset: const Offset(0, 1.5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Segoe UI',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: p.muted,
          height: 1.1,
        ),
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent({required this.wide});
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: wide ? 38 : 26, horizontal: 22),
      decoration: BoxDecoration(
        color: dark
            ? p.surface.withValues(alpha: .62)
            : Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.mint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(Icons.history_rounded, color: p.teal, size: 27),
          ),
          const SizedBox(height: 14),
          Text(
            t.library.recentEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            t.library.recentEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: p.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  const _RecentList({
    required this.entries,
    required this.wide,
    required this.busy,
    required this.onOpen,
  });
  final List<({String id, String name, int opened})> entries;
  final bool wide, busy;
  final ValueChanged<String> onOpen;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final e in entries) ...[
            if (e != entries.first)
              Divider(
                height: 1,
                indent: 76,
                color: p.line.withValues(alpha: dark ? .6 : .85),
              ),
            ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: wide ? 20 : 14,
                vertical: wide ? 7 : 4,
              ),
              horizontalTitleGap: 16,
              minLeadingWidth: 46,
              hoverColor: p.mint.withValues(alpha: dark ? .38 : .5),
              splashColor: p.teal.withValues(alpha: .08),
              shape: const RoundedRectangleBorder(),
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.mint, p.surfaceAlt],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.teal.withValues(alpha: .16)),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: p.teal,
                  size: 23,
                ),
              ),
              title: Text(
                e.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  t.library.localCopy(id: e.id.substring(0, 6)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (wide)
                    Text(
                      DateTime.fromMicrosecondsSinceEpoch(e.opened)
                          .toString()
                          .substring(0, 16),
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        fontFamily: 'Segoe UI',
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, size: 21, color: p.muted),
                ],
              ),
              onTap: busy ? null : () => onOpen(e.id),
            ),
          ],
        ],
      ),
    );
  }
}

/// Decorative sheet illustration. It always depicts white paper, so its
/// colors stay fixed and do not follow the app brightness.
class _Sheets extends CustomPainter {
  const _Sheets();
  static const _teal = Color(0xff116b60);
  static const _ink = Color(0xff192f32);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width * .5, size.height * .5);
    canvas.scale((size.width / 240).clamp(.6, 1.22));
    final sheet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-56, -73, 112, 146),
      const Radius.circular(8),
    );
    canvas.save();
    canvas.translate(-26, 0);
    canvas.rotate(-.22);
    canvas.drawRRect(sheet, Paint()..color = _teal);
    canvas.restore();
    canvas.translate(16, 0);
    canvas.rotate(.13);
    canvas.drawShadow(
      Path()..addRRect(sheet),
      const Color(0xff0b2b27),
      10,
      false,
    );
    canvas.drawRRect(sheet, Paint()..color = Colors.white);
    final stroke = Paint()
      ..color = const Color(0xff9fc5bb)
      ..strokeWidth = 1;
    for (final y in [-39.0, 13.0]) {
      for (int i = 0; i < 5; i++) {
        canvas.drawLine(Offset(-42, y + 6 * i), Offset(42, y + 6 * i), stroke);
      }
    }
    const span = TextSpan(
      text: '♫',
      style: TextStyle(
        fontSize: 62,
        color: _teal,
        fontFamily: 'Segoe UI Symbol',
      ),
    );
    (TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
    )..layout()).paint(canvas, const Offset(-26, -54));
    canvas.drawCircle(
      const Offset(62, 49),
      23,
      Paint()..color = const Color(0xffffc766),
    );
    canvas.drawLine(
      const Offset(53, 49),
      const Offset(71, 49),
      Paint()
        ..color = _ink
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(62, 40),
      const Offset(62, 58),
      Paint()
        ..color = _ink
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Sheets oldDelegate) => false;
}
