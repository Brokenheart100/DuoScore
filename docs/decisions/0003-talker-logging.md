# ADR-0003 使用 Talker 记录本机结构化运行日志

**状态**　已采纳。2026-12-31。补充 [ADR-0002](0002-riverpod-drift.md)，适用于 0.8.1 之后的 Windows 开发构建与完整包。

## 背景

在接入 Talker 之前，应用只有三处诊断输出：页面渲染失败时 `debugPrint`、启动失败时 `stderr.writeln`，以及识别子进程在任务目录写入的 `*.log`。应用内没有可查看的运行历史，也没有统一记录未捕获的框架错误和异步错误。用户报告启动、打开、识别、保存或导出问题时，无法还原对应的作业号、修订、耗时和原始异常。

本次要回答的排障问题：

1. 启动或打开 PDF / 工程失败在哪个阶段？原始异常和堆栈是什么？
2. 识别任务为何失败、部分完成、取消或中断？涉及哪个作业、页、模板和耗时？
3. 保存工程或导出 PDF 为何失败或取消？对应哪个修订、目标和耗时？
4. 出现 Flutter 框架错误或未捕获异步错误时，异常和堆栈是什么？

约束：应用离线运行，不接入远程日志或崩溃上报；日志不得记录原谱内容或工程数据；日志不进入 `.duoscore` 工程包；日志写入失败不能影响主流程。原有识别子进程的 `*.log` 和任务目录继续保留，作为原始引擎证据。

## 决定与取舍

| 决定 | 考虑过的方案 | 影响 |
| --- | --- | --- |
| 使用 Talker 5.4.4（`talker` + `talker_flutter`）作为日志核心与查看界面 | 原计划的 `logging` 1.3.0 + 自建查看页；纯 `debugPrint`；Sentry 等远程上报 | Talker 提供历史、流、级别、格式化、过滤、分享和 `TalkerScreen`，无需自建查看器；代价是新增依赖及一个 Windows 原生分享插件 |
| 在 `lib/data/services/app_log.dart` 定义 `AppLog` 门面和 `AppEventLog extends TalkerLog` | 直接用 `talker.info('文本')`；用 `Talker.log` 传附加字段 | Talker 5.4.4 的 `log` 没有结构化字段参数；自定义日志对象携带稳定 `event` 名与 `data` 字段，观察者再把它们写成 JSONL。`AppLog` 捕获自身异常，保证日志失败不影响调用方 |
| 通过 `TalkerObserver` 落盘 JSON Lines，按 2 MiB 轮转，保留 4 个轮转文件 | `Talker.stream` 监听；每个调用点同步写文件；每日文件；不轮转 | 观察者在控制台和历史上方同步触发，覆盖全部日志与 `handle` 错误；串行队列逐行 `flush` 写入。默认 `<应用支持目录>/logs/duoscore.log`，重启追加，总量上限约 10 MiB。磁盘不可写时只停用文件输出，控制台与内存历史继续工作 |
| 全局错误：`FlutterError.onError` 记录并链接原处理器；`PlatformDispatcher.instance.onError` 记录后返回 `true` 或交给原处理器 | `runTalkerZonedGuarded` / `setupErrorHooks`；`runZonedGuarded` 包裹 `runApp` | Talker 自带辅助会用 `talker.handle` 直接替换 `FlutterError.onError`，丢失默认红屏/控制台上报；自行安装钩子能保留默认行为。异步错误先写 `app.platform_error`，避免重复 `handle` |
| Riverpod 仅记录 provider 失败：自定义 `LoggingProviderObserver` 在 `providerDidFail` 写 `riverpod.provider_failed` | `talker_riverpod_logger` 的 `TalkerRiverpodObserver`；记录 add/update/dispose | 该包默认记录每次 provider 状态变化，噪声大；其失败日志把异常和堆栈拼进生成文本，`TalkerScreen` 无法以结构化详情展示，JSONL 也拿不到独立异常字段。自定义观察者约 20 行，保留低噪声和结构化错误 |
| 应用内查看器使用 `TalkerScreen`，通过嵌套 `material_ui.MaterialApp` 承载，入口放在首页和阅读器顶栏 | 直接 `push(TalkerScreen)`；把整个应用迁移到 `material_ui`；自建日志页 | `talker_flutter` 5.4.4 已迁移到 `material_ui`，而本应用仍使用 `flutter/material`；直接打开会因缺少 `material_ui` 的 `MaterialLocalizations` 报错（测试已复现）。嵌套宿主满足本地化与主题要求，并在返回时弹出外层路由；无需改动其余界面。代价是 `material_ui` 成为直接依赖，并额外嵌入一个轻量 `MaterialApp` |
| 在关键边界记录事件：启动/退出、打开与冲突、识别任务与逐页结果、保存/导出、渲染失败、编辑/校对/排版/引擎路径失败、provider 失败、未捕获错误 | 每个方法都打日志；只记错误 | 事件带 `session`、`seq`、`op`/`job`、`workspace`、`page`、耗时和原始错误。悬停、滚动、逐次按键、每次成功的单音编辑不记录。识别页事件包含选中模板、候选数、缓存命中、耗时和失败候选的错误摘要 |
| 日志只写本机，不记录原谱内容，不随工程导出 | 上传远程收集；把日志打入工程包 | 本地日志保留文件路径与原始异常以利排障，但不上传；工程包继续排除日志与机器路径。打包脚本不需要收拢日志 |

