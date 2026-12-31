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

[ADR-0004](../decisions/0004-theme-and-i18n.md) · [架构第 8 节](../architecture.md#theming) · [README](../../README.md)
