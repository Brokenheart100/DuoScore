import '../models/music.dart';
import '../engines/geometry/clef.dart';
import '../engines/notation/notation.dart';

const _accidentals = {
  'SHARP': 1,
  'FLAT': -1,
  'NATURAL': 0,
  'DOUBLE_SHARP': 2,
  'DOUBLE_FLAT': -2,
};

class _Staff {
  final signs = ClefTimeline();
  Object? keyEvent;
  MusicEdit? clefEdit, keyEdit;
  int? bar;
  final accidentals = <int, ({int? voice, int? alter})>{};
}

/// Resolve a single published page in score order. No file or engine dependencies.
List<MusicalNote> scoreMusic(Iterable<Head> input, Iterable<MusicEdit> edits) {
  final heads = input.toList()
    ..sort((a, b) {
      final system = a.system.compareTo(b.system);
      if (system != 0) return system;
      final x = a.x.compareTo(b.x);
      return x != 0 ? x : a.id.compareTo(b.id);
    });
  final ids = {for (final h in heads) h.id: h};
  final changes = <String, MusicEdit>{};
  final names = <MusicEdit>[];
  for (final e in edits) {
    if (e.kind == EditKind.naming) {
      if (e.start! < 1 ||
          e.end != null && e.end! <= e.start! ||
          e.staff != null && e.staff! < 1) {
        throw const FormatException('请检查小节范围');
      }
      if (e.naming!.tonic != null) Pitch.parse(e.naming!.tonic!);
      names.add(e);
    } else {
      final h = ids[e.anchor];
      if (h == null) throw const FormatException('该音符已不在当前批次');
      if (e.kind == EditKind.pitch) {
        Pitch.parse(e.value!);
      } else if (h.staff == null ||
          (e.kind == EditKind.key && e.fifths!.abs() > 7) ||
          (e.kind == EditKind.clef && !centres.containsKey(e.value))) {
        throw const FormatException('请检查谱表、谱号和调号');
      }
      changes[e.id] = e;
    }
  }
  final states = <(int, int), _Staff>{};
  final bySource = <String, MusicalNote>{};
  final result = <MusicalNote>[];
  // Set corrections before evaluating simultaneous chord members.
  final atPosition = <Object, MusicEdit>{};
  for (final e in changes.values) {
    if (e.kind == EditKind.pitch) continue;
    final h = ids[e.anchor]!;
    atPosition[(h.system, h.staff, h.x, e.kind)] = e;
  }
  for (final h in heads) {
    final d = h.data;
    final st = h.staff == null
        ? _Staff()
        : states.putIfAbsent((h.system, h.staff!), _Staff.new);
    final problems = <Problem>{};
    if (h.staff == null) problems.add(Problem.unknownStaff);
    if (h.voice == null) problems.add(Problem.unknownVoice);
    if (h.bar == null) problems.add(Problem.unknownMeasure);
    if ((d['grade'] ?? 1) < .7) problems.add(Problem.weak);
    final sign = st.signs.advance(h);
    if (sign.changed) st.clefEdit = null;
    final keyEvent = (h.fifths, d['keyId']);
    if (h.fifths != null && st.keyEvent != keyEvent) {
      st.keyEvent = keyEvent;
      st.keyEdit = null;
      st.accidentals.clear();
    }
    if (st.bar != h.bar || h.bar == null) {
      st.bar = h.bar;
      st.accidentals.clear();
    }
    st.clefEdit =
        atPosition[(h.system, h.staff, h.x, EditKind.clef)] ?? st.clefEdit;
    final keyEdit = atPosition[(h.system, h.staff, h.x, EditKind.key)];
    if (keyEdit != null && st.keyEdit != keyEdit) {
      st.keyEdit = keyEdit;
      st.accidentals.clear();
    }
    final key = st.keyEdit?.fifths ?? h.fifths;
    final clef = st.clefEdit?.value ?? sign.clef;
    if (clef == null) problems.add(Problem.unknownClef);
    if (sign.conflict && st.clefEdit == null) {
      problems.add(Problem.clefConflict);
    }
    final geometric = geometricDegree(clef, h.line);
    final offGrid = h.line != null && (h.line! - h.line!.round()).abs() > .35;
    if (offGrid) problems.add(Problem.offGrid);
    final shift = int.tryParse('${d["octaveShift"]}') ?? 0;
    final alreadyShifted = d['shiftResolved'] == true;
    final invalidShift =
        (d['octaveShift'] ?? '') != '' &&
        (int.tryParse('${d["octaveShift"]}') == null || shift.abs() > 3);
    if (invalidShift) problems.add(Problem.shift);
    final raw = h.degree;
    final written = raw == null ? null : raw - (alreadyShifted ? 7 * shift : 0);
    final manual = changes['pitch:${h.id}'];
    // The measure builder may still have exported a pitch under the old clef.
    final corrected = st.clefEdit != null || sign.corrected;
    if (!corrected &&
        manual == null &&
        geometric != null &&
        written != null &&
        written != geometric) {
      problems.add(Problem.geometry);
    }
    final recalc =
        corrected ||
        (sign.positioned && !offGrid && problems.contains(Problem.geometry));
    final degree = recalc
        ? (offGrid ? null : geometric)
        : written ?? (offGrid ? null : geometric);
    Pitch? pitch;
    final tie = d['tieFrom']?.toString() ?? '';
    final linked = bySource[tie];
    if (tie.isNotEmpty) {
      if (linked?.pitch == null) {
        problems.add(Problem.tie);
      } else {
        if (linked!.head.staff != h.staff) problems.add(Problem.ambiguousStaff);
        if (linked.head.voice != h.voice) problems.add(Problem.ambiguousVoice);
        pitch = linked.pitch;
      }
    }
    if (pitch == null && degree != null && !invalidShift) {
      final mark = d['accidental'] ?? '';
      final explicit = _accidentals[mark];
      if (mark != '') {
        st.accidentals[degree] = (voice: h.voice, alter: explicit);
      }
      final prior = st.accidentals[degree];
      if (prior != null && prior.voice != h.voice) {
        problems.add(Problem.ambiguousVoice);
      }
      final resolved =
          d['alter'] != null &&
          d['alterResolved'] != false &&
          st.keyEdit == null &&
          !recalc;
      int? alter;
      if (prior != null && prior.alter == null ||
          key != null && key.abs() > 7) {
        problems.add(Problem.accidental);
      } else if (resolved) {
        alter = d['alter'];
        if (prior != null && prior.alter != alter) {
          problems.add(Problem.accidental);
        }
      } else if (prior != null) {
        alter = prior.alter;
      } else if (key != null) {
        alter = keyAlter(degree % 7, key);
      } else if (recalc && d['alter'] == 0 && d['alterResolved'] != false) {
        alter = 0;
      } else {
        problems.add(Problem.accidental);
      }
      if (alter != null) pitch = Pitch(degree, alter).shift(shift);
    }
    if (d['manualPitch'] != null) pitch = Pitch.parse(d['manualPitch']);
    if (manual != null) pitch = Pitch.parse(manual.value!);
    if (pitch == null) problems.add(Problem.unknownPitch);
    MusicEdit? region;
    if (h.bar != null) {
      for (final e in names) {
        if (e.staff != null && e.staff != h.staff || e.start! > h.bar!) {
          continue;
        }
        if (region == null ||
            e.start! > region.start! ||
            e.start == region.start && e.staff != null) {
          region = e;
        }
      }
      if (region?.end != null && h.bar! >= region!.end!) region = null;
    }
    final naming = region?.naming ?? const Naming.fixed();
    final invalidTonic =
        naming.mode == Singing.movable && !tonics(key).contains(naming.tonic);
    if (invalidTonic) problems.add(Problem.tonality);
    final digit = pitch == null || invalidTonic ? null : convert(pitch, naming);
    if (digit != null && digit.alter.abs() > 1) {
      problems.add(Problem.complexAlter);
    }
    final note = MusicalNote(h, pitch, digit, clef, key, naming, problems, [
      for (final change in [st.clefEdit, st.keyEdit, manual, region])
        if (change != null) change.id,
    ]);
    bySource[h.source] = note;
    result.add(note);
  }
  return List.unmodifiable(result);
}
