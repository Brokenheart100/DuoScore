# Windows x64 完整包验收 · 0.8.1

2026-12-31 在 Windows 11 x64 开发机上通过本机验收。用户只需按[启动说明](../portable.md)完整解压，无需设置引擎路径。独立干净机复测仍待完成。

## 交付文件

- `DuoScore-0.8.1-Windows-x64-Portable.zip` 共 278,190,012 字节。打包时回读 ZIP，解压后再对照清单核验全部 1,616 个文件。
- 本次 ZIP 的 SHA-256 为 `dc1976cee9931e95e7d192169e46ba61dfbfade24cd5fa16e5fa4795a4562ee7`。重建后应使用新包同名 JSON 中的校验值。
- 随包提供 Audiveris 5.11.0 的 55 个 JAR、Temurin JDK 25.0.4.1、Python 3.14.7、PyMuPDF 2.3、fontTools 4.62.1 和 x64 VC++ 运行库。

## 验收步骤与结果

在[构建说明](../../README.md#从源码构建完整包)的基础上运行 `tool/package-windows.ps1 -Offline -Verify`。其中 `-Offline` 让 Flutter 使用本地依赖缓存。验证进程清除了外置引擎变量，PATH 仅保留 Windows 系统目录，确认找不到 java、javac、python、flutter 和 dart。

| 检查 | 实测结果 |
| --- | --- |
| 正式包启动 | 解压到包含中文及空格的路径，从其他工作目录启动原版 duoscore.exe。新建独立工作区，读取 mixed-book.pdf 共 3 页，正常退出 |
| 移动目录和首次识别 | 在另一目录复制完整包，仅替换副本中的 data/app.so 为自动测试入口。三个运行路径均位于副本的 runtime 下。依次识别 Bravura、Leland、Primus 三页 |
| 导出 | 修改一处为 Georgia 粗体，导出 306 个标注。重新打开 PDF，三页尺寸与原稿一致，各页渲染均有变化，原稿 SHA-256 保持不变 |
| 回归 | Flutter 96 项、Python 21 项通过，静态分析无问题，Windows 调试热重载成功 |

验收使用仓库内的合成样本。首次试跑暴露了工作区使用相对路径时导出子进程无法访问源文件的问题。改用绝对路径后已重新构建、打包，并完成上述全流程。

[打包日志](../../artifacts/portable/full.log) · [校验清单](../../artifacts/portable/DuoScore-0.8.1-Windows-x64-Portable.json) · [本机结果](../../artifacts/portable/test-20261231-181343/verified.json)。这些文件保留在本机构建目录，未纳入 Git。
