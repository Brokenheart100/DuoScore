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



<a id="leftbar-2027"></a>
## 左侧导航栏（leftbar）验证（2027-01-01）

**范围**　Windows 10 开发机、Release 构建；真实窗口截图（Win32 `PrintWindow`，1920×1080）保存在 `artifacts/verification/ui-refresh/after-15…18-*.png`。验证使用临时数据目录 `build/ui-verify`（验证后已删除）与复制到 ASCII 路径的《Guren no Yumiya》PDF；应用偏好保持 `system`/`zh`，测试实例已关闭。

**实现**　[lib/ui/features/leftbar.dart](../lib/ui/features/leftbar.dart) 的 `AppLeftBar` 作为应用级侧栏，由 [duoscore.dart](../lib/app/duoscore.dart) 置于首页与阅读器左侧；`lib/ui/features/library.dart` 与 `lib/ui/features/editor/reader.dart` 移除原先重复的顶栏品牌/日志/设置入口。新增 `leftbar` 翻译命名空间（中英文各 7 键：`navigation`/`home`/`open`/`current`/`collapse`/`expand`/`appearance`），`dart run slang` 重新生成。

| 检查 | 结果 |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 0 changed |
| `flutter analyze lib test` | No issues found |
| `flutter test` | 150 passed（含新增 `test/leftbar_test.dart` 4 项） |
| `flutter build windows --release` | 成功，`data/app.so` 重新产出 |

### 真实窗口观察

| 截图 | 场景与观察 |
| --- | --- |
| `after-17-leftbar-expanded-home-dark.png` | 深色中文首页 + 展开侧栏：顶部渐变品牌图标与“DuoScore”字标、折叠箭头；下方“导航”分组含“首页”（当前选中，薄荷底色）与“打开乐谱”；底部固定“运行日志”“外观”两项，带图标与文字。主内容区从侧栏右侧开始，首页不再重复品牌顶栏。OCR 识别到“导航”“首页”“打开乐谱”“运行日志”“外观”。 |
| `after-18-leftbar-reader-dark.png` | 阅读器 + 展开侧栏：导航下方出现“当前乐谱”分组，胶囊内显示 `guren`（文件名去扩展名），底部日志/外观入口保持可见；阅读器顶栏从返回首页箭头与缩略图开关开始，文件名 `guren.pdf` 与缩放、识别、打开等操作仍在。OCR 识别到“当前乐谱”“guren”“guren.pdf”“运行日志”“外观”。 |
| `after-15-leftbar-collapsed-dark.png` | 点击折叠箭头后：侧栏收缩为 72px 仅图标窄栏（实测边界 x≈119），品牌仅保留图标，导航/日志/外观为居中图标，主内容区左移约 152px；tooltip 仍提供“首页/打开乐谱/运行日志/外观与语言/展开侧边栏”等可访问名称（由 widget 测试验证）。 |
| `after-16-leftbar-home-dark.png` | 点击窄栏底部“外观”图标后打开“外观与语言”对话框；点击“运行日志”打开 Talker 日志查看器，返回箭头回到原页面。 |

### 交互验证

- 真实窗口中点击折叠箭头成功收起（侧栏 x 边界由 346 变为 119），点击窄栏顶部的展开箭头恢复展开（x 边界回到 346）。
- 真实窗口中在首页侧栏点击“运行日志”打开日志查看器，点击“外观”打开外观对话框；在阅读器截图中确认“当前乐谱”分组显示。
- `test/leftbar_test.dart` 覆盖：展开态品牌/导航/日志/外观入口与日志、设置往返；折叠后仅图标且 tooltip 可访问名称保留、可再次展开；阅读器中显示当前乐谱去扩展名标签与完整名 tooltip、点击“首页”返回库；窗口 800×600 强制折叠且无展开箭头，300×240 隐藏侧栏，恢复 1440×900 后重新展开，全程无布局异常。
- 开发过程中发现并修复的布局问题：窄宽度下品牌行与 `_RailItem` 文本行溢出（通过 `FittedBox` 缩放字标、按实际宽度切换图标态解决）、隐私说明在窄内容区溢出（改用 `Flexible` + 居中换行）、< 320px 时侧栏挤压内容（改为隐藏侧栏）。

**限制**　侧栏折叠状态仅保存在当前进程内（未持久化到偏好）；当前仅中文/英文两套文案；无键盘焦点循环或拖拽调宽。

## 左侧栏与阅读器控件去重（2027-01-01 追加）

**问题**　用户反馈“怎么有 2 个折叠按钮？”：截图显示左侧栏的 `«` 折叠箭头旁边，阅读器顶栏还并排放着返回箭头（`←`）与高亮的侧栏图标，视觉上像两个折叠/返回入口；缩略图开关也与左侧栏的折叠按钮容易混淆。

**调整**

