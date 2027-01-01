# 0.8.4 统一下方，八向避让

## 如何使用

新识别页面默认采用此策略。旧工程打开“排版”，选择“当前页”或“全谱”，在“位置偏好”选择“统一下方，八向避让”。旧工程保留已存参数和标注，应用排版后生效。启用“允许换边”才能使用全部八个方向。智能模式默认最大水平偏移为 10 pt，旧工程若保存了 2 pt，可按需调大。这个值是上限，实际移动还受相邻音符的间距限制。

## 排版规则

1. 按系统和谱表分别选一条下方基线。先尝试原字号，选择能容纳最多整列的位置，同分时选较近的一条。按数字中心对齐，升降号和八度点参与避让。和弦与同一时刻的多个声部按原谱符头从上到下排列，首音与单音对齐。
2. 所有谱表都保留好能放下的列后，仅对未放下的列尝试下、左下、右下、上、左上、右上、左、右。按偏离基线的距离、横移、换边和缩小代价择优。关闭换边后只用下方及两个下斜方向。
3. 整列移动，数字横移不跨过相邻起音中点。原谱、其他标注和人工定位或锁定的组都需避让。安全距离、字号下限或空间不允许时，保留疑点供手动调整。

## 本机回归

- [定向用例](../../test/below_first_test.dart)覆盖独立谱表、跨行复用谱表编号、和弦及八度点、下方预留优先、临近起音限制、禁止跨谱表寻找空白、关闭换边和各方向唯一开口。
- Flutter 全套 143 项通过，Python 21 项通过。Dart 静态分析无问题。
- 使用仓库九页合成样谱，分别对制谱参考与已有 Audiveris 识别记录排版。当前 P4 生成的参考用于校验本次输入，历史验收目录不变。每页重复排版三次，坐标和决策记录一致。按渲染像素核对原稿占用，未检测到覆盖。
- 制谱参考 1,136 列共 1,368 个标注。第一轮排入 1,124 列共 1,356 个标注，第二轮 12 列各一个标注均向右下避让。其余方向由唯一开口测试覆盖。该统计衡量排版，不代表音高识别准确率，也不覆盖个人曲谱。
- [本机九页对照报告](../../artifacts/below/index.html)和[多声部示例](../../artifacts/below/real/B-1/reference-view.png)存放在忽略的 artifacts 目录中。

## Windows 完整包

运行 `./tool/package-windows.ps1 -Offline -Verify`。0.8.4 压缩包及解压文件校验通过。清除子进程的引擎环境变量，PATH 仅保留 Windows 系统目录后，正式版打开三页样本并正常退出。使用相同运行库的验收版移动至另一中文目录后，Bravura、Leland、Primus 三页识别通过，共导出 306 个标注。校验了原件校验和、导出页数、页面尺寸和每页图像变化。该测试在开发机进行。

## 复现九页对照

在仓库根目录运行。预先依照 [P5 验收记录](P5.md)准备九页输入，将各页的 input.png、page.json、result.json 和 ink.bin 放入 artifacts/below/real 下对应样本目录。

~~~powershell
flutter test --no-pub --dart-define=P4_REPORT=artifacts/below test/annotations_test.dart
flutter test --no-pub --dart-define=P5_REPORT=artifacts/below --dart-define=P4_REPORT=artifacts/below tool/verification/p5_m3_test.dart
& ./tool/verification/p5_views.ps1 -Base artifacts/below/real
python -m tool.verification.p5_report artifacts/below
~~~
