# DuoScore 技术架构

[文档首页](README.md) · [产品规则](requirements.md) · [决策与备选方案](decisions/0001-offline-overlay.md)

## 1. 系统边界

Windows 本机 Flutter 应用采用 MVVM、Repository、Service 和独立领域层。Flutter 负责桌面交互和渲染，Audiveris 作为本机独立进程工作，纯 Dart 领域代码处理校验、唱名、排版与人工修改合并。无需后端服务或联网。P1 已实现阅读器和本机工作区。P2 已接入本机识别和任务恢复。P3 已接入音高校验、唱名转换和区间修正。P4 已接入原谱叠加、和弦分组、筛选与疑点定位。P5 已接入原稿避让、受限重排与冲突清单。P6 已接入人工编辑、历史记录、锁定和跨批次合并。P7 已接入可移植工程、崩溃恢复和 PDF 导出。

采用 [Riverpod 3 + Drift / SQLite](flutter-packages.md)。Riverpod 组装服务并管理界面状态。应用内可编辑的结构化数据统一提交到 Drift，工作区数据库保存当前修订。可移植工程从指定修订生成。详见 [ADR-0002](decisions/0002-riverpod-drift.md)。

```mermaid
flowchart LR
  V[View 与 Painter] -->|操作| VM[Riverpod ViewModel]
  VM --> UC[领域用例]
  VM -->|观察快照| R[Repository 接口]
  UC --> R
  UC --> E[音高校验 / 唱名 / 布局 / 匹配]
  D[Repository 实现] -.实现.-> R
  D --> S[PDF / 进程 / 文件服务]
  D --> DB[Drift DAO / SQLite 工作区]
  DB -->|查询流| D
  S --> A[Audiveris]
  S --> F[本地 PDF 与工程文件]
```

| 计划目录 | 职责与限制 |
| --- | --- |
| `lib/app/` | 根部 ProviderScope 组装应用级数据库、服务和仓库，按工作区 ID 隔离工程依赖。构造注入，应用退出统一关闭数据库 |
| `lib/ui/features/{home,recognition,editor,settings}/` | View 处理输入，Notifier / AsyncNotifier 实现 ViewModel。Consumer 按需监听选择、进度与可见页投影。悬停和拖动预览留在控件内部 |
| `lib/ui/core/` 与 `editor/painters/` | PDF 底图、数字、可选调试框、选择和辅助线分层。事件先转为页面坐标，绘制时不触发识别 |
| `lib/domain/models/`、`repositories/` | 不可变乐谱、标注及工程模型，定义存取接口。使用独立点、矩形和变换值类型，避免依赖 Flutter、XML、进程 |
| `lib/domain/engines/` | geometry、notation、collision、layout、matching 和字体选择评分等纯算法。相同输入、字体度量和参数产生相同结果 |
| `lib/domain/use_cases/` | 导入、识别、校正、生成、局部重排、重识别合并、保存和导出。限定失效范围，命令可撤销 |
| `lib/data/models/`、`repositories/` | 适配 OMR、MusicXML 和工程格式，将 Drift 行映射为领域对象。仓库实现跨表事务与修订检查，暴露查询流 |
| `lib/data/database/` | Drift 数据库、表、DAO、查询、索引、schema 版本和迁移。生成的行类型不进入领域层和 UI |
| `lib/data/services/` | PDF 渲染与写入、Audiveris 进程、临时文件、归档和偏好设置。返回原始结果与分类错误 |

P1 使用 pdfrx 和 PDFium 读取并渲染页面，`lib/domain/page_geometry.dart` 统一坐标，`lib/domain/library_repository.dart` 定义仓库接口。`lib/app/providers.dart` 组装文件选择、最近工程、工作区修订和单文档渲染缓存。首页位于 `lib/ui/features/library.dart`，阅读器与视口位于 `lib/ui/features/editor/`。[实现与验证](verification/P1.md) 记录了缓存上限与已测输入。后续候选包括 xml 与 archive 解析、Freezed 值对象、shared_preferences 应用偏好。P7 之前验证向已有 PDF 追加矢量内容及嵌入字体。

只有应用组装层和界面依赖 Riverpod，领域层不接触 Ref、BuildContext 或 Drift。按工作区和页号监听标注、按任务 ID 监听进度。取消视图订阅时保留应用数据库和后台任务。关闭工程时先阻止迟到写入、停止派发并回收进程，再释放工程级订阅。

## 2. 从 PDF 到可校对的音符

1. **导入**。只读打开 PDF，记录文件摘要、页序、MediaBox、CropBox、旋转角和单位。低分辨率试渲染估计谱线间距，再选择识别分辨率。无谱线页允许保留为封面或空白页。
2. **预处理**。对识别副本裁剪、旋转、纠偏或降噪，保存每一步的正逆变换和输出宽高。尽量把同一份已知尺寸的图像交给引擎。原稿始终用于显示、避让与导出。
3. **外部识别**。先读取原 PDF 的字体线索，再按下节策略确定一至三个候选。每个候选由 Dart Process 直接传递参数数组，在独立任务目录运行 Audiveris。记录引擎版本、配置、输入页和输出清单。优先验证通过 `-run` Java 扩展一次提取符头边界和音乐属性，备选为解析 `.omr` 并用 `.mxl` 核对。[P0 对照](verification/P0.md) 已验证 Java 扩展与 OMR 几何信息一致，选定 Java 联合提取。P2 已由 Dart Process 适配器接替 P0 调度。Python 只承担单页灰度渲染和字体线索收集，Java 扩展输出带字段头、行数校验的 TSV。
4. **归一化**。以页、系统、谱表、小节、声部、和弦和空间关系核对音符。不得按 XML 顺序强行配对。MusicXML 的小节相对位置不能直接用作页面坐标。未能唯一关联的对象进入问题列表，保留来源。
5. **校验**。沿局部谱线曲线取符头横坐标处的线高，按半个线间距一个自然音级估算线间位置，再结合局部谱号推导音名与八度。按时序核对调号、临时变音、延音和八度移位，区分已解析的实际音高与待解析的记谱音高。与引擎结果不一致时提示，几何一致也不能排除共享的谱号错误或漏音。
6. **生成**。先应用人工音乐校正，再按唱名区间生成数字、升降号、八度点。构造标注组，测量组合字形，排版后应用显示覆盖并复查碰撞。手工内容和字号须在候选测量时已计入。

