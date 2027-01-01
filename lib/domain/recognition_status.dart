import 'recognition.dart';

class RecognitionStatus {
  const RecognitionStatus(
    this.number,
    this.job,
    this.state,
    this.mode,
    this.selected,
    this.failure,
    this.reason,
    this.details,
    this.active,
    this.pending,
  );
  final int number;
  final String job, state, mode;
  final String? selected, failure, reason, active, pending;
  final Json details;
  bool get retryable => ['failed', 'interrupted', 'cancelled'].contains(state);
  String get label => switch (state) {
    'queued' => '排队中',
    'running' => '识别中',
    'ok' => '已完成',
    'blank' => '无谱',
    'review' => '待校对',
    'failed' => '失败',
    'interrupted' => '已中断',
    'cancelled' => '已取消',
    _ => state,
  };
}

class JobProgress {
  const JobProgress(
    this.workspace,
    this.number,
    this.completed,
    this.total,
    this.stage,
  );
  final String workspace, stage;
  final int number, completed, total;

  /// Estimated share of the current page already represented by [stage].
  ///
  /// The engine reports coarse steps rather than a continuous count, so the
  /// bar advances between page completions using these weights. The last
  /// weight stays below 1: a page only counts as complete once it has been
  /// committed and [completed] has advanced.
  static double _stageShare(String stage) => switch (stage) {
    '检查引擎' => 0,
    '准备页面' => .1,
    '渲染页面' => .2,
    'Bravura' => .4,
    'Leland' => .6,
    'Primus' => .8,
    '提交识别结果' => .9,
    _ => .3,
  };

  /// Overall progress in 0..1: finished pages count as a full unit each and
  /// the page in progress contributes its stage share.
  double get fraction {
    if (total <= 0) return 0;
    final done = completed.clamp(0, total).toInt();
    if (done >= total) return 1;
    return ((done + _stageShare(stage)) / total).clamp(0.0, 1.0).toDouble();
  }

  /// Whole percentage 0..100 shown by the recognition progress UI.
  int get percent => (fraction * 100).round();
}
