# DuoScore · Flutter Windows 依赖选型

[文档首页](README.md) · [技术架构](architecture.md) · [阶段计划](tasks/plan.md)

**已确定采用 Riverpod 3 + Drift / SQLite**。P1 建立 MVVM、依赖注入和本地工作区。Riverpod 管理界面与依赖，Drift 持久化工程的结构化数据，Repository 对外提供领域对象和查询流。

[架构决策 ADR-0002](decisions/0002-riverpod-drift.md) 已采纳。P1 已接入阅读器和本机工作区。实际解析以 [pubspec.lock](../pubspec.lock) 为准。

P3 沿用 Riverpod、Drift 和现有原生工具链。音高、唱名、疑点和区间规则使用纯 Dart 值对象，无新增运行时包。Drift 迁移至 [v3](../drift_schemas/schema_v3.json)，测试覆盖 v1、v2 升级、失败回滚与旧库重开。见 [P3 验收记录](verification/P3.md)。

P4 沿用 Riverpod 的自动释放页面订阅、Drift [v4](../drift_schemas/schema_v4.json) 和 Flutter CustomPainter。自绘矢量数字、升降号和点，无新增运行依赖。见 [P4 验收记录](verification/P4.md)。

P5 使用 Drift [v5](../drift_schemas/schema_v5.json)、Riverpod、现有 PyMuPDF 和 pdfrx。Dart 标准库的 Isolate、Uint32List 和 zlib 负责排版运算、积分图和压缩。未增加 Flutter 运行依赖。验证脚本使用 Pillow、NumPy、SciPy 和 FFmpeg，详见 [P5 验收记录](verification/P5.md)。

P7 使用 [Drift v7](../drift_schemas/schema_v7.json)，新增 archive 4.8.3 直接依赖。工程 ZIP 沿用 crypto 校验摘要，文件选择沿用 file_selector。详细记录见 [P7 验收](verification/P7.md)。

P6 继续使用 Riverpod、[Drift v6](../drift_schemas/schema_v6.json)、Flutter 手势和键盘事件、CustomPainter 和 TextPainter，无新增运行依赖。内置 DuoScore 矢量数字，另提供 Windows 的 Segoe UI、Georgia、Consolas。系统字体依赖本机可用字形。参见 [P6 实测](verification/P6.md)。

