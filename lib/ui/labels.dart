import '../domain/models/music.dart';
import '../i18n/translations.g.dart';

/// UI-side labels for domain enums. Domain values stay language-neutral
/// (enum names, pitches, digits); only their display text is localized here.
String problemLabel(Problem problem, Translations t) => switch (problem) {
  Problem.clefConflict => t.common.problem.clefConflict,
  Problem.unknownClef => t.common.problem.unknownClef,
  Problem.geometry => t.common.problem.geometry,
  Problem.offGrid => t.common.problem.offGrid,
  Problem.unknownVoice => t.common.problem.unknownVoice,
  Problem.unknownStaff => t.common.problem.unknownStaff,
  Problem.unknownMeasure => t.common.problem.unknownMeasure,
  Problem.accidental => t.common.problem.accidental,
  Problem.shift => t.common.problem.shift,
  Problem.tie => t.common.problem.tie,
  Problem.ambiguousStaff => t.common.problem.ambiguousStaff,
  Problem.ambiguousVoice => t.common.problem.ambiguousVoice,
  Problem.tonality => t.common.problem.tonality,
  Problem.unknownPitch => t.common.problem.unknownPitch,
  Problem.complexAlter => t.common.problem.complexAlter,
  Problem.weak => t.common.problem.weak,
  Problem.layoutInk => t.common.problem.layoutInk,
  Problem.layoutSpace => t.common.problem.layoutSpace,
  Problem.layoutLimit => t.common.problem.layoutLimit,
};

String digitLabel(Digit digit, Translations t) {
  if (digit.dots == 0) return digit.symbol;
  final n = digit.dots.abs();
  final tail = digit.dots > 0
      ? (n == 1 ? t.common.digit.aboveOne : t.common.digit.aboveMany(n: n))
      : (n == 1 ? t.common.digit.belowOne : t.common.digit.belowMany(n: n));
  return '${digit.symbol} · $tail';
}

String statusLabel(String state, Translations t) => switch (state) {
  'queued' => t.recognition.status.queued,
  'running' => t.recognition.status.running,
  'ok' => t.recognition.status.ok,
  'blank' => t.recognition.status.blank,
  'review' => t.recognition.status.review,
  'failed' => t.recognition.status.failed,
  'interrupted' => t.recognition.status.interrupted,
  'cancelled' => t.recognition.status.cancelled,
  _ => state,
};
