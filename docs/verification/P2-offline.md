# P2 复测 · Windows 网络隔离

**识别进程断网实测通过，正式验收仍为 4/6。** P2.1 和 P2.6 的程序指标达到原定门槛，等待人工复核 18 页、2,286 个参考符头。首轮工作区和发布包仍保留。

[复测版 Windows x64](../../artifacts/verification/P2/recheck/DuoScore-Windows-x64.zip) · [构建摘要](../../artifacts/verification/P2/recheck/hashes.json) · [回归命令和退出码](../../artifacts/verification/P2/recheck/codes.txt)

2026-12-29，Codex 在 Windows 11 x64 上复测 [P2.1、P2.6](../tasks/plan.md#p2)。复测使用当前 0.3.0+3 代码中的识别服务、真实 Audiveris、Drift 和 P2 原验收样本，单独保留 [0.2.0+2 首轮记录](P2.md)。用户选择保留 M1 人工复核待办，未代填逐音核验记录。

## 1. 验证边界

- 宿主机网卡保持连接。为页队列和对照实验分别创建无网络能力的 Windows AppContainer，隔离 Python、Dart、Java 和各自工作目录。未修改网卡、代理、防火墙或系统缩放。Flutter 窗口交互在普通桌面复测。此次覆盖识别进程树断网运行，整台机器物理断网与干净系统部署仍可在 P8 补测。
- 宿主机对同一个临时 TCP 监听端口的连接成功，隔离进程的 3 秒探测未连接成功，返回 10035。另从宿主直接读取两组正在运行的 Dart 和 Java 进程令牌，TokenIsAppContainer 为 1，TokenCapabilities 计数为 0。依据为[队列宿主](../../artifacts/verification/P2/queue02-host.log)、[队列进程](../../artifacts/verification/P2/queue02-child-tokens.txt)、[矩阵宿主](../../artifacts/verification/P2/cold05-host.log)、[矩阵进程](../../artifacts/verification/P2/cold05-child-tokens.txt)。
- 运行时复制到独立目录。临时映射盘限制 JDK 路径查询范围，测试结束撤销映射、临时访问授权与 AppContainer 配置。识别时只复制输入 PDF，评分阶段才引入 P0 参考记录。按原 M1 和 M7 门槛判定，识别统计使用 P2 原始音高，不混入 P3 后续转换或谱号校验。

## 2. 选页、整本、缓存和恢复

[实测队列](../../artifacts/verification/P2/sandbox-queue02/probe.log) · [文件数据库](../../artifacts/verification/P2/sandbox-queue02/queue02/workspace.sqlite) · [执行代码](../../tool/verification/p2_offline.dart)

| 顺序 | 操作 | 结果 |
| --- | --- | --- |
| 1 | 仅选混合谱第 2 页 | 只生成第 2 页任务，Leland 启动 1 次，102 个符头 |
| 2 | 全书 3 页 | 新增 Bravura、Primus 各 1 次，复用第 2 页 |
| 3 | 同参数重复全书 | 新增调用 0 次 |
| 4 | 第 2 页手动覆盖为 Primus | 只新增 Primus 1 次，原活动批次保留 |
| 5 | 恢复自动，再将提前结束阈值 0.94 改为 0.93 | 两步均为 0 次新调用，评分配置变更后决策键改变 |
| 6 | 360 DPI 运行后取消 | 第 1 页 JVM 启动后取消，36 毫秒完成，后两页未派发。取消结果新增音符 0 行 |
| 7 | 关闭并重新打开数据库 | 恢复 360 DPI 设置，三页均为 font-hint，模板依次为 Bravura、Leland、Primus。各 102 个符头，第 2 页活动批次与抽查 ID 保持一致。完整性和外键检查通过 |

## 3. A–C 与 H 的真实对照

[逐页数据](../../artifacts/verification/P2/isolated/cold05/pages.csv) · [M1 与 M7](../../artifacts/verification/P2/isolated/cold05/metrics.json) · [错误清单](../../artifacts/verification/P2/isolated/cold05/errors.json) · [候选与数据库校验](../../artifacts/verification/P2/isolated/cold05/isolated-checks.json) · [评分日志](../../artifacts/verification/P2/isolated-report.log)

[71 个页与模式组合](../../artifacts/verification/P2/cold05.log)共调用 Audiveris 97 次。97 份 TSV 的生效模板、结束行、条目数和符头 ID 唯一性均通过，含重复实验在内共 10,412 条原始记录。69 份有谱结果的 ID 集合与选中候选完全一致，另 2 页为无谱。MXL 压缩包完整性通过 97/97，附带 OMR 工程归档有效 0/97，影响见下节。

| 组 | 参考 / 检出 / 匹配 / 原始音高正确 | 检出率 | 精确率 | 音高正确率 | 定位 P95（谱线间距） |
| --- | --- | --- | --- | --- | --- |
| A1 | 224 / 224 / 224 / 224 | 100% | 100% | 100% | 0.0295 |
| A2 | 272 / 272 / 272 / 272 | 100% | 100% | 100% | 0.0295 |
| B | 648 / 660 / 648 / 600 | 100% | 98.18% | 92.59% | 0.0208 |
| C | 224 / 224 / 224 / 224 | 100% | 100% | 100% | 0.0370 |

自动结果与 P2 首轮 A–C 统计一致，定位超限 0 个。B 的 48 个换谱号错音和 12 个多检保留在原始统计里。[P3 校验结果](P3.md)单独记录。

| H 组 | 自动正确 / 参考 | 固定 Bravura 正确 | 距逐页最佳（百分点） | 相对 Bravura（百分点） | 自动首轮 / Bravura / Leland / Primus 累计秒数 |
| --- | --- | --- | --- | --- | --- |
| H1 | 204/204 | 204 | 0 | 0 | 32.71 / 27.73 / 28.37 / 30.62 |
| H2 | 204/204 | 202 | 0 | +0.98 | 42.62 / 30.11 / 28.39 / 35.54 |
| H3 | 204/204 | 202 | 0 | +0.98 | 44.65 / 27.63 / 26.00 / 31.47 |
| 无名称副本 | 306/306 | 304 | 0 | +0.65 | 175.57 / 43.78 / 39.98 / 50.54 |

[一致性检查](../../artifacts/verification/P2/isolated/cold05/checks.json)显示固定模板 27/27 生效，三轮自动冷跑选择、状态与理由一致。每页最多 3 次调用，弱线索、轮廓、混合与无名称页跑满三种。各组精确率下降 0 个百分点。独立原页合计 612/612，固定 Bravura 为 608/612。H2-scan 本次三轮均选 Leland，首轮桌面记录选 Bravura。该页分差约 0.000003，继续保留待校对状态。两次运行的应用版本、JDK 字体布局路径与运行环境不同，不能将差异单独归因于断网。

## 4. 运行限制与复现

在普通桌面环境另跑了依赖解析、代码生成、格式化和[静态分析](../../artifacts/verification/P2/recheck/analyze.log)，[Flutter 测试](../../artifacts/verification/P2/recheck/test.log)通过 71/71，[Windows 窗口回归](../../artifacts/verification/P2/recheck/window.log)通过 1/1，[Release 构建](../../artifacts/verification/P2/recheck/release.log)成功。20 个发布文件通过 CRC 和逐文件内容比对。本机路径作为运行默认值，压缩包仍需另备 Audiveris、JDK 和带 PyMuPDF 的 Python。

- AppContainer 拒绝 Dart 默认的命名管道。隔离模式使用 Windows 文件句柄重定向日志，挂入进程组后才放行子进程。普通桌面仍用 Dart Process。隔离 JVM 使用私有工作目录和 JDK 自带的另一条字体布局路径，避免依赖 Windows 个人文档目录。配置和引擎版本见[运行指纹](../../artifacts/verification/P2/isolated/cold05/runtime/engine.json)。
- 前期尝试出现命名管道拒绝、个人文件夹不可用、JDK 目录读取失败和字体初始化异常，均改用全新运行目录重测。第一版队列测试夹具交换了 PDF 上下边界，应用正确拒收。修正后的测试直接从 PDF 读取三页尺寸。未把失败尝试拼入正式成绩。
- 隔离环境中 JDK 把 Audiveris 附带的 .omr 压缩文件视为只读，生成的空归档不可用。DuoScore 的识别、恢复和缓存使用适配器 TSV、Drift 和逐页元数据。保留警告与原始日志，不能将此复测视为 Audiveris 工程文件保存测试。

从工程根目录配置 AUDIVERIS_HOME、JAVA_HOME 和 DUOSCORE_PYTHON，安装 [Python 测试依赖](../../tool/requirements-p0.txt)，在 Flutter 测试准备好 SQLite 原生库后运行下列命令。脚本在 artifacts/verification/P2 下创建独立运行目录，需要足够空间复制工具链。复现工具将这次分步执行的命令整理到同一个入口，时间戳目录与本次证据名称不同。

```powershell
.\tool\verify-p2-isolated.ps1
# 仅对本轮的保留结果重新执行评分
python -m tool.verification.isolated_report artifacts/verification/P2/isolated/cold05 artifacts/verification/P2/sandbox-queue02/queue02
```

[启动器](../../tool/verification/isolated_windows.py) · [隔离探测](../../tool/verification/offline_probe.py) · [子进程令牌抽查](../../tool/verification/token_check.py) · [离线报告校验](../../tool/verification/isolated_report.py) · [M1 人工核对入口](../../artifacts/verification/P0/accept1/review.html)
