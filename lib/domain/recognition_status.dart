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
}
