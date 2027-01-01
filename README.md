# DuoScore

[![CI](https://github.com/Brokenheart100/DuoScore/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Brokenheart100/DuoScore/actions/workflows/ci.yml) [![Release](https://github.com/Brokenheart100/DuoScore/actions/workflows/release.yml/badge.svg)](https://github.com/Brokenheart100/DuoScore/actions/workflows/release.yml)

Windows 版五线谱 PDF 阅读器。支持本机 Audiveris 后台识别、三种符头模板选择、断点恢复、音高校对与简谱转换。支持在原谱上查看简谱、对照符头和逐项校对疑点。支持自动避让、局部重排、人工编辑、撤销重做和重识别合并。可保存可移植工程，并在原谱上导出矢量简谱。

## Windows x64 完整包

[下载本机生成的 DuoScore 0.8.5 完整包](artifacts/portable/DuoScore-0.8.5-Windows-x64-Portable.zip) · [启动与换机说明](docs/portable.md)

完整解压，双击 `duoscore.exe`，打开 PDF 后直接点击“识别乐谱”。Audiveris、JDK、Python、PyMuPDF、fontTools 和 VC++ 运行库已随包提供。无需配置 PATH 或引擎设置。工作区仍保存在当前 Windows 用户目录。

0.8.5 用[同页谱号和矢量轮廓](docs/verification/clef-columns.md#085-行中小谱号补查)补查行中换号。旧批次要重新识别相应页面。若已有新批次待校对，选择“采用新批次”，检查手动编辑的合并预览后再确认。

0.8.4 默认[统一下方，八向避让](docs/verification/below-first.md)。先把每个谱表的简谱数字对齐到各自下方，遇到阻挡再移动受影响的整列。旧工程可打开“排版”，选择“当前页”或“全谱”后应用。人工定位和锁定的标注保持原位。

0.8.3 在符头框显示时用紫色框标出谱号，包括行末预告谱号。旧批次按已有坐标补画，缺框时请重新识别该页。谱号框仅用于屏幕核对，不写入导出的 PDF。

0.8.2 增加[行中换谱号和多声部纵排](docs/verification/clef-columns.md)。旧工程需要对相关页面重新识别才能补充新的谱号与起音证据。已有人工编辑时，先核对合并预览。

[P8 验收结果](docs/verification/P8.md) · [独立验收包说明](docs/verification/P8-field.md) · [旧版外置引擎配置](docs/offline.md)。验收工具与完整包分别构建。ZIP 和本地测试数据不纳入 Git，克隆后按下方步骤生成。

## 运行

在配有 Flutter 及 Visual Studio C++ 桌面工具链的 Windows 开发机上，从项目根目录执行以下命令。

```powershell
flutter pub get
dart run build_runner build
flutter run -d windows
```

普通开发构建使用 `flutter build windows --release`，需要外置引擎。运行 `build/windows/x64/runner/Release/duoscore.exe`，保留同目录下的 DLL 和 data 文件夹。也可将一份 PDF 或 .duoscore 工程路径作为第一个参数传入。

## 从源码构建完整包

构建机需安装 Flutter、Visual Studio 的 C++ 桌面开发组件、Audiveris 5.11.0 Windows x64、Temurin JDK 25 x64、Python 3.14 x64。使用安装了 PyMuPDF 2.3 和 fontTools 4.62.1 的 Python，支持独立虚拟环境。以下示例路径由构建者替换，终端用户无需执行。

```powershell
.\tool\package-windows.ps1 -AudiverisHome 'D:\Tools\Audiveris' -Jdk 'D:\Tools\jdk-25' -Python 'D:\Tools\py\Scripts\python.exe' -Verify
```

也可提供 AUDIVERIS_HOME、JAVA_HOME、DUOSCORE_PYTHON。-Offline 仅从本机缓存解析 Flutter 依赖。构建脚本通过 vswhere 定位 x64 CRT，也可用 -Crt 指定 Visual Studio 的 Microsoft.VC*.CRT 目录。产物位于 `artifacts/portable`，包含 ZIP 和同名 JSON 摘要清单。-Verify 额外在中文路径复测，需在构建机留出解压空间。公开分发前另行核实第三方组件许可。

## 持续集成与发布

- GitHub Actions 持续集成（[ci.yml](.github/workflows/ci.yml)）：推送 `main` 或提交 Pull Request 时，在 Windows x64 上检查生成代码一致性、Dart 格式、`flutter analyze`、Flutter 测试、Python 测试与 Windows Release 构建，并上传仅应用包 artifact。
- 持续发布（[release.yml](.github/workflows/release.yml)）：推送 `v*` 标签或手动触发时，构建完整便携包（自动下载并校验 Audiveris 5.11.0、Temurin JDK 25.0.4.1+1、Python 3.14、PyMuPDF 2.3、fontTools 4.62.1 与 x64 CRT）与仅应用包，生成 SHA-256 校验和并发布到 GitHub Releases；支持 `draft=true` 先创建草稿验收。
- 手动触发草稿：`gh workflow run release.yml -f tag=v0.8.2 -f draft=true`。发布标签必须与 `pubspec.yaml` 版本一致（当前为 `v0.8.2` 或 `v0.8.2-*`）。
- 工作流细节、固定运行时哈希、权限与限制见 [CI/CD 说明](docs/ci.md)，本次实际运行记录见 [CI/CD 验收记录](docs/verification/ci.md)。

## 阅读

- 按 Ctrl+O 或点击“打开 PDF 或工程”导入。每次导入新建本机工作区，点击左上角 DuoScore 返回最近列表可继续打开已有副本。
- 点击缩略图，或按左右键、Page Up、Page Down、Home、End 翻页。
- 用 Ctrl+滚轮围绕指针缩放，拖动空白处平移；直接按住简谱数字拖动即可移动它，松手提交一次，无需先进入“编辑标注”。工具栏可选适页、适宽和指定比例。F8 切换五个调试十字，点击页面查看坐标。
- 工作区保存在 `%APPDATA%\com.duoscore\duoscore`，包含数据库与原稿副本。请一起备份。

## 识别

1. 打开 PDF 后点击顶部“识别乐谱”。完整包显示“内置引擎”，直接开始识别。仅在无内置引擎的开发构建中，通过齿轮指定 Audiveris 根目录、JDK 根目录和 Python 解释器。
2. 选择当前页、全部或页码范围，例如 `1,3-5`。模板默认为自动。指定页可覆盖工程模板，选择“跟随工程”可撤销覆盖。点击“开始识别”后可收起面板继续阅读。识别进度以百分比显示：右侧面板顶部用大号数字显示总进度（如 `40%`），旁边的细进度条按同一比例填充，并保留当前页/阶段与已完成页数；顶栏识别按钮同步显示“识别中 40%”。引擎按页和阶段回报，尚未完成任何页时按当前阶段估算进度，已完成的页计入 100%，全部页提交后显示 `100%`。
3. 查看逐页结果，展开模板行可查看实际生效值和评分。打开识别面板或按 F8 后，点击符头框会在右侧栏的“音高校对”页签中显示该符头的位置、音高、谱表、小节、声部和稳定 ID。若已有旧批次，点击“采用新批次”后才切换。
4. 取消或意外中断后，重新进入该工作区的识别面板，点击“恢复中断任务”。失败页有单独的重试按钮。原稿、识别文件、日志和数据库保存在本机应用支持目录中。工作区升级到 v7 时会保留原版本（v1–v6）的备份，降级前请使用备份。

## 查看简谱

- 识别成功后自动叠加数字。数字上、下的点表示相对参考音的八度。和弦纵向排列，高音在上。未能确定音高或唱名的符头仍可从疑点定位。
- 鼠标移到数字或符头上，两个位置会一起高亮。点击选中后可用“校对所选”在右侧栏的“音高校对”页签中查看并修改该音符。画布获得焦点时按 Tab 或 Shift+Tab 切换标注。
- 按住 V 或鼠标按住“原谱”查看原稿，松开恢复。谱表与已知声部筛选可组合，翻页后清除。配色按工作区保存，未指定演奏手时沿用谱表色。
- 按 F3 或 Shift+F3 前后定位全谱疑点。定位会清除筛选、切页并居中放大，工具栏显示原因。校正后重新计算疑点。

## 自适应排版

1. 新识别的页面自动避开谱线、符干、弧线、文字和已有数字。旧工作区保留原布局，点击“排版”，选择“当前页”或“全谱”并应用即可更新，无需再次运行 Audiveris。
2. 选中标注后还可选择“所选组”或“所在小节”。切换范围时载入已保存的参数。整页和全谱应用会统一所选页面中可重排组的设置。全谱只处理已发布的识别结果。
3. 目标字号留空时跟随局部谱线间距。可修改位置偏好、最小字号、安全距离和最大水平偏移，并决定能否缩小或换边。所有距离使用 PDF 点，缩放视图不改变排版。
4. 放不下的数字保留为待处理项。点击“疑点” → “只看排版冲突”，选择一项定位到原符头。点击“调整排版”，可清空过大的目标字号或允许换边后再应用。手动定位和锁定的标注受保护。

## 音高校对

1. 音高校对不再单独弹出窗口，而是阅读器右侧“简谱修改”栏中的“音高校对”页签：点击页签即可查看整页音符，点击标注栏的“校对所选”会定位到所选音符；在识别面板打开或按 F8 显示符头框时，点击原谱上的符头框也会直接切到该音符。列表可筛选疑点，下方显示识别值、实际音高和简谱数字，以及该符头的模板、可信度、符头框、谱号证据与批次等详情（原“符头详情”弹窗已并入此处）。数字旁的“上 1 点”或“下 1 点”表示相对参考音的八度组。
2. 点击“调整唱名或音高”。默认固定调以 C4 为 1。首调需要确认调性，调号未知时可先修正调号，或在自定义调直接输入参考音，例如 G4、Bb3。唱名按本页小节设置，结束小节包含在内，留空则到下一设置或页末。
3. 谱号和调号从所选位置起影响本谱表，止于下一同类事件。实际音高只改选中音符，延音跟随起音。修改立即保存在当前识别批次，选中受影响的音符可移除修正。切换唱名无需重新识别。
4. 旧工作区会从已有数据推导数字。要使用新增的 PDF 谱号证据和延音来源，请重新识别旧页面并确认采用新批次。采用新批次前先核对合并预览。

## 编辑标注

识别完成后，阅读器右侧会出现常驻的“简谱修改”栏，顶部有“简谱”和“音高校对”两个页签。**简谱**页签：未选中标注时显示提示，可用栏内“编辑标注”开启画布编辑；在原谱上点选数字或符头后，可直接在此修改简谱的**数字 1–7、升降号、八度点**与“恢复唱名”，以及**实际音高的升八度 / 降八度**，每次点击即保存并可撤销。**音高校对**页签：在栏内列出本页符头、显示所选音符的识别值与依据，并通过“调整唱名或音高”修改唱名、谱号、调号或实际音高；原“音高校对”和“符头详情”两个弹窗已合并到这里，不再单独弹出。底部“更多编辑…”打开完整编辑面板（排版、样式、合并/拆分等）；关闭该面板后回到简谱修改栏；顶部编辑图标与“收起简谱栏 / 展开简谱栏”只保留一个入口。窗口宽度不足 960 时“简谱”页签的快捷栏自动隐藏；在更窄的窗口（≥ 720）通过“校对所选”或符头框显式打开“音高校对”页签时仍可显示，更窄时会提示先加宽窗口。

识别完成后，点击顶部识别按钮旁的“编辑标注”图标打开右侧面板。在原稿上点选符头或数字，按 Ctrl 或 Shift 加选，拖动空白处框选。Ctrl+A 选择本页当前筛选范围。可水平或垂直对齐、等距分布、合并或拆分标注组。合并只调整显示分组，保留音乐声部。

- 拖动简谱数字可自由移动到任意位置（不吸附到其他符头或网格），松手提交一次；阅读时无需开启编辑模式，按住任意数字即可拖动。吸附默认关闭，需要精确对齐时可在编辑面板打开“吸附”开关。方向键微调 0.5 pt，Shift+方向键移动 5 pt，按住空格拖动平移。选“自动位置”清除手动坐标；锁定后不再响应拖动。重叠或越界时查看右侧提示。
- 按 1–7 或选八度点只改变显示。“恢复唱名”清除显示覆盖。“升八度”“降八度”修改实际音高。点击“补漏”后点遗漏的符头并输入音高。程序参考最近符头的谱表、小节和声部。按 Esc 取消补漏。
- 手动设置演奏手后在上方配色菜单选择“演奏手配色”。在右侧选择样式范围，可更改字体、字号、粗细、颜色、透明度和组内间距。点击“恢复继承”清除单项或全部覆盖。保存的预设在当前工作区可复用。
- Ctrl+L 锁定或解锁，Delete 删除，Ctrl+Z 撤销，Ctrl+Y 重做。锁定后保留当时的样式、内容和位置。点击“自动位置”前需先解锁。每次成功提交后自动保存到本机。撤销栈只在当前应用会话有效。
- 重新识别后，在识别面板点击“采用新批次”查看预览，取消不会切换。确认后未匹配修改列在编辑面板。可选中原页的未修改符头并点击“改绑所选”，也可独立找回或明确放弃。

## 保存工程与导出

- 在顶部保存菜单中选择“保存工程”或按 Ctrl+S。首次保存选择文件位置，之后保存会在同目录保留上一次有效版本的 `.duoscore.bak`。按 Ctrl+Shift+S 可另存。底栏区分“已在本机保存 · 未归档”和“已写入工程文件”。
- 复制 `.duoscore` 即可转移原稿、识别结果、人工修改、模板和样式。打开工程不需要原来的 PDF 或识别引擎。当前单包上限 256 MiB、5000 页。备份可用 Ctrl+O 打开，恢复后另存到新文件。
- 异常退出后，在“最近打开”中继续本机版本。若打开的工程和本机未归档版本冲突，选择“另开工程副本”可保留两份。其他程序改过磁盘文件时请另存。
- 按 Ctrl+E 导出。先检查逐页提示，选择“返回处理”或“按当前内容继续”。预览支持翻页和缩放，确认后另选 PDF 文件名。导出遵循谱表和声部筛选，保留未识别页，忽略调试框、选框和高亮。导出不会将工程标记为已归档。
- 完整包直接使用内置 Python 导出。使用 Segoe UI、Georgia 或 Consolas 字形时，Windows 需提供对应字体。外置引擎版请按离线配置说明准备 PyMuPDF 和 fontTools。工程读写本身无需 Python。

## 外观与语言

- 应用左侧有一条可折叠的导航栏（leftbar）：展开时显示品牌、导航（首页、打开乐谱）、当前乐谱、运行日志与外观入口；点击标题右侧箭头折叠为仅图标窄栏，窄窗口下自动折叠，宽度不足 320 时隐藏。首页与阅读器共用这条侧栏，日志与外观入口因此始终可用；也可在左侧栏点击“外观”打开“外观与语言”。阅读器顶栏不再重复返回/缩略图开关：返回首页用侧栏“首页”，缩略图轨由标题行右侧的小图标收起，收起后可在底栏用同一图标恢复。
- 主题可选“跟随系统”“浅色”“深色”；语言可选“简体中文”“English”。更改立即生效并保存在本机，下次启动自动恢复。默认主题跟随 Windows，默认语言为简体中文。
- 原谱页面始终为白纸，标注颜色、符头框和画布上的坐标标记不随主题翻转；工具栏、面板、对话框和空白背景随主题变化。日志查看器保持深色控制台风格。
- 界面采用圆角卡片与分组工具条：首页以渐变主视觉突出“打开乐谱”，最近打开以带图标、时间和箭头的卡片列表呈现；阅读器顶栏按缩放、适页、识别与打开分组，底栏集中翻页、缩放与保存状态，设置对话框分组展示主题、语言与本地保存提示。
- 部分底层错误信息、领域枚举名称、识别引擎诊断和运行日志正文仍为中文；英文界面可完整浏览主要流程与操作，详见 [ADR-0004](docs/decisions/0004-theme-and-i18n.md) 与[验收记录](docs/verification/appearance-i18n.md)。

## 运行日志

应用使用 Talker 记录启动、打开、识别、保存、导出、渲染和未捕获错误。日志只写本机，不记录原谱内容或工程数据，也不会随 `.duoscore` 工程导出。

- 应用内查看：首页右上角“运行日志”，或阅读器顶栏的日志图标（窗口较窄时回首页打开）。打开后可搜索、按类别筛选、复制或分享本次运行的日志（保留最近 2000 条）。
- 日志文件：默认位于 `%APPDATA%\com.duoscore\duoscore\logs\duoscore.log`；设置过 `DUOSCORE_DATA_DIR` 时位于该目录下的 `logs`。每行一条 JSON，按 2 MiB 轮转并保留 `duoscore.log.1`–`duoscore.log.4`，重启后追加，便于排查上一次启动的问题。
- 排障示例：在 PowerShell 执行 `Get-Content "$env:APPDATA\com.duoscore\duoscore\logs\duoscore.log" -Tail 20`。每条记录包含 `event`、`level`、`session`、`message`；识别任务用 `job` 关联各页，打开/保存/导出用 `op` 关联起止事件，错误附带 `error`、`error_type`、`stack` 和耗时字段。
- 应用内列表只显示本次运行的内存历史；跨启动记录和完整 JSONL 请直接读取日志文件。日志格式、事件清单和写入失败边界见[技术架构](docs/architecture.md#logging)和 [ADR-0003](docs/decisions/0003-talker-logging.md)。

## 验收

P7 配置 AUDIVERIS_HOME、JAVA_HOME、DUOSCORE_PYTHON，安装 `tool/requirements-p0.txt` 的验证依赖并启用 Microsoft Print to PDF 后执行 `.\tool\verify-p7.ps1 -Offline -UseLocalDefaults`。只使用虚拟打印机。详见 [P7 验收记录](docs/verification/P7.md)。

P6 配置 AUDIVERIS_HOME、JAVA_HOME、DUOSCORE_PYTHON 后运行 `.\tool\verify-p6.ps1 -Offline -UseLocalDefaults`。脚本依次运行 Flutter 测试、真实窗口、500 条强制退出恢复和双分辨率 Audiveris 识别。详见 [P6 验收记录](docs/verification/P6.md)。

P5 需要配置下述三项路径，安装 `tool/requirements-p0.txt` 的验证依赖，并将 FFmpeg 加入 PATH。在 PowerShell 执行 `.\tool\verify-p5.ps1 -Offline`。验证会启动真实 Windows 窗口和 Audiveris，保存 9 页排版对照和逐组评分。见 [P5 验收记录](docs/verification/P5.md)。

P4 配置本机 AUDIVERIS_HOME、JAVA_HOME、DUOSCORE_PYTHON 后运行 `.\tool\verify-p4.ps1 -Offline`。此处 Offline 仅要求 pub 从缓存解析依赖。见 [P4 验收记录](docs/verification/P4.md)。

Windows 识别进程断网复测使用 `.\tool\verify-p2-isolated.ps1`。脚本创建临时 AppContainer，不更改主机联网设置。每次运行会在本机验收目录内保留工具链副本和测试产物，需预留约 2 GB 磁盘空间。详细前置条件、适用范围和识别副产物限制见 [P2 网络隔离复测](docs/verification/P2-offline.md)。

设置 `AUDIVERIS_HOME`、`JAVA_HOME` 和 `DUOSCORE_PYTHON`，安装 `tool/requirements-p0.txt` 的验证依赖后运行 `.\tool\verify-p3.ps1`。它会构建 Windows 应用、运行自动化测试，在真实窗口校对并重新识别 5 页 PDF。详见 [P3 验收](docs/verification/P3.md)、[P2 记录](docs/verification/P2.md)、[P1 记录](docs/verification/P1.md)、[产品与架构](docs/README.md) 和 [P0 独立原型](tool/README.md)。
