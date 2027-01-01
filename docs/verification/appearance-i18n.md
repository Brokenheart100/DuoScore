# 外观与语言验收记录（深色主题 + Slang 国际化）

**日期**　2026-12-31。**范围**　Windows 10 开发机、Release 构建、本机数据目录；对应 [ADR-0004](../decisions/0004-theme-and-i18n.md)。未在独立干净机或人工逐屏审校下验证。

## 自动检查

| 检查 | 结果 |
| --- | --- |
| `dart run slang` | 成功生成 `lib/i18n/translations.g.dart`、`translations_zh.g.dart`、`translations_en.g.dart`（10 个命名空间） |
| `dart run slang analyze --full --outdir=build/slang_analyze` | 缺键 en `{}`；未使用键 zh `{}`、en `{}`（清理未用键后） |
| `flutter analyze` | No issues found |
| `flutter test` | 121 passed（原有 114 + `test/appearance_i18n_test.dart` 7 个；含 `reader_test`、`log_viewer_test`、`logging_test` 等） |
| `flutter build windows --release` | 成功，`build/windows/x64/runner/Release/duoscore.exe` |

`test/appearance_i18n_test.dart` 覆盖：浅/深色 14 组文字与强调色对比度 ≥ 4.5（白纸保持 `#ffffff`）；`buildAppTheme` 的 `AppPalette`/`ColorScheme`/亮度/对话框表面；偏好解析、非法值回退、写入与恢复；全部 `*_zh.i18n.json` 与 `*_en.i18n.json` 键集合和非空值一致；`Problem`/`Digit`/`RecognitionStatus` 的 UI 标签 helper 在中文保持原文、英文正确翻译；`AppLocale` 与 Flutter 本地化代理支持 zh/en；真实 `DuoScore` 以深色英文启动，打开设置后切换为简体中文与浅色并写入偏好。

## 真实窗口验证

使用最新 Release 构建，`DUOSCORE_DATA_DIR` 指向临时目录 `build/appearance-verify`（应用偏好仍写入 `%APPDATA%/com.duoscore/duoscore/shared_preferences.json`，验证前备份、验证后恢复原内容）。操作系统为深色模式。通过 Win32 窗口截图、像素取样、偏好文件与 JSONL 日志核对；截图保存在 `artifacts/verification/appearance-i18n/`（Git 忽略）。

| 截图 | 操作与观察 |
| --- | --- |
| `01-library-system-dark-zh.png` | 首次启动：偏好无外观键 → `system` + `zh`；系统为深色，首页背景取样 `#0f1716`、主卡片 `#173029`；`app.settings_loaded` 记录 `theme_mode=system, locale=zh` |
| `02-settings-open.png` | 点击首页右上角滑杆图标，设置对话框打开；对话框表面 `#162422`，背景被遮罩 |
| `03-settings-light-zh.png` | 点击“浅色”：对话框及背景立即变浅色；表面 `#ffffff`；偏好写入 `appearance.themeMode=light` |
| `04-settings-light-en.png` | 点击“English”：对话框即时切换为 “Appearance & Language”；偏好写入 `appearance.locale=en` |
| `05-library-light-en.png` | 点击“Done”：首页浅色英文；背景 `#f7f9f8`、主卡片 `#e0f1ea`、主色 `#116b60` |
| `06-library-light-en-restarted.png` | 关闭并重启同一实例：`app.settings_loaded` 记录 `light`/`en`；首页仍浅色英文，像素与 `05` 同类 |
| `07-reader-light-en.png` | 带 `docs/sheets/Ninelie.pdf` 启动并打开成功（5 页，`library.open_succeeded`）；阅读器浅色英文，顶栏白色、画布 `#e2e8e8`、PDF 页面白色 |
| `08-reader-settings-light-en.png` | 在阅读器顶栏打开设置对话框（浅色英文）；确认阅读器入口可用 |
| `09-reader-settings-dark-en.png` | 在对话框中点击 “Dark”：即时切换深色；偏好写入 `appearance.themeMode=dark` |
| `10-reader-dark-en.png` | 点击 “Done”：阅读器深色英文；顶栏 `#162422`、画布 `#0b1110`、PDF 页面仍为白色 `#ffffff` |
| `11-reader-recognition-dark-en.png` | 打开识别面板：深色英文面板显示，主色 `#5fd6c2`，确认面板迁移后布局正常 |

验证后已关闭测试实例、恢复原 `shared_preferences.json`、删除 `build/appearance-verify` 与临时截图脚本；`artifacts/verification/appearance-i18n/` 下 11 张截图保留供人工复核。

## 兼容性核对