- 阅读器顶栏移除返回首页箭头与缩略图开关（以及它们前面的分隔线），顶栏现在直接从文件名与缩放/适页工具开始；首页返回统一走左侧栏“首页”或品牌。`Reader` 不再需要 `onHome` 参数，`duoscore.dart` 的调用同步更新。
- 缩略图开关只保留一处语义：在缩略图轨标题行右侧（“页面 · N”旁）放一个 `view_carousel_outlined` 图标，点击收起缩略图轨；当缩略图轨收起且空间足够（`maxWidth - 侧栏宽度 ≥ 520`）时，底栏出现同一个图标的恢复按钮，点击重新展开。缩略图轨可见时底栏不显示该按钮。
- 左侧栏仍只有它自己的 `«`/`»` 折叠/展开箭头；阅读器顶栏不再有任何看起来像第二个折叠按钮的控件。

**验证**

| 检查 | 结果 |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 0 changed |
| `flutter analyze lib test` | No issues found |
| `flutter test` | 150 passed（`test/leftbar_test.dart` 新增断言：阅读器中 `收起侧边栏` 仅 1 个、`arrow_back_rounded` 不存在、`页面缩略图` 仅 1 个；点击后缩略图轨收起并只保留底栏恢复按钮，再点击恢复） |
| `flutter build windows --release` | 成功（`data/app.so` 于 15:22:24 重新产出） |
| 真实窗口 | 见下表 |

| 截图 | 观察 |
| --- | --- |
| `after-19-reader-single-controls-dark.png` | 阅读器顶栏左侧直接是文件名 `guren.pdf` 与“原谱 / 排版 / 全部谱表…”等工具，不再有 `←` 与侧栏图标；缩略图轨标题行“页面 · 10”右侧有唯一的缩略图收起图标；左侧栏保留自己的 `«` 折叠箭头。 |
| `after-20-reader-rail-closed-dark.png` | 点击缩略图轨标题行的收起图标后：缩略图轨消失，画布向左扩展（x≈347→600 处由缩略图变为画布），底栏翻页组右侧出现唯一的缩略图恢复按钮；再次点击该按钮后缩略图轨恢复（x 边界回到 603）。 |

**限制**　缩略图轨收起后，恢复按钮仅在 `maxWidth - 面板宽度 ≥ 520` 时出现；更窄的窗口无法再展开缩略图轨，属既有的响应式约束。

<a id="rightbar-review-2027"></a>
## 简谱修改栏（rightbar）验证（2027-01-01）

**实现**　[lib/ui/features/editor/rightbar.dart](../lib/ui/features/editor/rightbar.dart) 的 `RightBar extends ConsumerStatefulWidget` 作为阅读器右侧常驻面板，头部有“简谱”和“音高校对”两个页签（`RightBarMode.notation` / `RightBarMode.review`）。已识别出谱面且未打开完整编辑/识别面板时显示：简谱页签要求宽度 ≥ 960（宽 `min(296, maxWidth × .32)`），显式打开的音高校对页签在宽度 ≥ 720 时也显示。

- **简谱页签**：未选中显示空态；选中后修改可见简谱（数字 1–7、升降号、八度点、恢复唱名）与实际音高升降八度；底部“更多编辑…”打开完整 [EditPanel](../lib/ui/features/editor/edit_panel.dart)，关闭后返回。完整编辑或识别面板打开时隐藏 RightBar；RightBar 可自行折叠并在顶栏留下唯一恢复按钮（`Icons.view_sidebar_rounded`）。
- **音高校对页签**（2027-01-01 追加合并）：原 [music_review.dart](../lib/ui/features/music/music_review.dart) 的整页音高校对弹窗与 [heads_overlay.dart](../lib/ui/features/recognition/heads_overlay.dart) 的“符头详情”弹窗已移除，内容并入此页签：本页符头列表（仅疑点筛选）、所选音符详情（位置、唱名方式、识别 → 实际音高、谱号/调号依据、疑点、可移除的已应用修正）以及内联符头元数据（模板、可信度、符头框、谱号证据、批次、稳定 ID，由 [music_model.dart](../lib/ui/features/music/music_model.dart) 的 `musicHeadsProvider` 读取原始识别头）。“调整唱名或音高”打开唯一保留的音高/唱名编辑对话框 `_MusicEditDialog`，提交经 `musicModelProvider.apply` → `Editor.music`，成功后刷新并显示“已更新 N 个音符”。
- **入口统一**：识别面板移除“音高校对”按钮，仅显示提示（`recognition.reviewInRightbar`）；标注栏“校对所选”与点击符头框都调用 `Reader.openReview`（必要时收起识别面板并切到右栏审阅页签；窗口 < 720 时以 `rightbar.widenHint` SnackBar 提示）。
- **i18n**：`rightbar` 命名空间扩至 29 键（新增 `tabNotation`/`tabReview`/`detailsTitle`/`widenHint`）；移除 `music.reviewAction`/`title`/`closeTooltip` 与 `recognition.headDetailsTitle`；新增 `recognition.reviewInRightbar`；`dart run slang` 重新生成。

