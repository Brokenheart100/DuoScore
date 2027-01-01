# ADR-0004 增加深色主题与 Slang 国际化

**状态**　已采纳。2026-12-31。补充 [ADR-0002](0002-riverpod-drift.md) 与 [ADR-0003](0003-talker-logging.md)，适用于 0.8.2 及之后的 Windows 构建。

## 背景

界面此前只有浅色配色：`lib/ui/style.dart` 用六个顶层 `const Color`（teal、ink、muted、paper、line、mint）和若干硬编码色值，`MaterialApp` 只提供一个浅色 `ThemeData`。全部界面文案以内联中文字符串写死，`MaterialApp.locale` 固定为 `zh_CN`。Talker 日志查看器是例外：它通过嵌套的 `material_ui` 应用固定为深色。

用户要求添加深色主题和 Slang 国际化。目标与约束：

- 可在应用内切换浅色、深色或跟随系统，选择跨启动保留。
- 文本与控件在两种亮度下保持可读的对比度；自绘的画布、面板和对话框与整体主题一致。
- 标注颜色、符头框和选择强调绘制在白色 PDF 页面上，不能随应用主题翻转；PDF 页面始终保留白纸。
- 可在简体中文与英文之间即时切换并记住选择；默认保持简体中文与现有浅色外观，既有测试与集成脚本中的中文文案不变。
- 保持离线、无远程服务的边界；Slang 只生成本地 Dart 代码，不引入运行时网络依赖。

## 决定与取舍

| 决定 | 考虑过的方案 | 影响 |
| --- | --- | --- |
| 语义色板 `AppPalette extends ThemeExtension<AppPalette>`，通过 `context.colors` 读取；`buildAppTheme(brightness)` 同时构建 `ColorScheme` 与 `ThemeData` | 全局可变色板；仅依赖 `ColorScheme`；为每个界面单独维护颜色 | 浅色保留原六色与原有观感；深色使用经对比度核算的对应色（paper `#0f1716`、surface `#162422`、ink `#e7f0ee`、muted `#9fb3af`、teal `#5fd6c2`、onTeal `#04211d`、line `#3a5450`、mint `#173a34`、warning `#ffb36b`、error `#ff9e8e`、canvas `#0b1110` 等）。Material 的对话框、菜单、按钮、输入框随 `ColorScheme` 自动适配；自绘组件从上下文取色。约 50 处使用色值的 `const` 组件需去掉 `const`，但避免全局状态泄漏到测试与嵌套主题 |
| 主题模式 `ThemeMode.system` / `light` / `dark`，默认跟随系统；`AppSettingsController` 读写偏好 | 仅做手动浅/深切换；每次启动重置；另建设置数据库 | `SharedPreferencesAsync` 键 `appearance.themeMode` 与 `appearance.locale`，沿用现有本机偏好方式，无数据库迁移。启动时在 `runApp` 前读取并注入 `ProviderScope`；读取失败回退默认值，写入失败保留本次会话内存选择。设置对话框即时生效 |
| 在首页右上角和阅读器顶栏提供外观与语言入口；一个 `AlertDialog` 内用 `ChoiceChip` 选择主题与语言 | 单独设置页；下拉菜单；仅首页可改 | 不改现有页面路由结构；`ChoiceChip` 可换行，窄窗口不溢出。阅读器在宽度不足 520 时隐藏日志与设置图标，首页仍可进入设置，避免 320px 宽度下顶栏拥挤（原有响应式测试覆盖 320×260）。首页窄宽度下日志按钮只显示图标 |
| 使用 Slang 4.19.4 与 `slang_flutter` 4.19.0，`namespaces: true`，每个功能一个命名空间；生成文件提交进仓库 | ARB + `flutter_localizations` 的 `gen-l10n`；`intl` 手写映射；仅英文硬编码开关 | 文件形如 `lib/i18n/<namespace>_<locale>.i18n.json`（如 `editor_zh.i18n.json` / `editor_en.i18n.json`），访问为 `t.editor.*`；`slang.yaml` 配置 `base_locale: zh`、`fallback_strategy: none`、`lazy: false`。无运行时解析开销，缺键或占位符错误在生成时失败。用 `dart run slang` 生成 `lib/i18n/translations*.g.dart`，无需 `slang_build_runner`。默认中文作为 base locale，测试中直接得到原有中文，不依赖设备语言 |
| 在 `DuoScore` 内用 `TranslationProvider` 包裹 `Builder`，界面用 `context.t`；非组件代码用全局 `t`；`MaterialApp.locale` 来自设置 | 仅在 `main.dart` 包裹；直接使用 `Translations.of(context)` 而不提供者；全部用全局 `t` | `DuoScore` 自身即可提供翻译上下文，`reader_test` 与集成脚本直接 pump `DuoScore` 无需额外包装；`context.t` 让打开的对话框和面板在切换语言时实时重建；全局 `t` 供模型与服务层 UI 文案使用。`TranslationProvider` 位于 `ProviderScope` 内，MaterialApp 的 `supportedLocales` 为 `AppLocaleUtils.supportedLocales`（zh、en），并保留 `GlobalMaterialLocalizations.delegates` |
| 本次本地化范围：全部 UI chrome、对话框、面板、菜单、提示、校验与 UI 层错误兜底文案；`app_log` 事件、领域枚举 `.label`、领域/数据层的异常与持久化字符串暂保持中文 | 连领域枚举、持久化错误文本、引擎日志一起翻译；仅翻译按钮不翻译面板 | UI 层可完整切换中英文；但领域/数据层错误（如 `LibraryError.message`、`RecognitionFailure` 的写入文本、`Problem.label`、`RecognitionStatus.label`、导出预检警告）以及 Talker 日志正文仍显示中文。这些字符串被测试、SQLite 检查点与 `.duoscore` 归档引用（如归档清洗器写入的“识别未成功…”），直接翻译会产生跨语言持久化数据与迁移问题，应作为独立的错误码/枚举映射工作处理。日志查看器标题与返回提示本地化，`TalkerScreen` 内置按钮仍为英文，其深色控制台风格在两种主题下保持不变 |
| 通过对比度测试、设置切换 widget 测试、翻译目录键一致性测试与真实应用截图验证 | 只做人工目测；仅依赖 analyzer | 自动化覆盖：浅/深色关键文本与强调色对比度阈值 4.5；`buildAppTheme` 的扩展/色板/亮度；偏好解析、写入与恢复；真实 `DuoScore` 以深色英文启动并切换到浅色中文；中英文目录键集合与非空值一致；Flutter 本地化代理支持 zh/en。视觉验证覆盖首页、阅读器、设置对话框、编辑/识别/校对面板与日志查看器在两种主题与两种语言下的主要组合，见[验收记录](../verification/appearance-i18n.md) |