运行诊断使用 [Talker](https://pub.dev/packages/talker) 5.4.4 与 [talker_flutter](https://pub.dev/packages/talker_flutter) 5.4.4，由 `AppLog` 门面写结构化 JSONL，并只记录 Riverpod provider 失败。应用内查看器通过 [material_ui](https://pub.dev/packages/material_ui) 1.14.0 承载 `TalkerScreen`。日志只写本机应用支持目录的 `logs/`，不进入工程包；事件与写入边界见[架构第 7 节](architecture.md#logging)和 [ADR-0003](decisions/0003-talker-logging.md)。

界面主题与语言：浅色/深色/跟随系统由 `AppPalette extends ThemeExtension` 与 `ColorScheme` 实现，主题选择与语言选择用 `SharedPreferencesAsync` 保存，无新增第三方依赖。国际化使用 [slang](https://pub.dev/packages/slang) 4.19.4 与 [slang_flutter](https://pub.dev/packages/slang_flutter) 4.19.0，采用命名空间翻译目录，通过 `dart run slang` 生成类型安全代码；未引入 `slang_build_runner`。默认中文、英文完整翻译，领域/数据层错误与日志正文暂保持中文诊断，详见 [ADR-0004](decisions/0004-theme-and-i18n.md) 与[架构第 8 节](architecture.md#theming)。

## 1. 建项时先用哪些库

下表的版本是本机 Flutter 3.47.5、Dart 3.13.4、Windows x64 的依赖解析结果。它们能在同一组约束下解析，实际 Windows 编译、原生插件加载和性能仍需阶段验收。链接指向各包的维护者文档。

| P1 依赖 | 参考版本 | DuoScore 的用途 |
| --- | --- | --- |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | 3.5.0 | 应用依赖组装、ViewModel、异步加载、任务订阅和测试替换 |
| [drift](https://pub.dev/packages/drift) | 2.36.0 | 定义 SQLite 表与类型安全查询，通过事务提交批量编辑，通过查询流更新可见页 |
| [drift_flutter](https://pub.dev/packages/drift_flutter) | 0.3.1 | 在 Windows 打开应用支持目录下的工作区数据库，对接本机 SQLite |
| [pdfrx](https://pub.dev/packages/pdfrx) | 3.0.0 | 基于 PDFium 的 PDF 预览、按页渲染和缩略图。优先验证能否准确取到页面变换 |
| `pdfium_dart` / `ffi` | 0.4.3 / 2.2.0 | 在 pdfrx 原生句柄回调内读取 MediaBox、CropBox |
| `crypto` | 3.0.8 | 原稿和受管副本的 SHA-256 摘要 |
| [file_selector](https://pub.dev/packages/file_selector) | 1.1.0 | Windows 原生打开和另存对话框，筛选 PDF、工程文件和引擎路径 |
| [path](https://pub.dev/packages/path) | 1.9.1 | 拼接任务目录、处理文件名、扩展名和 Windows 路径 |
| [path_provider](https://pub.dev/packages/path_provider) | 2.1.7 | 查找应用支持目录和临时目录，分开存放恢复快照与可清理缓存 |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | 2.5.6 | 用 `SharedPreferencesAsync` 存主题、默认缩放、引擎路径等偏好。工程、校正与撤销数据由工程仓库负责 |

界面优先使用 Flutter SDK 的 Material 3、Shortcuts、Actions、Focus、CustomPainter 和 TextPainter。左侧缩略图、中间画布、右侧属性栏可以先用 SDK 实现。保留一个画布变换来源，避免阅读器缩放与叠加层各自平移。

### P1 的 pubspec.yaml 片段

完整配置见 [pubspec.yaml](../pubspec.yaml)，另启用 SDK 内的 flutter_localizations。产品最低支持版本尚未单独验证。

```yaml
environment:
  sdk: ^3.13.4

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^3.5.0
  drift: ^2.36.0
  drift_flutter: ^0.3.1
  pdfrx: ^3.0.0
  pdfium_dart: ^0.4.3
  ffi: ^2.2.0
  crypto: ^3.0.6
  file_selector: ^1.1.0
  path: ^1.9.1
  path_provider: ^2.1.7
  shared_preferences: ^2.5.6

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  drift_dev: ^2.36.0
  build_runner: ^2.17.2
```

P1 使用手写 Riverpod Provider，Drift 从 P1 起使用代码生成。首次执行 `flutter pub get` 后运行 `dart run build_runner build`。新增表或修改查询时重新生成。后续引入 Freezed 和 JSON 生成器时共用同一套构建流程，Riverpod 注解生成保持可选。[Drift 安装](https://drift.simonbinder.eu/setup/) · [Riverpod 代码生成](https://riverpod.dev/docs/concepts/about_code_generation)

## 2. Riverpod 在 MVVM 中的位置

| 层次与场景 | 推荐方式 | 使用边界 |
| --- | --- | --- |
| 应用组装 | 根部 `ProviderScope`，用 `Provider` 暴露服务、仓库和用例 | 构造参数传入真实依赖。这里的 `Provider` 是 Riverpod 的类型，无需安装同名的 `provider` 包 |
| 打开工程、异步加载 | `AsyncNotifierProvider` + `AsyncNotifier` | ViewModel 暴露打开、重试等命令。展示加载、失败和成功，打开新文件失败仍可保留前一工程 |
| 按页读取 PDF 底图 | `FutureProvider.family` | 用原稿摘要、页号、旋转和分辨率区分请求。页面离开视口后释放订阅，图像缓存由 PDF 服务统一限额 |
| 数据库观察 | `StreamProvider.autoDispose.family` | 按工作区 ID、页 ID 订阅仓库返回的标注或疑点流。仓库将 Drift 查询结果转为不可变领域投影，页面离开视口后释放订阅 |
| 识别进度 | `StreamProvider.family` 按任务 ID 订阅 | 引擎进程归任务服务所有。切换面板只停止监听，用户取消或关闭工程才按策略结束任务 |
| 编辑器 | `NotifierProvider` + `Notifier` | 管理选择、工具及筛选。音高修正、批量样式和重排交给用例，工程仓库持有已提交的修订 |
| 局部刷新 | `ConsumerWidget`、`ref.watch(...select(...))` | 状态栏监听进度，属性栏监听选中项，画布只订阅可见页。回调通过 `ref.read` 发命令 |
| 瞬时交互 | 控件本地状态、`ValueNotifier`、`CustomPainter` 的 repaint | 鼠标悬停、框选和拖动预览局部刷新。松手才提交一条可撤销命令 |

领域层不接收 `Ref` 或 `BuildContext`，数据仓库也不自行访问 Provider 容器。测试用 `ProviderContainer.test()` 或 `ProviderScope` 的 overrides 替换真实仓库，分别验证打开失败、任务取消、迟到结果和切换文档。[Provider 类型指南](https://riverpod.dev/docs/concepts2/providers) · [Riverpod 测试指南](https://riverpod.dev/docs/how_to/testing)

**典型交互**　用户拖动一个和弦时，只重绘该组的预览。松手后 ViewModel 提交一次命令。仓库通过 Drift 事务更新成员位置和工程修订，成功后再记录一次撤销。失败时移除预览并保留原值。Drift 可能因同表写入重复执行查询，页面按投影值过滤无关变化，避免重绘其他页或重载 PDF。[Drift 查询流](https://drift.simonbinder.eu/dart_api/streams/)

## 3. 随功能引入的依赖

按首次直接使用的阶段引入。表中的版本来自同一台机器的扩展依赖试算。即使某个包已被其他库间接引入，业务代码直接 import 时仍应显式声明。

| 阶段 | 包与参考版本 | 用途和引入条件 |
| --- | --- | --- |
| P0、P2 | [archive](https://pub.dev/packages/archive) 4.8.3、[xml](https://pub.dev/packages/xml) 7.1.0 | 在 Dart 端解析 OMR 或压缩 MusicXML 时读取 ZIP、解析 XML。若 Java 扩展输出统一 JSON，主路径可先用 `dart:convert`。P7 用 archive 封装工程 |
| P1 可选 | [desktop_drop](https://pub.dev/packages/desktop_drop) 0.8.4、[window_manager](https://pub.dev/packages/window_manager) 0.6.0 | 需要拖入 PDF、记忆窗口位置或拦截窗口关闭时分别选用。关闭前验证未保存提示和任务回收 |
| P2 | [logging](https://pub.dev/packages/logging) 1.3.0、[uuid](https://pub.dev/packages/uuid) 4.7.0 | 原计划用于记录任务、页号、耗时和错误及生成内部 ID；两项均未实际引入。运行日志现由 Talker 承担，内部 ID 使用 `Random.secure()` 生成，对应关系仍由匹配算法维护 |
| 运行诊断 | [talker](https://pub.dev/packages/talker) 5.4.4、[talker_flutter](https://pub.dev/packages/talker_flutter) 5.4.4、[material_ui](https://pub.dev/packages/material_ui) 1.14.0 | 结构化运行日志、JSONL 落盘与应用内 `TalkerScreen`。传递引入 [share_plus](https://pub.dev/packages/share_plus) 13.3.1、[cupertino_ui](https://pub.dev/packages/cupertino_ui) 1.1.8 和 `win32` 6.4.0。见 [ADR-0003](decisions/0003-talker-logging.md) |
| 主题与国际化 | [slang](https://pub.dev/packages/slang) 4.19.4、[slang_flutter](https://pub.dev/packages/slang_flutter) 4.19.0；主题无新增依赖 | 简体中文/English 命名空间翻译、类型安全生成与运行时切换；浅色/深色/跟随系统主题使用 `ThemeExtension`。传递引入 `intl`、`yaml`、`watcher`、`serial_csv` 等，生成代码位于 `lib/i18n/translations*.g.dart`。见 [ADR-0004](decisions/0004-theme-and-i18n.md) |
| P2–P3 | [freezed_annotation](https://pub.dev/packages/freezed_annotation) 3.1.0、[json_annotation](https://pub.dev/packages/json_annotation) 4.12.0 | 不可变状态、复制和相等性、数据传输对象。工程序列化格式与领域对象分离，便于迁移 |
| P3–P5 按需 | [collection](https://pub.dev/packages/collection) 1.19.1、[vector_math](https://pub.dev/packages/vector_math) 2.4.4 | 分组、比较、矩阵及坐标逆变换。几何算法使用同一套页面坐标约定 |
| 可选，P5 未引入 | [image](https://pub.dev/packages/image) 4.15.1 | 识别图像副本的灰度化、裁剪与像素分析。占用图、积分图和排版约束由领域算法实现，大图处理转移至 Isolate |
| 0.8.1 Windows 完整包 | Audiveris 5.11.0、Temurin JDK 25、Python 3.14、VC++ x64 CRT | 由 [打包脚本](../tool/package-windows.ps1)收集，包含 P7 的 Python 依赖。应用根据 exe 所在路径读取运行环境 |
| P7 | PyMuPDF 2.3、fontTools 4.62.1 | Python 独立进程追加 PDF 矢量路径。内置字形与画布共享路径，Windows 字体提取轮廓。PDFium 预览，MuPDF 与 PDFium 独立渲染验收 |

### 开发与测试工具

| 依赖位置 | 包 | 何时使用 |
| --- | --- | --- |
| `dev_dependencies` | Flutter SDK 的 `flutter_test`、`integration_test` 和 [flutter_lints](https://pub.dev/packages/flutter_lints) 6.0.0 | P1 起执行单元、Widget、Windows 集成测试和静态检查 |
| `dev_dependencies` | [drift_dev](https://pub.dev/packages/drift_dev) 2.36.0、[build_runner](https://pub.dev/packages/build_runner) 2.17.2 | P1 生成数据库访问代码，保存各版 schema 并编写迁移测试 |
| `dev_dependencies` | [freezed](https://pub.dev/packages/freezed) 4.0.3、[json_serializable](https://pub.dev/packages/json_serializable) 6.15.2 | P2–P3 按需引入，检查生成结果和 JSON 往返 |
| 可选代码生成 | [riverpod_annotation](https://pub.dev/packages/riverpod_annotation) 4.0.8 放入 `dependencies`，[riverpod_generator](https://pub.dev/packages/riverpod_generator) 4.0.10 放入 `dev_dependencies` | 仅在采用 `@riverpod` 时加入，复用 build_runner。各包独立版本化 |
| `dev_dependencies` 可选 | [mocktail](https://pub.dev/packages/mocktail) 1.0.5 | 优先用可控的替身仓库。需要验证进程调用次数、顺序或参数时再加入 |

## 4. 哪些工作交给 SDK 或外部引擎

- **识谱**。P2 使用 Dart Process、ffi、Windows Job Object 及本机 JDK 编译的 DuoExtract。保留 PyMuPDF 单页预处理以复用 P0 的输入。Dart 直接解析 TSV 和 JSON，未新增 XML、ZIP 或代码生成库。SharedPreferencesAsync 保存本机引擎路径。见 [P2 环境及复测](verification/P2.md)。
- **算法**。谱号校验、简谱转换、标注碰撞和匹配以纯 Dart 开始。先用 `Isolate.run` 测量重任务，频繁复用大图时再考虑常驻 Isolate。P8 有性能数据后再决定是否引入 OpenCV 和 FFI。
- **编辑与存储**。使用 Drift 保存已提交的工作区数据。原始 PDF 作为受管文件保存，`.duoscore` 打包同一修订的 ZIP + JSON 和原稿。撤销命令由领域层定义。首版无需第二套依赖注入、状态管理或数据库框架。

## 5. 版本与验证记录

最初试算记录如下。实际 P1 锁定 sqlite3 3.5.2，已在 Windows 验证原生加载。shared_preferences 保留给后续偏好设置。

在项目外的临时目录执行 `dart pub get --dry-run`，使用本机 Flutter SDK。P1 片段和含全部可选生成器的扩展组合均解析成功。两组均选出 drift 与 drift_dev 2.36.0、drift_flutter 0.3.1、flutter_riverpod 3.5.0 和传递依赖 sqlite3 3.9.4。解析不包含生成器执行、原生构建或迁移验证。当前 SDK 选出 `pdfrx 3.0.0`，而 [pdfrx 3.9.1](https://pub.dev/packages/pdfrx/versions/3.9.1) 要求 Flutter 3.50 和 Dart 3.14 起。版本表是试算快照，插入符范围允许后续兼容更新。

运行日志依赖经 `flutter pub get` 解析为 `talker` 5.4.4、`talker_flutter` 5.4.4、`talker_logger` 5.4.4、`material_ui` 1.14.0、`share_plus` 13.3.1，并更新 Windows 插件注册；`talker_riverpod_logger` 评估后未保留。主题与国际化新增 `slang` 4.19.4、`slang_flutter` 4.19.0，未引入 `slang_build_runner`；翻译目录在 `lib/i18n/`，修改后运行 `dart run slang` 重新生成并随仓库提交。验证记录见最终交付说明。

- [ ] **P0**　验证 PDF 读取和追加测试标记。预览成功不能代替矢量写入测试。 验证读取每页实际使用字体的能力。读取失败、只得到文档级字体清单或输入已转为轮廓时，走[三模板试识别](architecture.md#font-selection)。不要求 Windows 安装三套字体来绘制简谱。
- [ ] **P1**　建项后执行 `flutter pub get`，保存应用的 `pubspec.lock`。先执行 `dart run build_runner build`，再运行 `flutter analyze`、`flutter test`、`flutter build windows --release`。检查 SQLite 建库、schema 快照、PDFium 加载、中文路径、原生文件对话框、DPI 缩放和仓库替换测试。 见 [P1 报告](verification/P1.md)，尚待两档 Windows 系统缩放实测。
- [x] **P5**　验证密集谱页避让、Drift v5 升级、局部重排与失败回滚。
- [x] **P6**　验证批量编辑回滚、工作区迁移、跨批次合并和强制退出恢复。
- [x] **P7**　验证工程快照往返。生成器升级后重新生成并检查差异。
- [ ] **P8**　在没有开发 SDK 的断网 Windows 环境运行测试包，确认 SQLite、PDFium 等原生库、字体及外部引擎依赖齐全。

升级依赖前用 `flutter pub outdated` 比较可解析版本，按功能分批升级，保留可回滚的锁文件。完整通过条件见[阶段计划](tasks/plan.md)。
