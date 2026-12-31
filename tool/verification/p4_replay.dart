import 'dart:convert';
import 'dart:io';

import 'package:duoscore/domain/engines/layout/annotations.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';

/// Reuse a P3 engine run without changing its inputs or its evidence.
void main(List<String> args) {
  final output = Directory(args[1])..createSync(recursive: true);
  for (final sample in ['A1-1', 'A2-1', 'B-1', 'B-2', 'B-3']) {
    final folder = '${args.first}/$sample';
    final raw = jsonDecode(File('$folder/result.json').readAsStringSync());
    final saved =
        jsonDecode(File('$folder/music.json').readAsStringSync()) as Map;
    final size = raw['meta']['size'];
    final notes = scoreMusic([for (final h in raw['notes']) Head(h)], []);
    final marks = layoutNotes(
      notes,
      (size[0] as num).toDouble(),
      (size[1] as num).toDouble(),
    );
    final byId = {for (final m in marks) m.id: m};
    final ids = saved.keys.where((id) => saved[id]['digit'] != null).toSet();
    final sources = marks.expand((m) => m.aliases).toList();
    if (byId.length != marks.length ||
        sources.length != ids.length ||
        !sources.toSet().containsAll(ids)) {
      throw StateError('$sample missing or duplicate reference');
    }
    for (final m in marks) {
      if (jsonEncode(saved[m.id]['digit']) !=
              jsonEncode(m.glyph.digit.toJson()) ||
          hitTestMarks(marks, m.center)?.id != m.id) {
        throw StateError('$sample: ${m.id} mismatched glyph or hit');
      }
    }
    final groups = <String, List<Mark>>{};
    for (final m in marks) {
      (groups[m.group] ??= []).add(m);
    }
    for (final members in groups.values) {
      for (int i = 1; i < members.length; i++) {
        final prior = members[i - 1];
        final next = members[i];
        if (prior.bounds.bottom > next.bounds.top ||
            Pitch.parse(prior.pitch).chromatic <
                Pitch.parse(next.pitch).chromatic) {
          throw StateError('$sample: ${next.group} invalid order');
        }
      }
    }
    File('${output.path}/$sample.json').writeAsStringSync(jsonEncode(marks));
    stdout.writeln(
      '$sample: ${notes.length} raw, ${ids.length} eligible, ${marks.length} marks, ${groups.values.where((g) => g.length > 1).length} chords',
    );
  }
}
