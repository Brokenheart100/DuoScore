import 'dart:convert';
import 'dart:io';

import 'package:duoscore/data/database/recognition_store.dart';
import 'package:duoscore/domain/library_repository.dart';
import 'package:duoscore/domain/models/music.dart';
import 'package:duoscore/domain/page_geometry.dart';
import 'package:duoscore/domain/recognition.dart';

Json fixtureHead(
  int id,
  Pt p, {
  int staff = 1,
  int? voice = 1,
  String pitch = 'B4',
  int? chord,
  double line = 0,
  double s = 6,
}) {
  final value = Pitch.parse(pitch);
  return {
    'id': '$id',
    'uid': 'n$id',
    'glyph': '$id',
    'staff': staff,
    'voice': voice,
    'system': 1,
    'measure': '1',
    'chord': chord,
    'step': letters[value.step],
    'octave': value.octave,
    'alter': value.alter,
    'clef': 'G',
    'line': line,
    'x': p.x,
    'y': p.y,
    'box': [p.x - .55 * s, p.y - .45 * s, 1.1 * s, .9 * s],
    'raw': [0, 0, 22, 18],
    'spacing': 20,
    'pitch': pitch,
  };
}

List<Json> reference(String root, String sample) {
  final notes =
      (jsonDecode(
                File('$root/test/fixtures/p0/$sample.json').readAsStringSync(),
              )['notes']
              as List)
          .cast<Json>();
  return [
    for (final n in notes)
      {
        ...fixtureHead(
          n['id'],
          Pt(n['x'], n['y']),
          staff: n['staff'],
          pitch: n['pitch'],
          s: (n['s'] as num).toDouble(),
          line: 4.0 - n['step'],
          voice: n['tag'] == 'voices' && n['step'] < 4 ? 2 : 1,
        ),
        'tag': n['tag'],
        'system': 1 + int.parse(n['group'].split('-')[0]),
        'clef': n['clef'],
        'chord': n['tag'] == 'chord' ? '${n["staff"]}/${n["x"]}' : null,
      },
  ];
}

Future<void> seed(
  RecognitionStore store,
  Score score,
  List<List<Json>> pages, {
  String job = 'seed',
}) async {
  final ids = [for (int i = 1; i <= pages.length; i++) i];
  await store.begin(score, job, ids, const RecognitionOptions(), 'test');
  for (final n in ids) {
    await store.claim(score.id, job, n);
    await store.commit(score, job, n, {
      'meta': {'page': n, 'sha256': score.digest},
      'identity': 'test',
      'mode': 'auto',
      'status': 'ok',
      'reason': 'font-hint',
      'decisionKey': job,
      'selected': 'Bravura',
      'trials': [
        {'request': 'Bravura', 'effective': 'Bravura'},
      ],
      'notes': pages[n - 1],
      'cache': <String, String>{},
    }, StopToken());
  }
  await store.finish(score.id, job, 'done');
}