- 既有中文默认值保持不变：`reader_test` 的“打开 PDF 或工程”“适宽”“2 / 2”，`log_viewer_test` 的“运行日志”“DuoScore 运行日志”“返回”，`logging_test` 的日志与错误文本均通过。
- 集成脚本依赖的中文由模板保留：`谱表 $value`、`声部 $value`、`编辑 · 已选 $count`、`疑点 $current/$total`、`只看排版冲突 · $count`、`保存工程`/`导出` 等；`pdf_export.dart` 的预检警告（如 `第 4 页　未识别 1`）未改，仍为中文。
- 截图与交互使用本机窗口捕获（Win32/Pillow）；本轮未执行需要真实 Audiveris 与桌面的集成脚本，也未做独立干净机验证。

## 仍为中文或待后续处理

- 数据/领域层异常与诊断：`LibraryError.message`、`RecognitionFailure` / `RecognitionQueue.describe`（含写入 `recognition_pages.failure` 与归档清洗后的文本）、`pdf_export.dart` 预检警告、`Pitch.parse` 部分调用方、`page_mask.dart`/`music_model.dart` 的 `StateError`；英文界面在错误路径可能混有中文。
- `TalkerScreen` 内置按钮与日志正文保持英文/中文诊断；日志查看器只本地化标题与返回提示，固定深色。
- 领域枚举的 `.label` 仍是中文数据；UI 的 `Problem`、`RecognitionStatus`、`Digit.description` 主要显示位置已通过 `lib/ui/labels.dart` 映射，未知取值回退原文。
- 首页日期为 ISO 风格截断，未按语言格式化；未提供复数、RTL 或中英文以外语言。



<a id="ui-refresh-2027"></a>
## 界面现代化刷新验证（2027-01-01）

**范围**　Windows 10 开发机、Release 构建（`build/windows/x64/runner/Release/duoscore.exe`）、`DUOSCORE_DATA_DIR=build/ui-verify` 临时数据目录；截图在 `artifacts/verification/ui-refresh/`（Git 忽略），`before/` 为刷新前基线，`after-*.png` 为刷新后真实窗口截图（Win32 `PrintWindow`，1920×1080）。验证期间通过真实鼠标点击与按键操作应用，偏好文件为 `%APPDATA%/com.duoscore/duoscore/shared_preferences.json`；验证结束后恢复原偏好（`system`/`zh`）并清理临时目录与脚本。

| 检查 | 结果 |
| --- | --- |
| `dart run slang` | 成功生成（新增 `library.eyebrow`/`recentSubtitle`/`recentEmptyHint`/`privacyNote`、`settings.localHint`，中英文键一致） |
| `dart format`（改动 Dart 文件） | 0 changed |
| `flutter analyze` | No issues found |
| `flutter test` | 129 passed（含新增 `test/ui_refresh_test.dart` 4 项、`test/recognition_panel_test.dart` 1 项与扩展后的 `test/appearance_i18n_test.dart`） |
| `flutter build windows --release` | 成功，60s 内产出 Release 可执行文件 |

### 真实窗口观察

| 截图 | 场景与观察 |
| --- | --- |
| `after-01-library-dark.png` | 深色中文首页：环境光背景、渐变主卡片（`hero`→`heroEnd`）、eyebrow 徽标、大标题“打开一份乐谱”、主按钮与 `Ctrl + O` 键帽、最近打开卡片（NineIie.pdf 行，含本机副本与时间）。OCR 识别到“本地离线乐谱工作台”“打开一份乐谱”“打开 PDF 或工程”“最近打开”“从这里继续最近的乐谱”“乐谱与修改只保存在本机 · 支持离线使用”“运行日志”。 |
| `after-02-reader-dark.png` | 深色中文阅读器：顶栏 `_ToolGroup` 缩放/适页分组、文件名、识别 tonal 按钮与打开主按钮；左侧缩略图轨选中态；底栏翻页胶囊、缩放徽标、提示与保存状态胶囊；PDF 白纸保持 `#ffffff`，画布为 `canvas` 渐变。OCR 识别到“Ninelie.pdf”“59%”“识别乐谱”“打开”“上一页”“下一页”“疑点 0”“已在本机保存 · 未归档”。 |
| `after-04-reader-settings-light.png` | 在阅读器打开设置并点击“浅色”：对话框与背景即时变浅，偏好 `appearance.themeMode=light`；圆角对话框头部渐变、分组标签与底部“完成”按钮可见。 |
| `after-03-library-settings-dark-zh.png` | 在首页打开设置并点击“深色”：对话框与背景即时切换为深色，偏好 `appearance.themeMode=dark`；点击“完成”后对话框关闭，深色首页恢复。 |
| `after-05-reader-light-zh.png` | 关闭设置后的浅色中文阅读器：顶栏 `#ffffff`/浅色渐变、缩略图轨 `#f7f9f8`、画布 `#e5ebeb`、底栏白色；PDF 页面仍为 `#ffffff`。 |
| `after-06-library-light-zh.png` | 返回首页：浅色中文首页，渐变主卡片与最近打开列表（此时有两条历史记录）。 |
| `after-07-library-settings-light-en.png` | 首页打开设置并点击 “English”：对话框即时切换为 “Appearance & Language”，偏好 `appearance.locale=en`。 |
| `after-08-library-light-en.png` | 浅色英文首页：OCR 识别到 “Local offline sheet music studio”“Open a score”“Open PDF or project”“Recently opened”“Pick up where you left off”“Logs”等。 |
| `after-10-library-dark-en.png` | 重启前将偏好设为 `dark`/`en` 后重新启动：`app.settings_loaded` 记录 `theme_mode=dark, locale=en`，深色英文首页正常显示。 |
| `after-11-reader-dark-en.png` | 带 `docs/sheets/Ninelie.pdf` 启动：深色英文阅读器，OCR 识别到 “Recognize the score to show numbered notation”“Recognize score”“Open”“Review selected”“Saved locally · Not archived”等。 |

