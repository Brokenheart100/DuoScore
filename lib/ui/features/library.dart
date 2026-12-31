import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../style.dart';
import 'editor/reader_model.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key, required this.onOpen});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentProvider);
    final busy = ref.watch(readerProvider).busy;
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 280) return const Center(child: Text('请放大窗口'));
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
                  const Brand(),
                  const SizedBox(height: 30),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xffe0f1ea),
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
                                  '打开一份乐谱',
                                  style: TextStyle(
                                    fontSize: wide ? 32 : 24,
                                    color: ink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  '支持 PDF、.duoscore 工程和 .bak 备份。修改自动保存到本机。',
                                  style: TextStyle(color: muted, height: 1.6),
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
                                        busy ? '正在导入…' : '打开 PDF 或工程',
                                      ),
                                    ),
                                    const Text(
                                      'Ctrl + O',
                                      style: TextStyle(
                                        color: muted,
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
                  const Text(
                    '最近打开',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  recent.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => const Text('无法读取本机工作区，请检查数据库版本和权限。'),
                    data: (entries) => entries.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              '暂无最近打开的乐谱',
                              style: TextStyle(color: muted),
                            ),
                          )
                        : Material(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: line),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (final e in entries) ...[
                                  if (e != entries.first)
                                    const Divider(height: 1, color: line),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.description_outlined,
                                      color: teal,
                                    ),
                                    title: Text(
                                      e.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ink,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '本机副本  ·  ${e.id.substring(0, 6)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    trailing: wide
                                        ? Text(
                                            DateTime.fromMicrosecondsSinceEpoch(
                                              e.opened,
                                            ).toString().substring(0, 16),
                                            style: const TextStyle(
                                              color: muted,
                                            ),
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

class _Sheets extends CustomPainter {
  const _Sheets();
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
    canvas.drawRRect(sheet, Paint()..color = teal);
    canvas.restore();
    canvas.translate(16, 0);
    canvas.rotate(.13);
    canvas.drawShadow(Path()..addRRect(sheet), teal, 6, false);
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
        color: teal,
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
        ..color = ink
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      const Offset(62, 40),
      const Offset(62, 58),
      Paint()
        ..color = ink
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Sheets oldDelegate) => false;
}
