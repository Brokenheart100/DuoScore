# DuoScore · Windows 五线谱简谱标注工具

用户导入钢琴谱 PDF，在原谱上查看与符头对应的简谱数字，校正音高或调整排版，保存可继续编辑的工程，最后导出适合打印的 PDF。识别和编辑均在本机运行。

**当前状态**　[P0 验收记录](verification/P0.md) 已生成。自动测试与数值门槛达标，逐音人工参考记录待复核，P0 尚未通过最终验收。[P1 阅读器](verification/P1.md) 已实现，Windows 150% 已实测，100% 和 200% 已做窗口模拟，仍待系统级复测。[P2 后台识别](verification/P2.md) 已实现，已完成[进程断网复测](verification/P2-offline.md)，待 M1 人工复核。[P3 音高校验与简谱转换](verification/P3.md) 已通过 5 项验收。[P4 原谱标注](verification/P4.md)已实现，保留两档原生系统缩放复测。[P5 自适应排版](verification/P5.md)已完成，[P6 人工编辑](verification/P6.md)已完成，[P7 工程保存与 PDF 导出](verification/P7.md)已通过，[P8 离线与性能](verification/P8.md)已完成本机自动验收，独立干净机和人工复核仍待完成。[0.8.5 完整包](portable.md)支持免配置使用和[行中小谱号补查](verification/clef-columns.md#085-行中小谱号补查)，默认[统一下方，八向避让](verification/below-first.md)。另见[换谱号和多声部纵排回归](verification/clef-columns.md)及[0.8.1 本机解压验收](verification/portable.md)。另有[外置版离线配置](offline.md)和[独立验收包操作说明](verification/P8-field.md)已提供。运行诊断使用本机 Talker 日志（[ADR-0003](decisions/0003-talker-logging.md)）；界面支持浅色/深色/跟随系统与简体中文/English（[ADR-0004](decisions/0004-theme-and-i18n.md)）。Windows 应用采用 Riverpod 3 与 Drift / SQLite，`.duoscore` 用于跨设备转移。开源与商业发行暂不讨论。

## 从哪里开始

| 想了解的内容 | 文档 |
| --- | --- |
| 首版交付什么，哪些行为有默认值 | [产品需求与范围](requirements.md) |
| Flutter 如何对接 Audiveris，如何保存人工修改 | [技术架构与数据流](architecture.md) |
| 已选定哪些 Flutter 库，版本如何验证 | [Riverpod + Drift 依赖选型](flutter-packages.md) |
| 为什么这样管理原谱、工作区和工程快照 | [原谱与校正分层](decisions/0001-offline-overlay.md) · [Riverpod 与 Drift](decisions/0002-riverpod-drift.md) |
| 运行日志如何记录、落盘和查看 | [Talker 结构化运行日志](decisions/0003-talker-logging.md) |
| 如何切换深色主题与界面语言 | [主题与国际化](decisions/0004-theme-and-i18n.md) |
| 如何自动验证、打包和发布 | [持续集成与发布](ci.md) · [CI/CD 验收记录](verification/ci.md) |
| 每个阶段做什么，达到什么条件才能通过 | [分阶段开发与验收计划](tasks/plan.md) |
| 下一项任务、依赖和验证动作 | [开发任务清单](tasks/todo.md) |
| 怎样准备样本、计算指标和留存证据 | [验收规范与记录模板](acceptance.md) |

## 阶段导航

| 阶段 | 完成后可以验证的成果 |
| --- | --- |
| [P0](tasks/plan.md#p0) | 验证 Bravura、Leland、Primus 三种符头模板的逐页自适应选择，核对位置、音高和谱表 |
| [P1](tasks/plan.md#p1) | Windows 上打开、翻页、缩放和定位 PDF |
| [P2](tasks/plan.md#p2) | 查看逐页模板选择依据、手动指定模板，按页保存和恢复 Audiveris 任务 |
| [P3](tasks/plan.md#p3) | 生成可解释的简谱数字，按音乐上下文校验音高 |
| [P4](tasks/plan.md#p4) | 在原谱上显示、分组、定位并校对标注 |
| [P5](tasks/plan.md#p5) | 自动避让原谱，处理密集区域，列出放不下的标注 |
| [P6](tasks/plan.md#p6) | 人工校正与编辑，撤销重做，重识别后保留修改 |
| [P7](tasks/plan.md#p7) | 在本地工作区和可移植工程之间往返，导出保留原谱质量的 PDF |
| [P8](tasks/plan.md#p8) | 在干净的 Windows 环境离线运行，完成性能和端到端验收 |

[打开 P0 校对预览](../artifacts/verification/P0/accept1/index.html) · [参考谱复核](../artifacts/verification/P0/accept1/review.html) · [识别自己的 PDF](../tool/README.md)。示例图已有简谱，只作为视觉参考。当前测试集使用自制练习谱和模拟扫描页。
