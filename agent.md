# DuoScore 开发约定

DuoScore 是面向 Windows x64 的离线五线谱 PDF 标注工具。开始修改前先读 README.md、docs/README.md 和相关阶段的验收记录，查看 git status，保留已有工作区改动。

## 代码边界

- Flutter 界面通过 Riverpod 调用应用逻辑。谱面规则和布局在 lib/domain，Drift 持久化与进程适配在 lib/data。避免在绘制代码中重新计算音高或修改锚点。
- assets/omr 负责按页渲染和 Audiveris 提取。原始引擎证据保留在识别批次里，用户校正单独保存。更改协议时兼容旧 TSV，更新缓存标识。
- 每个系统中的每份谱表独立跟踪谱号。只采用符头左侧已生效的事件，允许小节内连续换号。手动改谱号持续至下一次明确换号，单音手动校正优先。
- 同一谱表同一时刻的多个声部按原谱符头从上到下排列。保留和弦、声部、共享符头和独立编辑身份。自动排版尊重锁定、手动位置、避让和字号下限。
- 保持原谱只读。使用仓库合成样本做回归，个人乐谱、工作区、运行库及 artifacts 不提交。

## 验证

对改动的 Dart 文件执行 dart format，运行 dart analyze 和 flutter test。改动 Python 时运行 python -m pytest -q。修改识别协议还需用真实 Audiveris 验证换号和模板选择。Windows 完整包按 README.md 运行 tool/package-windows.ps1 -Verify，记录实际测试范围，区分开发机验证、独立干净机和人工逐音复核。
