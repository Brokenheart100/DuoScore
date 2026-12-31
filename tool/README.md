# P0 本机原型

[本次验收记录](../docs/verification/P0.md) · [交互样例](../artifacts/verification/P0/accept1/index.html) · [参考谱复核](../artifacts/verification/P0/accept1/review.html)

在 Windows PowerShell 从 DuoScore 根目录运行。原型使用 Python 3.14 和 JDK 25，独立于 P1 Flutter 工程。测试的 Audiveris 5.11.0 目录下需有 `app/audiveris.jar` 和同目录依赖。下面两行路径为这台机器已验证的本地安装位置，其他机器按实际修改。

```powershell
$env:AUDIVERIS_HOME = 'D:\Code\CSharp\MusicRecognition\.tools\audiveris\Audiveris'
$env:JAVA_HOME = 'D:\Code\CSharp\MusicRecognition\.tools\jdk25\jdk-25.0.4.1+1'
python -m pip install -r tool/requirements-p0.txt
```

## 识别自己的 PDF

```powershell
python -m tool.omr_probe test/fixtures/p0/mixed-book.pdf --page 1 --page 2 --override 2=Leland --cache artifacts/page-cache --output artifacts/my-first-run
```

替换输入路径即可识别其他本地 PDF。省略 `--page` 时处理所有页。默认 `--mode auto`，也可选 Bravura、Leland 或 Primus。单页 `--override 页号=模式` 优先。输出路径须为新的目录，避免覆盖既有证据。每次先编译 Java 扩展。完成后用浏览器打开目标目录的 `index.html`，无需服务器。预览含原谱图像，保存时按原稿的访问范围处理。

页目录包含输入图、页面元数据、分候选原始结果和统一的 `result.json`。仅识别失败时返回非零退出码，需复核的页仍可查看。编译或输入无效也会退出。原型用 4 倍页面点数渲染，主要面向普通尺寸的练习谱，批量实验不要同时用多个命令写同一输出目录。

## 复现本次验收

固定输入位于 [test/fixtures/p0](../test/fixtures/p0/)。保留现有 PDF 与参考记录。生成器使用外部引擎安装包内的字体，重新制样请在独立工作副本执行 `python -m tool.verification.fixtures dev` 和 `python -m tool.verification.fixtures`，并为新样本另存摘要。生成器不会读取 Audiveris 的识别结果。

```powershell
python -m pytest -q test/test_p0.py
python -m tool.verification.batch artifacts/calibration-new --dev --workers 3
./tool/verify-p0.ps1 -RunId rerun01 -Workers 4
```

脚本使用新目录，默认单个工作进程，可改为 1–4 个。P0 首轮逐条运行了脚本中的各模块，控制台原始输出另存于 `artifacts/accept1.log`。同一主机上并发时会增加 CPU 和内存占用。完整冷跑包含 97 次 JVM 启动。以下命令可直接复核已有输出，无需重复跑引擎。

```powershell
$out = 'artifacts/verification/P0/accept1'
python -m tool.verification.metrics $out
python -m tool.overlay_probe.render $out
python -m tool.verification.evidence $out
```

- `geometry` 从绘图指令和独立渲染核对参考记录，另做 D 页测试。`metrics` 只在评分阶段使用参考，输出每页匹配、阈值、错误及汇总。`cache` 从首轮自动结果预热缓存，不读取固定模式对照答案。
- `evidence` 检查固定模板、冷热跑、混合页和输出，生成不含预测值的 `review.html`。第一轮对照原稿确认或修改谱表、音高、中心、间距及和弦关系。第二轮再次逐音核查。使用“导出复核记录”保存进度，下一次可从“导入进度”继续。浏览器不自动保存。建议第一轮结束时单独保留一份记录。
- 导出后执行 `python -m tool.verification.evidence $out --review <复核记录路径>`，用实际路径替换尖括号部分。缺项和分歧写入 `review-status.json`，存在差异时中止，避免直接覆盖原始标签。复核人需确认遗漏与新增对象以及每组关联。程序不代签人工结论。
- `artifacts/`、`output/playwright/` 是本地证据目录，不进入版本控制。报告中引用的快照可从当前工作区打开。
