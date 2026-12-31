import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../i18n/translations.g.dart';
import '../style.dart';
import 'editor/reader_model.dart';
import 'logs.dart';
import 'settings.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key, required this.onOpen});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = MediaQuery.sizeOf(context).width < 340;
    final p = context.colors;
    final t = context.t;
    final recent = ref.watch(recentProvider);
    final busy = ref.watch(readerProvider).busy;
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 280) {
          return Center(child: Text(t.app.resizeWindow));
        }
        final wide = c.maxWidth > 660;
        return SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 960),
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 48 : 18,
                vertical: wide ? 40 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Brand(compact: compact),
                      const Spacer(),
                      LogButton(label: wide ? t.logs.short : null),
                      const AppSettingsButton(),
                    ],
                  ),
                  const SizedBox(height: 30),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.hero,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(wide ? 40 : 22),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.library.heroTitle,
                                  style: TextStyle(
                                    fontSize: wide ? 32 : 24,
                                    color: p.ink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  t.library.heroBody,
                                  style: TextStyle(color: p.muted, height: 1.6),
                                ),
                                const SizedBox(height: 26),
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: busy ? null : onOpen,
                                      icon: const Icon(
                                        Icons.folder_open_rounded,
                                        size: 20,
                                      ),
                                      label: Text(
                                        busy
                                            ? t.library.importing
                                            : t.library.openAction,
                                      ),
                                    ),
                                    Text(
                                      'Ctrl + O',
                                      style: TextStyle(
                                        color: p.muted,
                                        fontFamily: 'Segoe UI',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (wide)
                            const Expanded(
                              flex: 3,
                              child: SizedBox(
                                height: 170,
                                child: CustomPaint(painter: _Sheets()),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    t.library.recentTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  recent.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => Text(
                      t.library.recentError,
                      style: TextStyle(color: p.error),
                    ),
                    data: (entries) => entries.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              t.library.recentEmpty,
                              style: TextStyle(color: p.muted),
                            ),
                          )
                        : Material(
                            color: p.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: p.line),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (final e in entries) ...[
                                  if (e != entries.first)
                                    Divider(height: 1, color: p.line),
                                  ListTile(
                                    leading: Icon(
                                      Icons.description_outlined,
                                      color: p.teal,
                                    ),
                                    title: Text(
                                      e.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.ink,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Text(
                                      t.library.localCopy(
                                        id: e.id.substring(0, 6),
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: p.muted,
                                      ),
                                    ),
                                    trailing: wide
                                        ? Text(
                                            DateTime.fromMicrosecondsSinceEpoch(
                                              e.opened,
                                            ).toString().substring(0, 16),
                                            style: TextStyle(color: p.muted),
                                          )
                                        : null,
                                    onTap: busy
                                        ? null
                                        : () => ref
                                              .read(readerProvider.notifier)
                                              .reopen(e.id),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
    canvas.scale((size.width / 240).clamp(.6, 1.1));
    final sheet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-56, -73, 112, 146),
      const Radius.circular(6),
    );
    canvas.save();
    canvas.translate(-26, 0);
    canvas.rotate(-.22);
    canvas.drawRRect(sheet, Paint()..color = _teal);
    canvas.restore();
    canvas.translate(16, 0);
    canvas.rotate(.13);
    canvas.drawShadow(Path()..addRRect(sheet), _teal, 6, false);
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
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      const Offset(62, 40),
      const Offset(62, 58),
      Paint()
        ..color = _ink
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Sheets oldDelegate) => false;
}
