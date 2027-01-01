import 'dart:convert';

import '../../domain/recognition.dart';

const columns =
    'id system staff measure voice chord x y w h step octave alter shape grade line spacing stem rhythm glyph clef fifths accidental octaveShift';
const _events = '$columns clefId keyId tieFrom';
const _timeline = '$_events clefX visualClef visualX onset';

Candidate parseNotes(
  String text,
  Json meta, {
  bool hit = false,
  List<List<double>>? clefBoxes,
}) {
  const invalid = RecognitionFailure('output', '引擎结果损坏、字段缺失或符头坐标无效');
  try {
    final lines = const LineSplitter().convert(text);
    final first = lines.first.split('\t');
    final header = lines[1].replaceAll('\t', ' ');
    if (first.length != 2 ||
        first.last != '1' ||
        !families.contains(first.first) ||
        (header != columns && header != _events && header != _timeline) ||
        !lines.last.startsWith('END\t')) {
      throw invalid;
    }
    final keys = header.split(' ');
    final notes = <Json>[];
    final ids = <String>{};
    final scale = (meta['scale'] as num).toDouble();
    final pixels = meta['pixels'] as List;
    for (final line in lines.skip(2).take(lines.length - 3)) {
      final fields = line.split('\t');
      if (fields.first == 'CLEF') {
        final [x, y, w, h] = fields.skip(1).map(int.parse).toList();
        if (header != _timeline ||
            x < 0 ||
            y < 0 ||
            w <= 0 ||
            h <= 0 ||
            x + w > pixels[0] ||
            y + h > pixels[1]) {
          throw invalid;
        }
        clefBoxes?.add([
          (x + meta['origin'][0]) / scale,
          (y + meta['origin'][1]) / scale,
          w / scale,
          h / scale,
        ]);
        continue;
      }
      if (fields.length != keys.length) throw invalid;
      final n = Map<String, dynamic>.fromIterables(keys, fields);
      for (final key in const [
        'system',
        'staff',
        'voice',
        'chord',
        'octave',
        'alter',
        'spacing',
        'stem',
        'rhythm',
        'fifths',
      ]) {
        n[key] = n[key] == '' ? null : int.parse(n[key]);
      }
      for (final key in ['grade', 'line']) {
        n[key] = n[key] == '' ? null : double.parse(n[key]);
        if (n[key] != null && !n[key].isFinite) throw invalid;
      }
      final raw = [
        for (final key in ['x', 'y', 'w', 'h']) int.parse(n.remove(key)),
      ];
      final [x, y, w, h] = raw;
      if (scale <= 0 ||
          !scale.isFinite ||
          x < 0 ||
          y < 0 ||
          w <= 0 ||
          h <= 0 ||
          x + w > pixels[0] ||
          y + h > pixels[1] ||
          n['id'] == '' ||
          !ids.add(n['id']) ||
          n['system'] == null ||
          n['shape'] == '') {
        throw invalid;
      }
      final double left = (x + meta['origin'][0]) / scale,
          top = (y + meta['origin'][1]) / scale;
      final int? alter = n['alter'];
      if (alter != null && alter.abs() > 4) throw invalid;
      final step = n['step'] as String;
      final pitch = step.isNotEmpty && n['octave'] != null && alter != null
          ? '$step${(alter < 0 ? 'b' : '#') * alter.abs()}${n["octave"]}'
          : null;
      n.addAll({
        'x': left + w / 2 / scale,
        'y': top + h / 2 / scale,
        'raw': raw,
        'box': [left, top, w / scale, h / scale],
        'page': meta['page'],
        'pitch': pitch,
        'uid': '${meta["sha256"]}:${meta["page"]}:${first.first}:${n["id"]}',
      });
      n['unknown'] = [
        for (final key in [
          'staff',
          'chord',
          'measure',
          'voice',
          'pitch',
          'clef',
          'fifths',
        ])
          if (n[key] == null || n[key] == '') key,
        if (n['octaveShift'] == 'conflict') 'octaveShift',
      ];
      if (header == _timeline) {
        for (final field in ['clefX', 'visualX']) {
          final value = n[field];
          n[field] = value == ''
              ? null
              : (int.parse(value) + meta['origin'][0]) / scale;
          if (n[field] != null && n[field] > n['x'] + 1 / scale) {
            throw invalid;
          }
        }
        if (!const ['', 'G', 'F'].contains(n['visualClef']) ||
            (n['visualX'] == null) != (n['visualClef'] == '')) {
          throw invalid;
        }
      }
      _clefEvidence(n, meta, scale);
      notes.add(n);
    }
    if (lines.last != 'END\t${notes.length}') throw invalid;
    if (notes.isEmpty) throw const RecognitionFailure('empty', '未检出符头');
    return (notes: notes, effective: first.first, hit: hit);
  } on RecognitionFailure {
    rethrow;
  } catch (_) {
    throw invalid;
  }
}

// Match SMuFL origins on the second/fourth line against the local
// staff centre. A rotation, competing origins or a weak fit gives no vote.
void _clefEvidence(Json n, Json meta, double scale) {
  if (n['line'] == null ||
      n['spacing'] == null ||
      n['staff'] == null ||
      meta['rotation'] != 0) {
    return;
  }
  final double s = n['spacing'] / scale;
  final double centre = n['y'] - n['line'] * s / 2;
  final matches = <List>[];
  for (final c in (meta['clefs'] as List? ?? const []).cast<List>()) {
    if (c[1] > n['x'] ||
        (centre + (c[0] == 'G' ? s : -s) - c[2]).abs() > .32 * s) {
      continue;
    }
    matches.add(c);
  }
  matches.sort((a, b) => (b[1] as num).compareTo(a[1]));
  if (matches.isEmpty) return;
  final closest = matches.first;
  if (matches.any((c) => closest[1] - c[1] < s && c[0] != closest[0])) return;
  n['pdfClef'] = closest[0];
  n['pdfClefX'] = closest[1];
}
