# DuoScore 0.8.0 · Windows x64 离线试用

本页面向外置引擎开发版和 P8 独立验收工具。日常使用请参阅 [0.8.1 完整包](portable.md)，直接解压即可识别和导出。

## 打开软件

将整个 ZIP 解压到本地目录，保留所有 DLL、data 和脚本。双击 duoscore.exe，或把 PDF、.duoscore 文件拖到这个 exe 上。目标系统为 Windows 11 x64，需有 Microsoft Visual C++ x64 运行库。若系统提示缺少 VCRUNTIME140 或 MSVCP140，请使用事先准备的微软 VC++ x64 可再发行组件安装包。运行时不需要 Flutter、Dart SDK、Visual Studio 或网络。

阅读 PDF 和查看已保存的识别结果无需安装识别引擎。先试开一个已保存工程，数页之间切换并确认简谱可见。首次识别前再准备下表所列文件。测试包不包含用户乐谱、工作区或第三方引擎安装包。

## 离线准备

| 用途 | 验证版本 | 应准备的文件 |
| --- | --- | --- |
| 识别 | Audiveris 5.11.0 | 完整安装目录，包含 app/audiveris.jar 及同目录所有依赖。保留 res/Bravura.otf、res/Leland.otf、res/Primus.ttf 三项内部资源 |
| 执行与编译识别适配器 | Temurin JDK 25.0.4.1+1 x64 | 完整 JDK，根目录有 release，bin 中有 java.exe 和 javac.exe |
| 识别前渲染与 PDF 导出 | Python 3.14 x64、PyMuPDF 2.3 | 离线 Python 安装包及匹配此版本和系统的 wheel |
| 使用系统字形导出 | fontTools 4.62.1 | 对应 wheel 及使用的 Windows 字体，例如 Georgia。内置数字轮廓无需此库 |

在已备齐安装文件的机器上先安装 Python。可在有写权限的目录创建独立环境，用本地 wheel 安装。以下路径只是示例，请替换为实际位置。

```powershell
python -m venv D:\DuoRuntime\py
D:\DuoRuntime\py\Scripts\python.exe -m pip install --no-index --find-links D:\wheels pymupdf==2.3 fonttools==4.62.1
```

打开“识别乐谱”面板中的齿轮，保存 Audiveris **根目录**、JDK **根目录**和 Python **可执行文件**。例如 D:\DuoRuntime\Audiveris、D:\DuoRuntime\jdk-25、D:\DuoRuntime\py\Scripts\python.exe。先识别当前页，再识别全谱。没有写入系统环境变量的要求。

也可在解压目录用随包脚本检查本机依赖。末尾加 -Launch 时，仅给新启动的进程传递路径。若已有应用内保存的设置，请在齿轮中同步更新。

```powershell
.\check-offline.ps1 -AudiverisHome D:\DuoRuntime\Audiveris -Jdk D:\DuoRuntime\jdk-25 -Python D:\DuoRuntime\py\Scripts\python.exe -Launch
```

## 故障与恢复

- 出现缺少 app\audiveris.jar 时，检查选定目录下是否有 app 子目录。只选了 app 本身会多拼一层。缺少某个模板时按提示修复该版本的引擎，自动模式可能改用其他候选并提示校对。
- Python 会使用 -I 隔离模式。仅装入用户目录的包可能不可见，请在指定解释器环境里直接安装。导出超时限制为 5 分钟。预览通过并确认后才会写出目标 PDF。
- 默认工作区为 %APPDATA%\com.duoscore\duoscore。若要单独测试，可在启动前设置进程环境变量 DUOSCORE_DATA_DIR 指向空的可写目录。它只切换工作区与识别缓存，应用偏好仍由当前用户管理。识别缓存会占用磁盘空间。
- 关闭应用后再备份整个工作区。升级到 SQLite schema v7 时自动创建旧库备份。应用拒绝未知新版，请保留原库并使用匹配版本。换机建议先另存为 .duoscore。
- 中断后从最近列表打开原工作区并选择“恢复中断任务”。若改变了原稿、参数或模板，需要重新计算相关页面。复杂谱和扫描谱须人工检查。工程上限为 256 MiB、5000 页。

## 实机复核

此包已在开发机的无网络能力进程中测试。独立干净机仍需现场核验。记录系统、缩放、依赖版本和包摘要，断网且不安装 SDK，依次验证打开旧工程、缺失依赖提示、路径配置、H 三模板识别及热跑、保存重开和导出。留存日志，不要把原稿上传到外部服务。