实现落点：[app_log.dart](../../lib/data/services/app_log.dart) 负责结构化事件、JSONL 写入与轮转；[logging.dart](../../lib/app/logging.dart) 负责错误钩子与 Riverpod 观察者；[logs.dart](../../lib/ui/features/logs.dart) 提供 `LogButton` 和嵌套宿主；[main.dart](../../lib/main.dart) 在组合根创建 `AppLog`，注入 `logProvider` 并注册观察者；[providers.dart](../../lib/app/providers.dart) 的 `logProvider` 在测试中默认返回内存日志。事件与字段清单见[技术架构第 7 节](../architecture.md#logging)。

## 后果与限制

- 新增直接依赖：`talker` 5.4.4、`talker_flutter` 5.4.4、`material_ui` 1.14.0；传递引入 `share_plus`、`cupertino_ui`、`win32` 等，`windows/flutter/generated_plugin_registrant.cc` 随 `flutter pub get` 更新。发布构建必须验证分享插件可编译。
- 应用内 `TalkerScreen` 只显示本次进程的内存历史（上限 2000 条）；磁盘 JSONL 跨启动保留，但当前不会在读回后重新灌入查看器。“Share logs file”导出的是格式化后的本次历史文本，不是 JSONL 文件；完整历史请直接读取 `logs/duoscore.log`。
- 写入在 UI isolate 上串行排队，逐行 `flush`。退出请求触发 `onClose` 时 `AppLog.close` 等待队列；普通窗口关闭、强制终止或崩溃可能不经过该回调（沿用原有 `AppLifecycleListener` 路径），已写行仍保留，最多丢失在途一行。磁盘满或目录不可写后本次运行不再尝试文件输出，内存历史与控制台不受影响。
- 轮转按文件大小触发；单个事件超过 2 MiB 时会独占文件。总占用上限约为 2 MiB ×（当前文件 + 4 个轮转文件）。
- `session` 每次启动生成；`op` 如 `open-1`、`save-1`、`export-1` 仅在本次进程内唯一；`job` 是识别队列写入数据库的批次 ID，可在日志与工作区间对照。
- 事件名和字段是日志读取契约；后续修改以增量为先，必要改名时同时更新架构文档。`debug` 级别事件只在开发构建控制台可见，但始终写入 JSONL 与查看器。
- 若未来整个界面迁移到 `material_ui`，可删除 `LogViewerPage` 的嵌套 `MaterialApp`。当前没有远程汇总、日志级别配置项或文件回放功能。

[技术架构](../architecture.md) · [Flutter 依赖选型](../flutter-packages.md) · [开发任务清单](../tasks/todo.md)
