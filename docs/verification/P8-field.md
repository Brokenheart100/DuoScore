# P8 独立 Windows 离线验收包

这是测试工具。日常使用请打开 release 目录的 duoscore.exe。qa 目录为仪器化测试程序，运行时会自动翻页或关闭自身。包内只使用项目自制谱例，不需要自己的乐谱。

## 离线准备

1. 在未装 Flutter、Dart SDK 和 Visual Studio 的独立 Windows x64 机器上，按 offline.md 准备 VC++ x64 运行库、Audiveris 5.11.0、JDK 25.0.4.1、Python 3.14 x64。准备与目标平台匹配的离线 wheel。使用独立 Python 环境，-I 模式会忽略用户级包。
2. 先校验外部 ZIP 的 SHA-256，再完整解压到较短的可写目录，例如 D:\P8。不要使用旧目录覆盖解压。应用使用的 engine、JDK 和 Python 均须另备。测试工具额外使用随包 requirements-p0.txt 中的验证依赖，不需要源代码仓库、网络或编译 Flutter。
3. 在机器已断网的情况下运行以下示例。把路径替换为本机实际路径。程序只读网络状态，不会禁用网卡。默认模式发现活动网卡、默认路由或 PATH 中的开发工具时停止并留下记录。停用中的虚拟网卡无需处理。记录系统版本、显示缩放和依赖安装情况，确认机器确实未安装开发工具。

```powershell
Set-Location D:\P8
$env:AUDIVERIS_HOME = 'D:\DuoRuntime\Audiveris'
$env:JAVA_HOME = 'D:\DuoRuntime\jdk-25'
$env:DUOSCORE_PYTHON = 'D:\DuoRuntime\py\Scripts\python.exe'
& $env:DUOSCORE_PYTHON -m pip install --no-index --find-links D:\wheels -r requirements-p0.txt
.\release\check-offline.ps1
& $env:DUOSCORE_PYTHON -I .\verify.py
```

## 运行和判读

- 预计需要数十分钟，保持窗口可见。程序为每次运行新建 run-日期-时间 目录，正式版用独立工作区打开 H，数据库达到 1 个工程、3 页、306 个标注时只关闭本次启动的窗口。
- 测试版执行 v1–v7 与故障迁移、10 次订阅释放、缺引擎与路径恢复、混合模板冷跑和热跑、缺 Primus 副本回退、71 组识别与独立评分。缺模板测试只改变新建的引擎副本。运行目录会包含引擎副本、乐谱、缓存和本机路径，不要公开上传。
- 留存 report.json、migration.json、app 下的日志、app/cold 下的 checks.json、metrics.json、outputs.json、pages.csv，连同现场环境与操作记录一并复核。report.json 的 automated-checks-complete 表示程序检查完成。还需确认独立机器条件、离线状态和用户界面路径设置，并按 M1 另做人工验收。
- 如果中断或出错，保留本次目录排查，修复后重新运行。--quick 跳过整组识别和评分，只会得到 partial。--local 用于开发机调试，完整运行最多得到 local-only。两个参数均不能作为干净机通过证据。
