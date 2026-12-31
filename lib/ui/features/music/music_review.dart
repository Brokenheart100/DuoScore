import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/music_store.dart';
import '../../../domain/engines/notation/notation.dart';
import '../../../domain/models/music.dart';
import '../../style.dart';
import 'music_model.dart';

const _kinds = {
  EditKind.naming: '唱名区间',
  EditKind.clef: '谱号',
  EditKind.key: '调号',
  EditKind.pitch: '实际音高',
};
const _modes = {
  Singing.fixed: '固定调',
  Singing.movable: '首调',
  Singing.custom: '自定义调',
};

Future<void> reviewMusic(BuildContext context, PageKey key, {String? focus}) =>
    showDialog<void>(context: context, builder: (_) => _Review(key, focus));

class _Review extends ConsumerStatefulWidget {
  const _Review(this.page, this.focus);
  final PageKey page;
  final String? focus;
  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> {
  bool issuesOnly = false;
  String? feedback;
  late String? selected = widget.focus;
  final scroll = ScrollController();
  bool reveal = true;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> change(
    MusicPage page,
    MusicalNote note, {
    MusicEdit? remove,
  }) async {
    final edit =
        remove ??
        await showDialog<MusicEdit>(
          context: context,
          builder: (_) => _Edit(note),
        );
    if (edit == null || !mounted) return;
    try {
      final count = await ref
          .read(musicModelProvider.notifier)
          .apply(page, edit, remove: remove != null);
      if (mounted) setState(() => feedback = '已更新 $count 个音符');
    } catch (e) {
      if (mounted) setState(() => feedback = '保存失败 · $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(musicProvider(widget.page));
    final page = data.value;
    final busy = ref.watch(musicModelProvider) || data.isLoading;
    final list =
        page?.notes.where((n) => !issuesOnly || n.issues.isNotEmpty).toList() ??
        <MusicalNote>[];
    final current =
        list.where((n) => n.head.id == selected).firstOrNull ??
        list.firstOrNull;
    if (reveal && current != null) {
      reveal = false;
      final index = list.indexOf(current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scroll.hasClients) return;
        final offset = index * 64 - scroll.position.viewportDimension / 2 + 32;
        scroll.jumpTo(offset.clamp(0.0, scroll.position.maxScrollExtent));
      });
    }
    return Dialog(
      backgroundColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 880,
        height: 592,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 12, 12),
              child: Row(
                children: [
                  const Icon(Icons.piano_outlined, color: teal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '音高校对   ·   第 ${widget.page.page} 页',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭校对',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: line),
            if (page == null)
              Expanded(
                child: Center(
                  child: data.hasError
                      ? Text('读取失败 · ${data.error}')
                      : const CircularProgressIndicator(),
                ),
              )
            else
              Expanded(
                child: LayoutBuilder(
                  builder: (context, size) {
                    final sidebar = Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Text(
                                '${page.notes.length} 个符头',
                                style: const TextStyle(color: muted),
                              ),
                              const Spacer(),
                              FilterChip(
                                label: Text('仅疑点 · ${page.issues}'),
                                selected: issuesOnly,
                                onSelected: (v) => setState(() {
                                  issuesOnly = v;
                                  reveal = true;
                                }),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: list.isEmpty
                              ? Center(
                                  child: Text(
                                    issuesOnly ? '本页没有待校对项' : '本页未检出符头',
                                  ),
                                )
                              : ListView.builder(
                                  controller: scroll,
                                  itemExtent: 64,
                                  itemCount: list.length,
                                  itemBuilder: (context, i) {
                                    final n = list[i];
                                    return ListTile(
                                      dense: true,
                                      selected: n == current,
                                      selectedTileColor: mint,
                                      selectedColor: teal,
                                      onTap: () =>
                                          setState(() => selected = n.head.id),
                                      leading: SizedBox(
                                        width: 56,
                                        child: Text(
                                          n.pitch?.toString() ?? '?',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        '谱表 ${n.head.staff ?? "?"}   ·   小节 ${n.head.bar ?? "?"}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      subtitle: n.issues.isEmpty
                                          ? null
                                          : Text(
                                              n.issues.first.label,
                                              style: const TextStyle(
                                                color: Color(0xff985416),
                                                fontSize: 12,
                                              ),
                                            ),
                                      trailing: Text(
                                        n.digit?.description ?? '待确认',
                                        style: const TextStyle(
                                          color: teal,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                    final info = current == null
                        ? const SizedBox.shrink()
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '谱表 ${current.head.staff ?? "?"}    /    第 ${current.head.bar ?? "?"} 小节    /    声部 ${current.head.voice ?? "?"}',
                                  style: const TextStyle(color: muted),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  decoration: BoxDecoration(
                                    color: paper,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_modes[current.naming.mode]}    1 = ${current.naming.tonic ?? "待确认"}',
                                        style: const TextStyle(color: teal),
                                      ),
                                      Text(
                                        current.digit?.description ?? '待确认',
                                        style: const TextStyle(
                                          fontSize: 28,
                                          color: ink,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '识别 ${current.head.data["pitch"] ?? "?"}    →    实际 ${current.pitch ?? "?"}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '谱号 ${current.clef ?? "?"}    ·    调号升降数 ${current.fifths ?? "未知"}',
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '依据    ${current.sources.isNotEmpty
                                      ? "人工修正"
                                      : current.issues.contains(Problem.clefConflict)
                                      ? "PDF 谱号与符头位置"
                                      : "识别结果与谱表位置"}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                  ),
                                ),
                                if (current.issues.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text(
                                      current.issues
                                          .map((i) => i.label)
                                          .join(' / '),
                                      style: const TextStyle(
                                        color: Color(0xff985416),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => change(page, current),
                                  icon: const Icon(Icons.tune, size: 18),
                                  label: const Text('调整唱名或音高'),
                                ),
                                for (final edit in page.edits.where(
                                  (e) => current.sources.contains(e.id),
                                ))
                                  TextButton.icon(
                                    onPressed: busy
                                        ? null
                                        : () => change(
                                            page,
                                            current,
                                            remove: edit,
                                          ),
                                    icon: const Icon(Icons.undo, size: 16),
                                    label: Text(
                                      '移除${_kinds[edit.kind]}修正${edit.start == null ? "" : " · ${edit.start} 小节起"}',
                                    ),
                                  ),
                                if (feedback != null)
                                  Text(
                                    feedback!,
                                    style: const TextStyle(color: teal),
                                  ),
                                const SizedBox(height: 10),
                                SelectableText(
                                  'ID  ${current.head.id}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          );
                    if (size.maxWidth < 630) {
                      return Column(
                        children: [
                          Expanded(child: sidebar),
                          const Divider(height: 1),
                          Expanded(child: info),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: sidebar),
                        const VerticalDivider(width: 1, color: line),
                        Expanded(child: info),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Edit extends StatefulWidget {
  const _Edit(this.note);
  final MusicalNote note;
  @override
  State<_Edit> createState() => _EditState();
}

class _EditState extends State<_Edit> {
  late final note = widget.note;
  late EditKind kind = note.head.bar == null ? EditKind.pitch : EditKind.naming;
  late Singing mode = note.naming.mode;
  late String clef = note.clef == 'F' ? 'F' : 'G';
  late int fifths = note.fifths?.clamp(-7, 7) ?? 0;
  late final pitch = TextEditingController(text: note.pitch?.toString() ?? '');
  late final custom = TextEditingController(
    text: note.naming.mode == Singing.custom ? note.naming.tonic : 'G4',
  );
  late final start = TextEditingController(text: '${note.head.bar ?? 1}');
  final end = TextEditingController();
  late String? tonic =
      note.naming.mode == Singing.movable &&
          tonics(note.fifths).contains(note.naming.tonic)
      ? note.naming.tonic
      : null;
  String? error;
  @override
  void dispose() {
    for (final c in [pitch, custom, start, end]) {
      c.dispose();
    }
    super.dispose();
  }

  void submit() {
    try {
      final id = note.head.id;
      final MusicEdit result;
      switch (kind) {
        case EditKind.clef:
          result = MusicEdit.clef(id, clef);
        case EditKind.key:
          result = MusicEdit.key(id, fifths);
        case EditKind.pitch:
          result = MusicEdit.pitch(id, Pitch.parse(pitch.text).toString());
        case EditKind.naming:
          final a = int.tryParse(start.text);
          final b = end.text.isEmpty ? null : int.tryParse(end.text);
          if (a == null ||
              a < 1 ||
              end.text.isNotEmpty && (b == null || b < a)) {
            throw const FormatException('请检查起止小节');
          }
          final naming = switch (mode) {
            Singing.fixed => const Naming.fixed(),
            Singing.movable => Naming.movable(tonic),
            Singing.custom => Naming.custom(
              Pitch.parse(custom.text).toString(),
            ),
          };
          result = MusicEdit.naming(a, naming, end: b == null ? null : b + 1);
      }
      Navigator.pop(context, result);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  Widget choice<T>(
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onPick,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<T>(
      key: ValueKey(label),
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: (v) => setState(() => onPick(v as T)),
    ),
  );
  Widget field(String label, TextEditingController c) => TextField(
    controller: c,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final keys = tonics(note.fifths);
    return AlertDialog(
      title: const Text('调整唱名或音高'),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              choice('修改内容', kind, {
                if (note.head.bar != null) EditKind.naming: '唱名区间',
                if (note.head.staff != null) ...{
                  EditKind.clef: '谱号',
                  EditKind.key: '调号',
                },
                EditKind.pitch: '实际音高',
              }, (v) => kind = v),
              if (kind == EditKind.naming) ...[
                choice('唱名方式', mode, _modes, (v) => mode = v),
                if (mode == Singing.custom) field('参考音 1，例如 G4 或 Bb3', custom),
                if (mode == Singing.movable) ...[
                  if (keys.isEmpty) const Text('调号未知，先修正调号或使用自定义调。'),
                  choice('确认参考音', tonic ?? '', {
                    '': '待确认',
                    if (keys.isNotEmpty) keys.first: '${keys.first} · 大调',
                    if (keys.isNotEmpty) keys.last: '${keys.last} · 关系小调',
                  }, (v) => tonic = v.isEmpty ? null : v),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: field('起始小节', start)),
                    const SizedBox(width: 12),
                    Expanded(child: field('结束小节（含）', end)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '应用于本页各谱表。结束留空时持续到下一设置或本页末。',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
              if (kind == EditKind.clef)
                choice('谱号', clef, {'G': '高音谱号', 'F': '低音谱号'}, (v) => clef = v),
              if (kind == EditKind.key)
                choice('调号升降数', fifths, {
                  for (int i = -7; i <= 7; i++)
                    i: i == 0 ? '无升降号' : '${i.abs()} 个${i > 0 ? "升" : "降"}号',
                }, (v) => fifths = v),
              if (kind == EditKind.key || kind == EditKind.clef)
                const Text('从该位置开始，持续到本谱表下一个同类事件或谱表末。'),
              if (kind == EditKind.pitch) field('实际音高，例如 F#4', pitch),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: submit, child: const Text('应用修改')),
      ],
    );
  }
}