实现落点：色板与主题在 [style.dart](../lib/ui/style.dart)；设置状态与持久化在 [app_settings.dart](../lib/app/app_settings.dart)；设置入口与对话框在 [settings.dart](../lib/ui/features/settings.dart)；应用根接线在 [duoscore.dart](../lib/app/duoscore.dart) 与 [main.dart](../lib/main.dart)；翻译目录与生成代码在 [lib/i18n](../lib/i18n)；新增测试在 `test/appearance_i18n_test.dart`。架构说明见[架构第 8 节](../architecture.md#theming)。

## 后续更新：界面现代化刷新（2027-01-01）

在保留上述主题、国际化与白纸边界的前提下，对主要界面做了视觉与交互层次刷新（同一会话内完成，未新增依赖或数据契约）：

- 色板保留原有 `paper`/`surface`/`ink`/`muted`/`teal`/`line`/`mint`/`hero`/`canvas`/`page` 等全部取值，新增 `heroEnd`、`surfaceAlt`、`accent`、`accentSoft` 四个语义色，供首页与设置头部渐变、次级表面与暖色点缀使用；对比度测试覆盖新增组合（均 ≥ 4.5:1）。
- `buildAppTheme` 补充圆角按钮、输入框、Chip、浮动 SnackBar、Tooltip、进度条、滚动条、对话框/弹出菜单/底部面板圆角与层级；`MaterialApp` 增加主题过渡动画，首页与阅读器切换使用淡入淡出。
- 首页（`library.dart`）改为工作台主视觉：eyebrow 标签、渐变主卡片、环境光背景、键帽式快捷键提示、隐私说明与带图标的最近打开卡片列表（含数量徽标与箭头）。新增 `library.eyebrow`/`recentSubtitle`/`recentEmptyHint`/`privacyNote` 与 `settings.localHint` 的中英文键。
- 阅读器（`reader.dart`）顶栏按缩放、适页/调试、编辑/工程、日志/设置、识别、打开分组；底栏改为翻页胶囊、缩放徽标、提示与保存状态胶囊；缩略图轨带选中态背景、纸面阴影与页码胶囊；编辑/识别侧栏增加 `_SidePanel` 描边与投影。`_Revision` 增加图标与胶囊样式，`AnnotationBar` 仍在 44px 高、带底边线的容器中。
- 应用根（`duoscore.dart`）增加 `_ErrorBanner` 圆角浮动错误提示；`viewport.dart` 为纸面增加双层阴影（纸外仍为 `canvas` 渐变）。
- 新增 `test/ui_refresh_test.dart`：首页中英文新文案、键帽与空状态；最近打开卡片列表可点击打开工作区；阅读器工具提示与翻页、`buildAppTheme` 亮度/扩展及 1280×720 至 200×100 响应式无异常。`test/appearance_i18n_test.dart` 扩展了新增色板字段、输入框/Chip/SnackBar/Tooltip/Progress 主题断言。
- 阅读器控件去重（2027-01-01 追加）：用户反馈“怎么有 2 个折叠按钮？”后，阅读器顶栏移除返回首页箭头与缩略图开关，`Reader` 不再接收 `onHome`；缩略图轨的开关移到轨标题行右侧（`view_carousel_outlined`），收起后底栏在空间允许时显示唯一的恢复按钮；左侧栏仍是唯一的折叠/展开箭头。`test/leftbar_test.dart` 增加单控件断言，真实窗口截图见[验收记录](../verification/appearance-i18n.md#leftbar-2027)。
- 左侧导航栏（2027-01-01）：新增应用级 `AppLeftBar`（[leftbar.dart](../lib/ui/features/leftbar.dart)），在 `DuoScore` 的 `Scaffold.body` 中与首页/阅读器并列，展开 224 / 折叠 72，包含品牌、导航、当前乐谱、日志与外观入口；首页与阅读器移除重复的顶栏品牌/日志/设置按钮。窗口 < 960 强制折叠，< 320 隐藏。新增 `leftbar` 翻译命名空间与 `test/leftbar_test.dart` 4 项测试，详见[验收记录](../verification/appearance-i18n.md#leftbar-2027)。
- 回归修复（2027-01-01）：刷新时 `_SidePanel` 包装器遗漏了宽度约束，导致点击“识别乐谱”后识别面板以无界宽度布局并抛出 `RenderFlex … unbounded width constraints`。现已为 `_SidePanel` 增加 `width` 参数并在编辑/识别面板传入 `panel`；新增 `test/recognition_panel_test.dart` 使用真实内存工作区数据库与识别队列验证面板展开、收起及多尺寸无异常，并在真实 Release 窗口中复测打开面板、开始识别至任务完成（见[验收记录](../verification/appearance-i18n.md#ui-refresh-2027)）。

已知边界：最近打开日期仍为 ISO 风格截断显示；首页窄于 700px 时隐藏右侧装饰插画与底部隐私说明，全部功能入口保留；阅读器窄于 1080px 时品牌只保留图标、窄于 900px 时识别/打开改为图标按钮、窄于 520px 时隐藏日志与设置入口（回首页可打开）；真实窗口验证见[外观与语言验收记录](../verification/appearance-i18n.md#ui-refresh-2027)。

- 简谱修改栏 rightbar（2027-01-01；同日合并音高校对与符头详情）：新增常驻右侧 `RightBar`（`RightBarMode.notation` / `RightBarMode.review` 两页签），简谱页签聚焦可见简谱与音高八度的快捷修改；音高校对页签合并了原 `music_review.dart` 的整页音高校对弹窗与 `heads_overlay.dart` 的符头详情弹窗——栏内显示本页符头列表、所选音符的识别值/依据与内联符头元数据，并通过“调整唱名或音高”对话框修改唱名、谱号、调号或实际音高（原“音高校对”“符头详情”两个模态弹窗已移除，`music_review.dart` 删除）。识别面板不再提供音高校对按钮，仅提示到右栏使用；标注栏“校对所选”和符头框点击统一调用 `Reader.openReview`，窗口 < 720 时用 SnackBar 提示加宽。与完整 `EditPanel` 互斥（通过“更多编辑…”进入/退出）；简谱页签在窄于 960 自动隐藏，显式打开的音高校对页签在 ≥ 720 仍可见；顶栏/栏头只有一个折叠或恢复入口。`rightbar` i18n 命名空间扩至 29 键（zh/en），新增 `recognition.reviewInRightbar`，移除 `music.reviewAction`/`title`/`closeTooltip` 与 `recognition.headDetailsTitle`；`test/rightbar_test.dart` 6 项与 `integration_test/rightbar_test.dart` 覆盖真实 Windows 应用流程，详见[验收记录](../verification/appearance-i18n.md#rightbar-review-2027)。

## 后果与限制

- 所有应用界面颜色必须通过 `context.colors` 或 `ColorScheme` 获取；`style.dart` 不再保留旧的顶层颜色常量，新增界面若绕过色板将在深色下失效。自绘页面内容使用固定色，新增时需明确区分“应用界面”与“白纸页面上的绘制”。
- 语言只有简体中文与英文两种；默认固定为简体中文，不跟随系统语言。`fallback_strategy: none` 要求所有键同时存在于两种语言，缺键时 `dart run slang` 失败；新增文案必须同步补全 `_zh` 与 `_en` 文件。
- 领域/数据层错误、枚举标签、导出警告、识别阶段原文与日志正文仍是中文诊断文本；英文界面在错误路径下会出现中文。要完整解决，需要先为错误与枚举引入稳定代码（如 `LibraryError.code`、阶段码、`Problem` 的 UI 标签映射），并兼容旧归档与已入数据库的字符串；本次未改动这些数据契约。
- 直接 pump 自定义 widget 的测试如果用到 `context.t`，需自行包一层 `TranslationProvider`；直接 pump `DuoScore` 的测试不需要。设置切换后应恢复 `LocaleSettings`（测试清理）避免同文件后续用例受语言影响。
- 日志查看器是独立的 `material_ui` 嵌套应用，无法继承外层主题与 Slang；本次只本地化标题和返回提示，内部按钮与日志标题保持英文，深色控制台外观固定。
- 日期在首页仍使用 ISO 风格截断显示，未按语言格式化；未引入复数规则、RTL 或更多语言。如后续需要，可在各命名空间使用 Slang 的复数与参数能力扩展。

[技术架构](../architecture.md) · [Flutter 依赖选型](../flutter-packages.md) · [Talker 日志决策](0003-talker-logging.md)
