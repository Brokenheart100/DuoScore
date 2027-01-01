import 'package:duoscore/domain/recognition_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  JobProgress job(int number, int completed, int total, String stage) =>
      JobProgress('ws', number, completed, total, stage);

  test('percentage follows page completion and the current stage', () {
    // Before any page finishes the stage estimate advances the bar so a
    // single-page job does not sit at 0% until it is already over.
    expect(job(0, 0, 1, '检查引擎').percent, 0);
    expect(job(1, 0, 1, '准备页面').percent, 10);
    expect(job(1, 0, 1, '渲染页面').percent, 20);
    expect(job(1, 0, 1, 'Bravura').percent, 40);
    expect(job(1, 0, 1, 'Leland').percent, 60);
    expect(job(1, 0, 1, 'Primus').percent, 80);
    expect(job(1, 0, 1, '提交识别结果').percent, 90);
    // Finished pages count as full units; the active page adds its stage.
    expect(job(2, 1, 4, '准备页面').fraction, closeTo(.275, 1e-9));
    expect(job(2, 1, 4, '准备页面').percent, 28);
    expect(job(3, 2, 4, 'Bravura').percent, 60);
    expect(job(4, 3, 4, '提交识别结果').percent, 98);
    // Once every page is committed the bar reads 100%.
    expect(job(1, 1, 1, '提交识别结果').fraction, 1);
    expect(job(1, 1, 1, '提交识别结果').percent, 100);
  });

  test('percentage stays inside 0..100 for unknown or out-of-range input', () {
    expect(job(0, 0, 0, '检查引擎').fraction, 0);
    expect(job(0, 0, 0, '检查引擎').percent, 0);
    expect(job(0, 0, -3, '检查引擎').percent, 0);
    // Unknown engine stages still advance the bar by the default share.
    expect(job(1, 0, 1, '自定义阶段').fraction, closeTo(.3, 1e-9));
    expect(job(1, 0, 1, '自定义阶段').percent, 30);
    expect(job(1, 99, 2, '准备页面').fraction, 1);
    expect(job(1, 99, 2, '准备页面').percent, 100);
    for (final stage in ['检查引擎', '准备页面', '渲染页面', '提交识别结果', '?']) {
      final value = job(1, 0, 3, stage).fraction;
      expect(value, inInclusiveRange(0, 1));
    }
  });
}
