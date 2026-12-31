import 'dart:io';
import 'dart:convert';

import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/use_cases/score_music.dart';

void main(List<String> args) {
  for (final dir in Directory(args.single).listSync().whereType<Directory>()) {
    final file = File('${dir.path}/result.json');
    if (!file.existsSync()) continue;
    final raw = jsonDecode(file.readAsStringSync());
    final heads = [for (final n in raw['notes']) Head(n)];
    final notes = scoreMusic(heads, []);
    final custom = scoreMusic(heads, [
      const MusicEdit.naming(1, Naming.custom('G4')),
    ]);
    File('${dir.path}/music.json').writeAsStringSync(
      jsonEncode({
        for (final (i, n) in notes.indexed)
          n.head.id: {...n.toJson(), 'G4': custom[i].digit?.toJson()},
      }),
    );
  }
}