### 说明与限制

- 真实窗口自动化复测：在对话框内依次点击“深色”→“完成”后，`appearance.themeMode=dark` 写入，对话框关闭并回到深色首页；此前若干次点击未生效是自动化脚本使用了旧坐标/窗口未获得前台焦点，并非界面缺陷。阅读器内的“浅色”与首页内的“English”同样即时生效并持久化。
- 最近打开日期仍为 ISO 风格截断显示；`TalkerScreen` 内置按钮仍为英文且固定深色；英文界面下的数据层错误文本仍为中文（见上文）。
- 本轮未执行需要真实 Audiveris/虚拟打印机的 `integration_test/`，未做独立干净机验证。

### 回归修复：识别面板宽度约束（2027-01-01）

**现象**　用户报告点击阅读器顶栏“识别乐谱”后界面卡住/无响应；`%APPDATA%/com.duoscore/duoscore/logs/duoscore.log` 中该次会话（打开《Guren no Yumiya》10 页 PDF）只记录到 `library.open_succeeded`，没有 `recognition.started`，说明失败发生在打开面板的布局阶段而非识别任务。

**根因**　界面刷新把阅读器中的 `SizedBox(width: panel, child: …)` 替换为 `_SidePanel(child: …)`，但 `_SidePanel` 只加了描边与投影，没有把 `panel` 宽度传给子组件。`Row → Expanded → Row` 给未定宽面板的是无界宽度约束，`RecognitionPanel` 内部的 `Row/Expanded/ListView` 触发 `RenderFlex children have non-zero flex but incoming width constraints are unbounded` / `RenderBox was not laid out`；`EditPanel` 同样受影响。

**修复**　`lib/ui/features/editor/reader.dart`：`_SidePanel` 增加 `required this.width` 并设置 `Container(width: width, …)`；编辑与识别两处调用传入 `width: panel`（`min(322, 可用宽度 × 0.72)`）。面板底栏、缩略图轨与标注栏约束复核无其他同类回归。

**回归测试**　新增 `test/recognition_panel_test.dart`：真实 `WorkspaceDatabase(NativeDatabase.memory())` + `RecognitionStore` + `RecognitionQueue` + `DuoScore`，点击“识别乐谱”后断言无异常、`RecognitionPanel` 宽度约 322（扣除 1px 描边）、视口被压缩，并在 1440×900、1280×720、900×600、570×440、320×260、200×100 下均无异常；随后点击“收起识别面板”断言面板关闭。临时移除 `_SidePanel` 宽度后该测试以原始 `unbounded width constraints` 异常失败，恢复后通过。

**真实窗口复测**　重新 `flutter build windows --release` 后以临时数据目录启动 Release，打开同一份《Guren no Yumiya》PDF（复制为 ASCII 路径 `guren.pdf` 以排除命令行编码影响），真实点击“识别乐谱”：面板正常展开并显示范围/模板/参数/开始识别；点击“开始识别”后日志依次记录 `recognition.started`、`recognition.page_started`、`recognition.page_completed`（第 1 页完成，模板 Leland，446 个符头，状态 `review`，耗时约 45.6s）与 `recognition.finished`（`state=done, completed=1, failed=0`），进程保持 Responding，日志中无 Flutter 异常。截图：`artifacts/verification/ui-refresh/after-12-recognition-panel-dark.png`、`after-13-recognition-running-dark.png`、`after-14-recognition-done-dark.png`。验证后已关闭测试实例并清理 `build/ui-verify` 与临时脚本。

[ADR-0004](../decisions/0004-theme-and-i18n.md) · [架构第 8 节](../architecture.md#theming) · [README](../../README.md)