| 检查 | 结果 |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test integration_test` | 0 changed |
| `flutter analyze lib test integration_test` | No issues found |
| `flutter test` | **156 passed**（154 + `test/rightbar_test.dart` 新增 2 项） |
| `flutter test integration_test/rightbar_test.dart -d windows ...` | 1 passed（真实 Windows Debug 应用，进程内 WidgetTester；未移动系统鼠标） |
| `flutter test integration_test/annotations_test.dart -d windows ...` | 1 passed（“校对所选”改为在右栏审阅页签打开，断言无 `Dialog`、`RightBar` 与“调整唱名或音高”“符头详情”存在） |
| `flutter test integration_test/recognition_test.dart -d windows ...`（真实 Audiveris） | 1 passed（点击符头框直接切到右栏审阅页签，无弹窗；改自定义调 G4 后经“收起/展开简谱栏”恢复并确认 `1 = G4` 仍在） |

**集成测试（真实 Windows 应用、进程内驱动）**　`integration_test/rightbar_test.dart` 使用 B-1 夹具与真实 `WorkspaceDatabase.file`、`RecognitionStore`、`RecognitionQueue`，在 Windows Debug 应用中执行：打开工作区 → RightBar 空态 → 在画布上点选标注 → 简谱页签改数字、升号、加八度点并断言持久化 → 撤销三次恢复原简谱 → “更多编辑…”打开完整 EditPanel（RightBar 隐藏）→ “结束编辑”返回 RightBar → “收起简谱栏”后只留下顶栏“展开简谱栏”按钮 → 展开恢复 → 点“音高校对”页签（断言无 `Dialog`/`AlertDialog`，出现“调整唱名或音高”“符头详情”“Bravura”）→ 打开“调整唱名或音高”对话框，改实际音高并应用 → 断言无弹窗、出现“已更新”与“实际 D6”、数据库持久化为 D6 → 切回“简谱”页签仍显示数字控件。测试日志输出 `RightBar Windows integration verified: notation tabs, review in right bar, pitch edit, no dialogs`，EXIT=0。

| 截图（`artifacts/verification/rightbar/`） | 场景 |
| --- | --- |
| `01-empty.png` | 右侧“简谱修改”栏空态：标题、提示“未选中标注”、说明与“编辑标注”入口按钮；画布与左侧栏正常显示。 |
| `02-selected.png` | 选中一个旋律符头后：摘要卡显示实际音高与谱表/小节；“数字”1–7 按钮组（当前数字高亮）、“升降号”、“八度点”、“实际音高”各组与底部“更多编辑…”可见。OCR 识别到“简谱修改”“八度点”“实际音高”“升八度”“恢复唱名”“更多编辑”。 |
| `03-edited.png` | 点击数字、升号、加八度点后：摘要与八度点状态更新（“上 1 点”“加点”高亮）。 |
| `04-full-editor.png` | 点击“更多编辑…”后：完整编辑面板显示，简谱修改栏隐藏。 |
| `05-collapsed.png` | 点击简谱修改栏关闭按钮后：右侧栏消失，顶栏只出现一个“展开简谱栏”恢复按钮；再次点击恢复。 |

| `06-review.png` | 切到“音高校对”页签：右栏显示本页符头列表（F4、D5、G4 等）、仅疑点筛选与所选音符详情（固定调 1=C4、识别 D5 → 实际 D5、“调整唱名或音高”按钮）；无模态弹窗。OCR 识别到“音高校对”“仅疑点”“固定调”“调整唱名或音高”“符头详情”“D5 · Bravura · 可信度 未知”。 |
| `07-review-edited.png` | 在音高编辑对话框中把实际音高改为 D6 并应用后：右栏出现“已更新 1 个音符”，详情显示“实际 D6”、列表对应行更新为 D6·上 1 点，并出现“移除实际音高修正”；数据库中断言 `pitch == D6`。 |

**限制**　简谱修改栏折叠状态仅在当前会话内（未持久化到偏好）；简谱页签在宽度 < 960 自动隐藏且顶栏不提供恢复按钮（可放大窗口恢复），显式打开的音高校对页签在 ≥ 720 时仍可见；音高升降仅在单选时可用；锁定标注需先在栏内解锁；不新增任何数据字段或归档格式。音高/唱名编辑对话框是唯一保留的模态窗口（由右栏“调整唱名或音高”打开）；原“音高校对”整页弹窗与“符头详情”弹窗已不存在。

[ADR-0004](../decisions/0004-theme-and-i18n.md) · [架构第 8 节](../architecture.md#theming) · [README](../../README.md)