参考依据见 [Flutter 官方架构指南](https://docs.flutter.dev/app-architecture/guide)、[Audiveris 命令行与扩展](https://audiveris.github.io/audiveris/_pages/guides/advanced/cli/)、[OMR 工程格式](https://audiveris.github.io/audiveris/_pages/reference/outputs/omr/)、[导出信息损失](https://audiveris.github.io/audiveris/_pages/tutorials/quick/export/)及 [MusicXML 导出实现](https://github.com/Audiveris/audiveris/blob/master/app/src/main/java/org/audiveris/omr/score/PartwiseBuilder.java)。P0 报告须记录实际使用的版本与源码修订。

<a id="font-selection"></a>
### 2.1 自适应选择符头模板

[Audiveris 字体说明](https://audiveris.github.io/audiveris/_pages/guides/specific/fonts/)将 Bravura、Leland、Primus 列为标准字体。HEADS 步骤使用符头模板匹配。DuoScore 的选择结果只描述本次识别使用的模板，不能据此断言 PDF 的原始字体。谱号和调号仍按音乐识别结果单独核验。

| 组件 | 输入与输出 |
| --- | --- |
| PDF 字体读取服务 | 在原 PDF 栅格化之前，按页收集实际使用的字体名、来源及可靠程度。去除形如 `ABCDEF+` 的子集前缀，统一大小写后按明确别名匹配。仅有全文件资源列表、文字字体、备用字形或信息缺失时记录为弱线索 |
| Audiveris 适配器 | 每个候选使用相同输入图、分辨率、变换和引擎版本，独立输出目录和全新识别上下文。按官方 CLI 的 `-constant org.audiveris.omr.ui.symbol.MusicFont.defaultMusicFamily=Leland` 形式替换候选值。P0 用实际运行时设置或提取器读回生效字体，不能只记录请求参数 |
| 领域选择器 | 接收页面线索、工程及单页模式、各候选统计和版本化阈值。返回选中模板、状态、评分分项、原因及是否需要校对。输入不含人工真值 |
| 识别仓库 | 只将获选结果交给归一化和后续合并。保留候选摘要、有效配置和耗时。P0 写本地报告，P2 起通过 Drift 保存，Riverpod 按页展示 |

**执行顺序**

1. 对无谱页返回“无谱”。有谱线但未检出符头时仍需执行失败判定，不能仅因首个模板输出为空就跳过。
2. 解析单页设置和工程默认。手动模式只跑指定模板。自动模式先尝试有明确音乐符号使用证据的唯一候选。仅在质量达标且没有冲突时提前结束。对缺失、混合、无法证实或低质量线索，在同一页补齐三个候选。可从代表页获取后续尝试顺序，不能将首页决定直接套用到其他页。
3. 按固定顺序串行试跑，每页每个候选最多执行一次，复用已完成的获选结果。先剔除执行失败、模板未生效、不可解析或几何映射失效的结果。取消时停止后续候选，未完成的比较不能记为成功。
4. 使用归一化质量分比较候选。正向依据包括符头可信度、匹配局部线间位置的比例、适用符头与符干或和弦的关联率、可核对小节的节奏一致度。扣分项包括同一位置重复符头、无依据的孤立检测和疑似遗漏区域。全音符等无须符干的情况从对应分母中排除。缺失分项重归一化并记录原因，证据不足不得提前结束。音符总数只作诊断。
5. 在调试集确定并冻结分项权重、最低可用分、提前结束阈值和近似平分差值，保存配置版本。可用候选按得分降序选择，完全同分时先取可靠的页面线索，再按 Bravura、Leland、Primus 顺序决定。近似平分、低于提前结束阈值或自动比较时部分候选失败均标记待校对。全部失败或低于最低可用分时返回未解决，保留旧结果。验证方法见 [M7](acceptance.md#m7)。

### 2.2 任务契约

| 接口 | 输入、输出和失败处理 |
| --- | --- |
| `recognize(request)` | 输入文档摘要、页集合、图像变换、工程模式、单页覆盖、选择策略版本、其他配置、引擎版本、任务 ID 和起始修订。按页返回成功、无谱、失败或取消及逐页模板诊断，部分失败不清空成功页 |
| `progress(jobId)` 与 `cancel(jobId)` | 进度以页和步骤呈现，未知耗时显示当前步骤；`JobProgress.fraction/percent` 把已完成页与当前页的阶段权重合成 0–1 总进度供 UI 显示百分比（`检查引擎` 0、`准备页面` .1、`渲染页面` .2、候选模板 .4/.6/.8、`提交识别结果` .9；未知阶段按 .3 估算，页提交完成后 `completed` 加一并计入 100%）。取消后停止派发并回收该任务的子进程，迟到事件不得提交 |
| `relayout(scope, constraints)` | 输入范围、样式和固定障碍，返回新位置、冲突原因和受影响 ID。范围外对象只参与避让 |
| `merge(previous, candidate)` | 输出已匹配、待确认、未匹配及改动摘要。提交前检查工程修订，过期结果需要重新合并 |
| `save(snapshot)` 与 `export(snapshot, target)` | 使用同一不可变快照。失败保留原文件及未保存状态，成功返回目标文件与告警 |

页面任务依次经历排队、预处理、候选识别与解析、模板选择和完成，可转入失败或取消。缓存键包含源摘要、页号、渲染及预处理配置、引擎和适配器版本。每个候选额外按模板名隔离。选择决策再按有效模式、字体线索摘要和评分配置版本区分。只改阈值可复用有效的候选统计重新评分，缺项再补跑。识别输入不变时，改色或切换唱名只更新下游。记录成功页检查点，中断后验证摘要再恢复。临时目录按任务隔离，日志默认不记录原谱内容。

## 3. 坐标和排版

**唯一持久化坐标**采用显示方向下的可见 PDF 页面，左上为原点，向右、向下为正，单位为物理 pt。原始 PDF 用户空间由独立变换适配，包含裁剪偏移、旋转、纵轴方向和单位比例。

| 变换 | 用途 |
| --- | --- |
| Tpdf，PDF 原始空间 → 页面 pt | 导出用逆变换，避免重复旋转或裁剪 |
| Timg，页面 pt → 识别图像像素 | 包含渲染缩放与预处理。符头边界四角经逆变换回到页面 |
| Tview，页面 pt → Flutter 逻辑像素 | 包含页面在滚动区的位置、平移、缩放。指针用逆变换命中，设备像素比只用于栅格化 |

分别验证识别误差和纯坐标往返误差。变换不可逆或输出图像尺寸不一致时停止自动落点并报告页号。禁止只用整页宽高比例猜测裁剪后的原位。

### P4 基础标注

[布局引擎](../lib/domain/engines/layout/annotations.dart)以系统、引擎字形 ID 与符头框识别共享符头，合并引用及声部。没有字形证据时保留独立 ID。按系统和和弦 ID 分组，各成员保留原谱表。按原谱符头的纵坐标从上到下排列，用局部线间距的 1.15 倍作为数字高度，限制为 5–18 pt。缺少线间距时回退到符头高度。优先放在下方，同列纵排，页底空间不足时换到上方。

[叠加画笔](../lib/ui/features/editor/painters/mark_painter.dart)使用自绘矢量路径。数字、升降号和八度点共用领域层的组合边界与坐标变换。鼠标命中先检查符头，再检查独立数字边界。高亮、临时对照和页内筛选只保留在阅读会话，配色模式按工作区保存。

[标注 DAO](../lib/data/database/annotation_store.dart)在识别检查点、音乐校正事务中写入布局，比较新旧内容后只更新变化记录。旧库首次进入阅读器时逐页补全。Riverpod 按工作区和页号监听当前发布批次，疑点按全谱活动批次查询。标注层与 PDF 底图分别绘制。

### P5 排版过程

1. [识别预处理](../assets/omr/prepare_page.py)将原稿灰度 <240 的像素标为占用，按页和批次保存 zlib 压缩掩模及变换。旧批次首次主动排版由 PDFium 补图。[独立 Isolate](../lib/data/services/layout_service.dart)解压并构建[积分图和空间索引](../lib/domain/engines/collision/occupancy.dart)。超过 1200 万像素时按块做逻辑或，保留细线。用带安全距离的矩形查询原稿，标注互相避让时双方各留间距。
2. 用局部谱线间距确定候选距离与字号，用同一字体度量生成数字、变音和点的边界。同谱表同小节中，起音偏移一致且横距不超过 1.5 个谱线间距的声部临时合为一列。起音证据不全时横距上限收紧到半个间距。按原谱符头纵坐标排序，保留和弦、声部和编辑身份。单独保留每个成员的命中区域。
3. 在下方、上方、谱表间及允许的水平范围内生成候选。剔除越界、碰到原稿或锁定项、低于最小字号的方案。优先满足硬约束，再比较离锚点的距离、水平偏移、换边、基线变化和缩小幅度。
4. [排版引擎](../lib/domain/engines/layout/adaptive.dart)默认执行[两轮排版](verification/below-first.md)。第一轮按系统和谱表独立试排下方的 19 条基线，选择可容纳原字号列数最多、同分时最近的一条，固定所有能放下的列。单音与和弦首音按数字中心对齐，升降号和八度点计入避让。第二轮仅对剩余列搜索八个方向，比较与基线的距离、横移、换边及缩小代价。同列整体移动，遵守水平偏移上限和相邻起音中点限制，避开相邻谱表。局部重排考虑同列已固定标注的上下顺序。范围外、人工定位和锁定组作为固定障碍。有限搜索找不到解时保留 ID 和锚点，写入原稿、邻近标注或几何限制导致的疑点。
5. 画布与导出共用页面级绘制描述，字体替换须重新测量并提示。冲突、选框、高亮、辅助线只存在于编辑图层。

[排版设置](../lib/ui/features/editor/layout_dialog.dart)通过 [LayoutRepository](../lib/data/repositories/layout_repository.dart)按组、小节、页或全谱重排。参数版本 1 存在 styles 的 layout/page 和 layout/组ID 下。先在事务外计算各页，再校验工程修订和活动批次，一次提交全部目标页、参数、掩模、标注、疑点和一次修订递增。范围外记录保持原值。音乐校对时按当前批次的页设置与局部覆盖重新计算。Riverpod 监听当前页和全谱疑点。详见 [P5 验收](verification/P5.md)。

## 4. 数据归属和人工修改

| 数据 | 关键字段和规则 |
| --- | --- |
| Document / Page | 源摘要、页 ID、页面几何、变换、谱表组和修订号 |
| Staff / Measure / ContextEvent | 谱线、局部间距、范围、谱号、调号、八度移位及生效位置。声部与谱表独立 |
| RecognizedNote / Chord | 内部稳定 ID、引擎来源 ID、符头框、记谱及实际音高、声部、谱表、和弦引用与可选证据。共享符头只画一次，跨谱表用引用关联 |
| Correction | 作用对象或区间、校正内容、来源和修订。保留原始识别值。人工新增音符单独持久化 |
| Annotation / Group | 音符引用、自动内容及位置、人工文字及位置、样式差异、锁定快照、隐藏或删除标记、组内次序。允许未绑定的人工标注 |
| ReviewIssue | 类别、页和锚点、证据、影响范围、待处理或已确认状态。识别疑点与排版冲突分开统计 |

一次拖动、一次批量改色或一次重识别合并各构成一条可逆命令。样式逐属性继承。锁定时保存有效显示快照，解锁后重新比较当前音乐结果。删除自动标注时保留删除标记，防止重新生成后复活。

重识别先匹配页与谱表，再按小节、中心距离、邻音、音高和和弦上下文建立一对一候选。内部 ID 独立于引擎 ID。只有唯一且可信的匹配才能自动迁移修改；歧义、消失、拆分或合并的音符保留旧数据和预览供人工选择。未经确认不得覆盖旧结果。用户明确放弃前，未绑定修改跟随工程保存。

### P6 编辑与恢复

- [编辑模型](../lib/ui/features/editor/edit_model.dart)处理选择、框选、自由拖动与可选吸附预览。拖动简谱数字在阅读和编辑模式下都可用：按下命中的标注即开始移动（`begin(box: editing)`），松手由 `Reader.submit` 经 `Editor.patch` 提交为一条可撤销的“移动标注”命令；拖动空白在阅读模式下平移页面，在完整编辑模式下框选。`snap` 默认关闭（`snappedDelta` 仅在对齐需要时由编辑面板开关启用），因此数字跟随指针落在任意位置。锁定标注不响应拖动；越界位置保留并在右侧提示。[领域层](../lib/domain/use_cases/edit_marks.dart)按默认、工程、页面、谱表、小节、组、标注逐属性求值。原始自动坐标与手动坐标分开保留。组内间距、八度点和字号进入布局测量，颜色单独覆盖。锁定保存有效显示快照，音乐结果变化时面板提示。
- [编辑仓库](../lib/data/repositories/editor.dart)按工作区和页保存人工覆盖、补漏、预设和删除标记。补漏使用独立 ID，纳入 MusicStore 的音乐校对。Riverpod 订阅同一 SQL 查询读出的自动结果和人工覆盖，保证页面读到同一修订。原稿检测在独立 Isolate 只使用前景掩模和可传递的几何数据。
- [命令历史](../lib/data/repositories/edit_history.dart)按操作范围比较事务前后的可编辑行，成功提交后才把差异加入会话栈。回放前校验当前行与预期快照，拒绝覆盖后来写入的内容。每次撤销、重做单独递增工程修订。识别作业、引擎缓存和原稿不回滚。
- [批次匹配](../lib/domain/engines/matching/reconcile.dart)要求同系统、谱表、小节，距离不超过两侧较小谱间距的 0.55 倍，候选双向唯一，音高、变音、声部与和弦对应一致。[合并](../lib/data/repositories/merge_edits.dart)在确认时复查活动批次、候选和修订。明确匹配保存原编辑身份，其他项保留原符头、标注、覆盖、音乐校对和原因。重识别与切换批次分开，预览过期需重新打开。

### 4.1 P3 的音乐上下文与校正

- [页面预处理](../assets/omr/prepare_page.py)提取水平可见的 SMuFL 和标准 Unicode 高低谱号字形原点，与符头字体投票分离。[解析器](../lib/data/services/note_parser.dart)在局部谱表中心上下一个谱线间距附近匹配谱号，容差为 0.32 个间距。旋转页、无可靠字形或同位冲突时跳过。[Java 适配器](../assets/omr/DuoExtract.java)按实际谱表和符头横坐标查找 Audiveris 谱号，沿谱线中轴采样原图，忽略谱线像素，用多档大小的 Bravura 高、低音谱号模板补查换号。TSV 追加引擎谱号横坐标、图像谱号和位置、小节内起音时间。解析器 v4 将 CLEF 行与符头分开读取，兼容旧 TSV。识别页详情保存所选模板的谱号框，使用 PDF 显示坐标。界面按活动批次读取，在符头层绘制紫色边框。行末预告谱号无需依附后续音符，框不参与音符计数、编辑或导出。
- [音乐上下文](../lib/domain/use_cases/score_music.dart)依次处理系统、横坐标、同位符头。[谱号时间线](../lib/domain/engines/geometry/clef.dart)在各系统各谱表中独立生效，按位置比较引擎、图像与 PDF 证据。人工修正持续到下一明确事件，换号时按新谱号和线间位置重算音级，应用调号、临时变音和八度线。冲突保留疑点和引擎原值。按谱表、小节、自然音级与八度跟踪临时记号，延音按来源 ID 继承键盘实际音高。Audiveris 的 alteration 已解析，八度线另行处理。其他输入可以用 alterResolved 和 shiftResolved 显式标记解析状态。
- [唱名转换器](../lib/domain/engines/notation/notation.dart)用音名级差确定数字和八度组，半音差确定升降量。首调需要确认参考音，调号改变后重新核对候选。唱名以本页小节为边界，存储为左闭右开区间。不同页的引擎小节编号独立，当前不推断跨页延音和唱名延续。
- [音乐数据访问层](../lib/data/database/music_store.dart)把初始推导结果和疑点写入识别页事务。旧库首次读取时按页补齐。编辑时在事务外重放本页上下文，按稳定 ID 比较结果，只写入变化项。事务检查活动批次和工作区修订，更新校正、事件、疑点和修订。失败整体回滚。Riverpod [校对模型](../lib/ui/features/music/music_model.dart)只刷新当前批次的音乐数据。

## 5. Drift 本地工作区

每个 Windows 用户在应用支持目录使用一个 SQLite 数据库，按 `workspaceId` 隔离打开的工程实例。工程包保留稳定的 `projectId` 和对象 ID，同一工程导入为副本时分配新工作区 ID。业务唯一键和外键包含工作区范围，连接启用外键约束。原稿导入时先复制到受管目录并校验摘要，再登记入库。失败时只清理本次未引用的临时副本。缩略图、渲染缓存和识别中间图可重建，不写入大块图像表。

### 5.1 按阶段建表

表名为设计建议。按首次使用的阶段建表和索引，每次变更提供对应的版本升级路径。

| 阶段 | 表或关系 | 约束和常用查询 |
| --- | --- | --- |
| P1 | `projects`、`pages` | 工作区 ID、工程 ID、源摘要和受管路径、最近打开时间、当前修订和最近归档修订。工作区内页序唯一 |
| P2 | `recognition_jobs`、`recognition_pages`、`systems`、`staves`、`measures`、`notes`、`chords` | 每任务每页一个检查点。按页和识别批次读取候选，区分当前和待合并批次。和弦成员可跨谱表，声部与谱表分离 |
| P2 | `recognition_font_trials` 与页级决策字段 | 工作区、任务、页、批次和模板联合唯一。记录请求与生效模板、有效模式、分项、失败、耗时和策略版本。获选模板、原因与页面结果同事务提交，试跑不直接更新正式音符 |
| P3 | `context_events`、`corrections`、`review_issues` | 谱号、调号、唱名区间及音乐校正按谱表和位置查询，疑点按工作区、状态和页序导航 |
| P4–P5 | `annotations`、`annotation_groups`、`styles`、`project_settings` | 按页查询自动布局与显示覆盖，保留组内次序及样式作用域。排版冲突写入问题表 |
| P5 | `page_masks` | 按工作区、页、批次保存压缩前景和像素比例。Drift v5 迁移备份旧库，旧批次按需补图 |
| P6 | [Drift v6](../drift_schemas/schema_v6.json) 的 `edit_layers`、`pending_edits` | 保存锁定、删除、手工新增、样式差异和未绑定修改。保留旧锚点及完整修改内容，不随识别批次级联删除 |
| P7 | [Drift v7](../drift_schemas/schema_v7.json) 的 `archive_links` | 记录上次归档位置和修订、恢复状态。应用路径和机器相关字段留在本机 |

### 5.2 事务与故障边界

P2 实现见 [RecognitionQueue](../lib/data/repositories/recognition_queue.dart)、[RecognitionStore](../lib/data/database/recognition_store.dart) 和 [进程组管理](../lib/data/services/process_tree.dart)。任务由应用持有，一次一个任务、逐页串行，面板仅订阅进度。每个任务 ID 同时标识该任务各页的识别批次。按工作区和页号分离当前与待确认批次，候选缓存存放在 recognition_cache，发布指针在 page_publications，工程与单页设置在 recognition_settings。本机工具路径由 SharedPreferencesAsync 管理。

程序退出时取消在途进程。意外退出后重新连接，将未完成页标记为可恢复。用户点击恢复时重新校验原稿、版本、配置、候选摘要和结果行数。Windows Job Object 将回收范围限制在本次启动的进程树。

- **识别**。在事务外执行 Audiveris 和解析。提交前复查工作区、任务、取消状态、源摘要和页批次。页结果与完成检查点同一事务写入，重复回调不得重复插入。启动时将中断任务保留为可恢复，仅重试缺失或失效页。重识别结果先进入候选批次，待用户确认后再更新当前批次和人工绑定。
- **编辑**。预览不落库。松手或确认批量操作时，按预期修订检查并在同一事务写入修改、关联问题和新修订。任何一步失败全部回滚。成功后才更新会话撤销栈。撤销与重做各自提交新修订，恢复对应内容。首版不要求跨重启保留撤销栈，已提交的编辑结果必须恢复。
- **读取**。DAO 按页和任务提供查询流，仓库将完整查询映射为不可变投影。跨表画布状态按一致修订读取，避免拼接出半次编辑。UI 过滤相同投影，底图缓存键独立于标注修订。长耗时的计算、进程等待和文件压缩都在事务之外。
- **升级**。数据库 schemaVersion 与工程清单 version 分别演进。P1 留存初版 schema，后续每次变更先备份、测试从旧库升级并核对外键、对象数和关键字段。遇到未知新版本或迁移失败，保留可恢复副本并提示，禁止删库重建。

参考 [Drift 事务](https://drift.simonbinder.eu/dart_api/transactions/)、[查询流](https://drift.simonbinder.eu/dart_api/streams/) 和 [迁移测试](https://drift.simonbinder.eu/migrations/)。

## 6. 可移植工程、导出与运行资源

P7 使用 [ProjectArchive](../lib/data/repositories/project_archive.dart) 串行保存同一工作区。[ProjectPackage](../lib/data/services/project_package.dart) 在后台 Isolate 写入和复读 ZIP，采用存储模式。v1 只接受固定路径、最多 5000 页和 256 MiB，校验 CRC、逐文件 SHA-256、页序、标注组成员和原稿几何。导入使用新的工作区 ID，Drift 根据表定义写入，失败时回滚并清理临时原稿。文件路径、原件保护和替换前后的摘要存放在本机。识别结果保留活动批次、待确认批次和每页最近完成的尝试，错误文本去除本机诊断细节。

[ExportPlan](../lib/data/services/pdf_export.dart) 提取同一修订的样式、筛选和可见标注，预检分离显示错误、排版冲突、待校对项及未决修改。缺少前景掩模时从本机原稿补图。[PDF 写入脚本](../assets/omr/export_pdf.py) 依照页面坐标逆变换追加矢量路径流，原始页对象继续保留。预览使用 PDFium 打开临时成品，确认后校验成品摘要再替换目标。详见 [P7 记录](verification/P7.md)。

1. **自动保存**。每次成功提交的工作区修订都是恢复点。任务进度、最近打开时间等本机元数据不增加内容修订。未归档或当前修订与最近归档修订不同的工作区，重启时可继续编辑。
2. **保存工程**。在一致的读事务内提取修订 R 和完整结构化快照，保留对应原稿引用。结束事务后再打包。目标替换成功才记录已归档修订 R。保存期间产生的 R+1 继续显示未归档。按工作区串行处理保存请求，写文件和数据库更新之间崩溃时，重启校验清单并保留较新的本机修改。
3. **打开工程**。校验归档和原稿，必要时迁移副本，再在新工作区事务导入，成功后切换界面。若本机已有更晚或内容不同的未归档版本，允许继续恢复或另开归档副本。失败不改变原工作区。
4. **导出 PDF**。读取指定修订生成输出，不更新工程归档修订。工程包不携带 SQLite 文件、日志、机器路径、运行中任务、页面缓存或会话撤销栈。

```text
example.duoscore                 ZIP 容器
  manifest.json                  格式版本、源摘要、页序、修订和引擎信息
  source/original.pdf            未改动原件
  recognition/score.json         页面几何、音乐事件、音符与稳定 ID、逐页生效模板、选择原因和策略版本
  annotations/page-*.json        自动结果、组关系、人工覆盖、锁定和删除标记。首页另含工程级预设
  corrections/edits.json         音乐校正及未匹配修改。手工新增记录在逐页覆盖中
  styles/styles.json             基础样式和排版规则
  settings/project.json          配色、识别模板默认值和单页覆盖。唱名随音乐校正，简谱显示字体随样式覆盖
```

- 保存前检查目标与原稿不同，写同目录临时文件、校验、再替换，保留最近可用备份。读入校验清单、引用、路径和解压额度。未知新版本提示兼容问题并禁止覆盖，旧版本迁移在副本上进行。
- 导出在原始 PDF 副本上增加矢量文字或轮廓和圆点，文本需嵌入可用字体。保留原始文本、矢量、扫描图像、页序和页面框。避免把整页截图当作最终文件。P0 先验证写入路线，P7 用独立阅读器和打印输出复核。
- 缩略图和当前视口分级缓存，按内存预算淘汰。识别初始限制单任务并发，按页释放高分辨率缓冲。大图运算放后台，界面仅接收当前修订的结果，实际预算见[验收规范](acceptance.md)。

## P8 · Windows 离线运行

- 运行入口保持 Flutter、Riverpod 和 Drift v7。可选的进程环境变量 `DUOSCORE_DATA_DIR` 仅替换工作目录，默认仍使用应用支持目录。0.8.1 完整包以 Platform.resolvedExecutable 的父目录定位 runtime，识别和导出共用该目录。检测到 DuoScore.runtime.json 或 runtime/audiveris 后，直接返回内置路径，不读取或覆盖旧偏好。普通构建沿用已保存设置、进程环境、构建默认值的优先级。
- [Audiveris](../lib/data/services/audiveris.dart) 初始化读取 5.11.0 JAR 目录。每个候选在读取缓存或启动 Java 前检查对应字体资源，缺少或空资源按候选记录。手动模式报告具体资源，自动模式允许其他候选继续并保留疑点。模板更改不影响已归档结果。
- 进度订阅跟随界面自动释放。关闭队列会等待在途任务结束和检查点落库。广播流停止发送后不等待暂停中的界面订阅恢复，避免从阅读器返回首页后关闭卡住。PDF 导出沿用受控子进程和隔离环境的启动路径，超时或失败时清理预览目录。
- [正式入口](../lib/main.dart)与[测量入口](../tool/verification/p8_window.dart)分开构建。测量入口使用同一阅读器、图层和缓存。打包前重新构建正式入口，核对原生 DLL 和随包脚本，解压到空目录后再验收。[离线部署](offline.md)和[复测说明](verification/P8.md)。

<a id="logging"></a>
## 7. 运行日志与诊断

应用采用 Talker 5.4.4 记录本机运行诊断，选型与取舍见 [ADR-0003](decisions/0003-talker-logging.md)。日志只写本机、不上传，默认不记录原谱内容、音符、工程数据或凭据；只保留事件字段、耗时、本机路径与异常。`.duoscore` 工程包不包含日志。

```mermaid
flowchart LR
  A["AppLog 门面 / 全局错误钩子 / Riverpod 观察者"] -->|"AppEventLog + level"| T["Talker"]
  T --> H["内存历史（上限 2000 条）"]
  H --> S["应用内 TalkerScreen"]
  T --> C["控制台（仅非 release 构建）"]
  T -->|"TalkerObserver"| F["JSONL 串行写入队列"]
  F --> L["数据目录 / logs / duoscore.log（2 MiB × 4 轮转）"]
```

- 组合根 [main.dart](../lib/main.dart) 在解析数据目录后创建 [AppLog](../lib/data/services/app_log.dart)，写入 `<数据目录>/logs/duoscore.log`，再通过 `logProvider`、`LoggingProviderObserver` 注入 [logging.dart](../lib/app/logging.dart) 的错误钩子与观察者。`DUOSCORE_DATA_DIR` 只替换数据目录，日志随之位于其 `logs/` 子目录。
- 平台退出请求触发 `DuoScore.onClose` 时，先记 `app.stopping`，依次关闭识别队列与数据库后记 `app.stopped`，并等待 `AppLog.close()` 排空写入队列。普通窗口关闭或强制结束进程可能不经过该回调（沿用原有 `AppLifecycleListener` 路径）；由于每行写入即刷新，仍会保留之前的事件，最多丢失在途一行。启动外层异常在记录 `app.start_failed` 后仍显示原有失败页并写 `stderr`。
- 每次进程启动生成 `session`（如 `s20261231-185012-a1b2`），每条记录带递增 `seq`。打开、保存、导出各用 `op`（`open-1`、`save-1`、`export-1`）关联开始、成功、失败或取消；识别用写入数据库的批次 `job` 关联任务与逐页事件。打开事件附带入口 `entry`：`cli`、`picker` 或 `recent`。
- 结构化字段直接写在事件上。`AppLog` 自身与观察者都吞掉格式化/写入异常；观察者回调不向 Talker 抛错。`AppLog` 仅在门面层而非 `lib/domain` 使用，领域算法保持纯 Dart。

### 7.1 事件

事件名为点分小写：第一段是类别，也用作 Talker 过滤键与应用内标题。级别遵循 `error`（不变量破坏）、`warning`（已降级/单页失败）、`info`（重要业务事件与完成）、`debug`（仅诊断细节）语义。

| 类别 | 事件 | 关键字段 |
| --- | --- | --- |
| `app` | `starting`, `started`, `start_failed`, `stopping`, `stopped`, `stop_failed`, `flutter_error`, `platform_error`, `file_picker_failed` | `data_dir`, `log_dir`, `pid`, `os`, `initial_path`, `recovered_pages`, `bundled_engine`, `library`, `context` |
| `library` | `open_started`, `open_succeeded`, `open_failed`, `open_cancelled`, `open_discarded`, `open_conflict` | `op`, `entry`, `kind`（`pdf`/`project`/`workspace`）, `path`, `workspace`, `name`, `pages`, `duration_ms`, `reason`，冲突另含 `local_revision`, `archive_revision`, `decision` |
| `recognition` | `started`, `rejected`, `init_failed`, `resume_checked`, `page_started`, `page_completed`, `page_failed`, `page_skipped`, `finished`, `failed`, `cancelled`, `action_failed`, `settings_failed` | `job`, `workspace`, `pages`, `resume`, `mode`, `dpi`, `early`, `timeout`, `page`, `template`, `status`, `trials`, `cache_hits`, `trial_errors`, `error_code`, `reason`, `state`, `completed`, `failed`, `duration_ms`, `action`, `provider` |
| `project` | `save_started`, `saved`, `save_failed`, `save_cancelled`, `export_started`, `exported`, `export_failed`, `export_cancelled` | `op`, `workspace`, `name`, `revision`, `target`, `save_as`, `staff`, `voice`, `hidden`, `pages`, `warnings`, `reason`, `duration_ms` |
| `render` | `failed` | `page`, `pixels`, `source`, `reason`（`empty` 时无异常） |
| `riverpod` | `provider_failed` | `provider` |
| `editor` | `action_failed`, `palette_failed`, `layout_failed`, `merge_failed` | 视入口附带 `action`, `workspace`, `page`, `scope`, `batch` |
| `music` | `edit_failed` | `workspace`, `page` |

不记录的示例：悬停、滚动、翻页、选框拖动、逐键输入、每次成功的单音编辑、PDF 文本或谱面内容。识别引擎的原始标准输出/错误仍留在任务目录的 `$label.log`；队列只记录作业/页级结果、选中模板、候选数、缓存命中、耗时与失败候选的错误摘要。页面渲染在抛出异常和返回空图像时都记 `render.failed`；导出预览的渲染同样记录。全局错误钩子记录 Flutter 框架错误与未捕获异步错误后，Flutter 框架错误仍链接原处理器（默认红屏/控制台输出保留）；Riverpod 只记录 provider 失败，不记录 add/update/dispose。

### 7.2 JSONL 记录

每行一个 JSON 对象。字段样例（实际字段随事件变化）：

```json
{"ts":"2026-12-31T10:50:12.345Z","seq":12,"level":"warning","event":"recognition.page_failed","category":"recognition","session":"s20261231-185012-a1b2","message":"第 3 页识别失败","job":"1798714853513721-78140227","workspace":"8f3a...","page":3,"status":"failed","template":"auto","reason":"[engine] 第 3 页识别失败","error_code":"engine","duration_ms":8421,"error_type":"RecognitionFailure","error":"[engine] 第 3 页识别失败","stack":"#0 ..."}
```

- 公共字段：`ts`（UTC ISO 8601）、`seq`（进程内递增）、`level`（`debug`/`info`/`warning`/`error`/`critical`）、`event`、`category`、`session`、`message`（人读消息，不含字段串）。
- 有异常时附 `error_type`、`error`、`stack`；非 Error/Exception 的抛出值只把文本附在显示消息中。保留字段名冲突时，业务字段改写到 `field_<name>`。
- 文件追加写入，单行写完即刷新；首次写入时若现有文件 + 新行超过 2 MiB 则轮转，保留 `duoscore.log.1`–`.4`（`.1` 最新），总量上限约 10 MiB。目录不可写或磁盘满时本次运行停用文件输出，控制台与内存历史继续工作。
- 应用内 `TalkerScreen` 只展示本进程的内存历史（上限 2000 条）；跨启动历史只在 JSONL 文件中。“Share logs file”导出的是格式化后的本次内存历史，不是 JSONL；查看完整历史应读取日志文件。应用内列表由 [logs.dart](../lib/ui/features/logs.dart) 通过嵌套 `material_ui.MaterialApp` 承载，因为 `talker_flutter` 5.4.4 的界面依赖 `material_ui` 的本地化与主题，而本应用其余界面仍使用 `flutter/material`。
- `logProvider` 在测试中默认返回 `AppLog.inMemory()`，需要断言日志的测试覆盖为内存记录器；JSONL、轮转、错误钩子、Riverpod 观察者、打开流程、识别队列与日志查看器测试见 `test/logging_test.dart`、`test/log_viewer_test.dart`。

<a id="theming"></a>
## 8. 外观主题与国际化

主题与语言设置在同一处管理，选型与取舍见 [ADR-0004](decisions/0004-theme-and-i18n.md)。两者都可即时切换并保存在本机，不改变工程数据、识别结果或日志格式。

### 8.1 色板与主题

[style.dart](../lib/ui/style.dart) 定义语义色板 `AppPalette extends ThemeExtension<AppPalette>`，界面通过 `context.colors` 读取；[buildAppTheme](../lib/ui/style.dart) 按亮度生成 `ThemeData`：设置 `ColorScheme`（primary/onPrimary/secondaryContainer/onSecondaryContainer/surface/onSurface/outline/error）、`scaffoldBackgroundColor`、圆角按钮（Filled/Text/Outlined）、输入框、Chip、浮动 SnackBar、Tooltip、进度条与滚动条、对话框/弹出菜单/底部面板的圆角与层级、分割线与文本选择颜色，并挂载对应色板。`MaterialApp` 设置 260ms 的主题过渡，首页与阅读器切换用 240ms 淡入淡出；Material 按钮、输入框、Chip、SnackBar、Dialog 与菜单因此自动适配；自绘组件和自定义背景显式取色。

| 语义 | 浅色 | 深色 | 用途 |
| --- | --- | --- | --- |
| `paper` | `#f7f9f8` | `#0f1716` | 页面/Scaffold 背景 |
| `surface` | `#ffffff` | `#162422` | 顶栏、底栏、卡片、面板、对话框 |
| `ink` | `#192f32` | `#e7f0ee` | 主要文字与图标 |
| `muted` | `#586c71` | `#9fb3af` | 次要文字与占位 |
| `teal` / `onTeal` | `#116b60` / 白 | `#5fd6c2` / `#04211d` | 品牌、主操作、选中态 |
| `line` | `#dce4e2` | `#3a5450` | 边框与分割线 |
| `mint` | `#def2eb` | `#173a34` | 选中/柔和强调背景 |
| `hero` | `#e0f1ea` | `#173029` | 首页主卡片背景 |
| `canvas` | `#e2e8e8` | `#0b1110` | 阅读器与导出预览画布底 |
| `page` | 白 | 白 | 始终白色的 PDF 纸面 |
| `warning` / `error` / `danger`+`onDanger` | `#a34418` / `#b3261e` / `#9c3727`+白 | `#ffb36b` / `#ff9e8e` / `#9c3727`+白 | 警示、错误文字、错误横幅 |
| `shadow` | `#280e242d` | `#99000000` | 纸面投影 |
| `heroEnd` | `#f2f3e7` | `#1e2e28` | 首页主卡片与设置对话框头部渐变终点 |
| `surfaceAlt` | `#eef3f1` | `#1c2f2c` | 次级表面、深色 SnackBar 底色 |
| `accent` / `accentSoft` | `#9a5a08` / `#fbefd9` | `#f2c078` / `#33291a` | 暖色点缀（≥4.5:1）与柔和强调背景 |

**白纸边界。** PDF 页面及其上的简谱数字、符头框、选择/悬停/问题强调、布局选框与坐标标记始终画在白色纸面上，颜色固定，不随应用主题反转（[mark_painter.dart](../lib/ui/features/editor/painters/mark_painter.dart)、[heads_overlay.dart](../lib/ui/features/recognition/heads_overlay.dart) 的 `_Boxes`、[viewport.dart](../lib/ui/features/editor/viewport.dart) 的 `LocatorPainter`、首页 `_Sheets` 插画）；只有纸外画布底、投影、缩略图外框与面板跟随色板。Talker 日志查看器是独立的嵌套 `material_ui` 应用，继续使用固定的深色控制台主题；只把标题和返回提示本地化。

### 8.2 设置与持久化

- [app_settings.dart](../lib/app/app_settings.dart)：`AppSettings(themeMode: ThemeMode.system, locale: AppLocale.zh)`；`parseThemeMode`/`parseAppLocale` 校验未知值并回退默认；`AppSettingsStore` 抽象由 `PrefsSettingsStore`（`SharedPreferencesAsync`）实现，测试用 `MemorySettingsStore`。键为 `appearance.themeMode`（`system`/`light`/`dark`）与 `appearance.locale`（`zh`/`en`）。
- [main.dart](../lib/main.dart) 在创建日志后读取偏好为 `initialSettings`，调用 `LocaleSettings.setLocale` 并记录 `app.settings_loaded`；`ProviderScope` 用 `appSettingsProvider.overrideWith` 注入控制器与同一存储。偏好读取失败回退默认值；写入失败保留本次会话的内存选择。
- [DuoScore.build](../lib/app/duoscore.dart) 监听 `appSettingsProvider`，把 `theme`/`darkTheme`/`themeMode` 与 `locale`/`supportedLocales`/`localizationsDelegates` 交给 `MaterialApp`。默认主题跟随 Windows；默认语言固定为简体中文（不跟随系统语言），避免既有中文工作流与测试在英文系统上意外切换。
- [settings.dart](../lib/ui/features/settings.dart) 的 `AppSettingsDialog`（由左侧栏“外观”或 `showAppSettingsDialog` 打开，`AppSettingsButton` 仍可独立使用）：圆角 `Dialog` 带渐变头部（图标、标题、说明、关闭按钮）、分组标签与底部“偏好仅保存在本机”提示；`ChoiceChip` 选择 跟随系统/浅色/深色 与 简体中文/English，点击即调用控制器并重建整个应用。
- 应用级左侧导航栏（leftbar）在 [leftbar.dart](../lib/ui/features/leftbar.dart) 的 `AppLeftBar` 中实现，由 [duoscore.dart](../lib/app/duoscore.dart) 放在 `Scaffold.body` 的 `Row` 最左侧，与首页/阅读器内容并列，因此两个页面共享同一入口。展开宽 224、折叠宽 72（`AnimatedContainer` 200ms）；展开时顶部为品牌（点击回首页）与折叠箭头，下面依次为“导航”分组（首页、打开乐谱）、“当前乐谱”分组（阅读器中显示文件名去扩展名的胶囊选中态）以及底部固定的“运行日志”“外观”入口。折叠后只保留品牌图标、折叠箭头与各入口图标，tooltip 保留可访问名称；内部 `LayoutBuilder` 根据实际宽度决定图标态或文字态，`_RailItem` 在宽度小于 112 时切换为居中图标，避免折叠动画中间帧溢出。窗口宽度 < 960 时强制折叠且不显示展开箭头；< 320 时整个侧栏隐藏，首页/阅读器只显示窗口过小提示。阅读器顶栏不再重复放置日志/设置/品牌/返回首页入口，也不放缩略图开关，只保留缩放/适页工具、文件名与编辑/工程/识别/打开操作；返回首页走侧栏“首页”或品牌。缩略图轨的开关只在轨标题行右侧（`view_carousel_outlined`），点击收起缩略图轨；当轨收起且 `maxWidth - 面板宽度 ≥ 520` 时底栏显示唯一的恢复按钮。首页也不再重复顶栏品牌。侧栏不持有业务状态，不改变任何工作流或数据。

### 8.3 Slang 生成与运行时

- 依赖 `slang` 4.19.4、`slang_flutter` 4.19.0；[slang.yaml](../slang.yaml) 配置 `base_locale: zh`、`fallback_strategy: none`、`namespaces: true`、`lazy: false`、`enum_name: AppLocale`、`translate_var: t`。翻译文件为 `lib/i18n/<namespace>_<locale>.i18n.json`，命名空间包括 `common`、`app`、`library`、`logs`、`settings`、`reader`、`project`、`editor`、`recognition`、`music`。修改任一 JSON 后执行 `dart run slang` 重新生成并提交 `lib/i18n/translations*.g.dart`；`fallback_strategy: none` 使缺键在生成阶段失败。可用 `dart run slang analyze` 检查未使用/缺失键，`dart run slang normalize` 按基础语言排序。
- 默认语言为 `AppLocale.zh`（base locale），生成代码导出 `TranslationProvider`、`context.t`、全局 `t`、`LocaleSettings`、`AppLocaleUtils`。`DuoScore` 在内部用 `TranslationProvider` 包裹 `Builder`，因此直接 `pumpWidget(DuoScore)` 的测试与集成脚本也有翻译上下文；`MaterialApp.locale` 取 `settings.locale.flutterLocale`，`supportedLocales` 为 `AppLocaleUtils.supportedLocales`。组件使用 `context.t`（语言切换时自动重建）；模型、服务与顶层 helper 无法取得 `BuildContext` 时使用全局 `t`（由 `LocaleSettings` 驱动，非组件代码在事件回调时读取当前语言）。`TalkerScreen` 所在的嵌套 `material_ui` 应用不继承外层 Slang，只接收已本地化的标题与返回提示。
- 直接 pump 使用 `context.t` 的自定义组件时需自行包一层 `TranslationProvider`（如 `test/log_viewer_test.dart`）；直接 pump `DuoScore` 的测试无需改动。测试中切换语言后应在清理阶段恢复 `LocaleSettings.setLocale(AppLocale.zh)`。

### 8.4 覆盖范围与限制

- 已本地化：首页、阅读器顶栏/底栏、缩略图轨、标注栏与全谱疑点、编辑标注面板、合并预览、排版对话框、右侧栏的简谱修改与音高校对页签（含内联符头详情与音高/唱名编辑对话框）、识别面板、保存/导出菜单与预检/预览对话框、错误横幅、文件选择器标签、设置对话框、日志查看器标题/返回提示，以及 UI 层产生的校验、兜底与提示文案。中文默认值与既有文案逐字一致；英文提供完整对应键。
- 仍为中文诊断（本次不改数据/归档契约）：`lib/domain/**` 与 `lib/data/**` 产生的异常与警告文本（`LibraryError.message`、`RecognitionFailure` 及其持久化的 `recognition_pages.failure`、识别模板试验错误、`pdf_export.dart` 的预检警告）；领域枚举标签（`Problem.label`、`RecognitionStatus.label`、`Placement`/`LayoutScope`/`StyleScope` 等）；识别进度中的引擎阶段原文（“检查引擎/准备页面/提交识别结果/渲染页面”，回退原文显示）；Talker 日志正文与 `TalkerScreen` 内置英文按钮。英文界面在错误、领域标签与日志中会混有中文；完整解决需要稳定错误码/枚举标签映射与旧归档兼容迁移（见 ADR-0004）。
- 首页最近打开时间仍为 ISO 风格本地时间字符串截断，未按语言格式化；无复数规则、RTL 或中文/英文以外语言。

### 8.5 验证

- `test/appearance_i18n_test.dart`：浅/深色关键配色对比度（主要文字、次要文字、强调、警示、错误与危险横幅 ≥ 4.5:1，白纸保持白色）；`buildAppTheme` 的扩展/色板/色板角色；偏好解析、未知值回退与写入次数；全部 `*_zh.i18n.json` 与 `*_en.i18n.json` 的键集合与非空值一致；`AppLocale`/Flutter 本地化代理支持 zh/en；真实 `DuoScore` 以深色英文启动，打开设置后切换为简体中文与浅色并写入偏好。
- 既有 `test/reader_test.dart`、`test/log_viewer_test.dart`、`test/logging_test.dart` 与集成测试断言的中文默认值保持不变；`test/log_viewer_test.dart` 增加了 `TranslationProvider` 包装。
- 视觉与持久化验收：Windows Release 构建后在真实窗口中分别查看浅色/深色、简体中文/English，并重启确认主题与语言恢复，记录见[外观与语言验收记录](verification/appearance-i18n.md)。
- 左侧导航栏（2027-01-01）：`test/leftbar_test.dart` 4 项覆盖展开态品牌/导航/日志/外观入口、日志查看器与设置对话框往返、折叠/展开切换与 tooltip 可访问名称、阅读器中的当前乐谱胶囊与“首页”返回、窄窗口自动折叠（<960）与隐藏（<320）及恢复；真实 Release 窗口验证了展开、折叠、再展开、日志查看器、外观对话框与阅读器中的当前乐谱显示，截图见[外观与语言验收记录](verification/appearance-i18n.md#leftbar-2027)。
- 简谱修改栏 rightbar（2027-01-01，后合并音高校对与符头详情）：[rightbar.dart](../lib/ui/features/editor/rightbar.dart) 的 `RightBar extends ConsumerStatefulWidget` 是阅读器右侧常驻面板，头部有“简谱”和“音高校对”两个页签（`RightBarMode.notation` / `RightBarMode.review`）。已识别出谱面且未打开完整编辑/识别面板时显示：**简谱**页签要求宽度 ≥ 960（宽 `min(296, maxWidth × .32)`，占用画布布局宽度 `box.maxWidth - rail - panel - rightbarWidth`）；通过“校对所选”或符头框显式打开的**音高校对**页签在宽度 ≥ 720 时也显示（此时页签切换隐藏，仅保留关闭按钮）。
  - 简谱页签：未选中时显示空态与“编辑标注”按钮；选中后提供数字 1–7、升降号（降/还原/升）、八度点（减点/无点/加点，范围 −4…+4）与“恢复唱名”（全部走 `Editor.patch`/`transformMarks(ToolAction.clearDigit)`），以及实际音高的升/降八度（`Editor.music(MusicEdit.pitch(...))`）；锁定标注禁用修改并显示“解锁”（`ToolAction.unlock`）。底部“更多编辑…”调用 `toggleEditor()` 打开现有完整 `EditPanel`；`RightBar` 头部关闭按钮与顶栏恢复按钮（`Icons.view_sidebar_rounded`, `t.rightbar.show`）互斥，保证只有一个折叠入口。全部操作经 `Reader.submit()` 统一错误提示与撤销历史。
  - 音高校对页签：合并了原 [music_review.dart](../lib/ui/features/music/music_review.dart)（已删除）的整页音高校对弹窗与 [heads_overlay.dart](../lib/ui/features/recognition/heads_overlay.dart) 中的符头详情弹窗。栏内顶部为本页符头列表（可切“仅疑点”，显示音高、谱表/小节、疑点与简谱），下方为所选音符详情：位置、唱名方式、识别值 → 实际音高、谱号与调号依据、疑点、可移除的已应用修正，以及内联的符头元数据（模板、可信度、符头框、谱号证据、批次与稳定 ID）。这些元数据来自 [music_model.dart](../lib/ui/features/music/music_model.dart) 新增的 `musicHeadsProvider`（读取原始识别头），因为推导后的音乐音符不再携带这些字段。“调整唱名或音高”仍通过唯一的 `_MusicEditDialog` 修改唱名区间、谱号、调号或实际音高，提交走 `musicModelProvider.apply` → `Editor.music`，成功后刷新 `musicProvider` 并在栏内显示“已更新 N 个音符”。切换页签时若画布已选标注则聚焦其音符；在栏外选择标注、或在阅读器撤销/重做（`historyMove`）后会刷新审阅数据。
  - 入口统一：识别面板不再提供“音高校对”按钮（仅提示到右侧栏使用，见 `recognition.reviewInRightbar`）；标注栏“校对所选”与符头框点击改为调用 `Reader.openReview`（必要时收起识别面板、展开右栏并切到审阅页签；窗口 < 720 时以 `rightbar.widenHint` SnackBar 提示）；[annotation_bar.dart](../lib/ui/features/editor/annotation_bar.dart) 的 `review` 回调与 `reader.annotations.reviewSelected` 保持不变。
  - i18n：`rightbar` 命名空间扩至 29 键（新增 `tabNotation`/`tabReview`/`detailsTitle`/`widenHint`）；移除 `music.reviewAction`/`title`/`closeTooltip`、`recognition.headDetailsTitle`；新增 `recognition.reviewInRightbar`。
  - 测试：`test/rightbar_test.dart` 6 项（空态/往返、简谱快捷修改、折叠与唯一恢复按钮、多尺寸无溢出、音高校对在右栏页签内且无弹窗、标注栏“校对所选”在右栏打开审阅）；`integration_test/rightbar_test.dart` 在真实 Windows Debug 应用中进程内驱动简谱修改、完整编辑、折叠恢复，再切到“音高校对”页签验证无 `Dialog`/`AlertDialog`、内联符头详情、经嵌套编辑对话框改实际音高并持久化，截图到 `artifacts/verification/rightbar/`（`06-review.png`、`07-review-edited.png`）。
- 界面现代化刷新（2026-12-31 起）：[library.dart](../lib/ui/features/library.dart) 为工作台主视觉（eyebrow 标签、渐变卡片、环境光、键帽快捷键提示、隐私说明）与最近打开卡片列表；[reader.dart](../lib/ui/features/editor/reader.dart) 为顶栏 `_ToolGroup` 工具分组（缩放/适页）、品牌与文件名层级、识别与打开主次按钮、缩略图轨选中态、`_SidePanel` 与底栏状态胶囊；[viewport.dart](../lib/ui/features/editor/viewport.dart) 为纸面增加双层阴影（纸外画布底仍为 `canvas` 渐变）；[duoscore.dart](../lib/app/duoscore.dart) 增加 `_ErrorBanner` 浮动错误提示。新增 `test/ui_refresh_test.dart`（4 项）覆盖首页中英文、最近列表打开与阅读器响应式；真实窗口记录见[界面现代化刷新验收](verification/appearance-i18n.md#ui-refresh-2027)。
