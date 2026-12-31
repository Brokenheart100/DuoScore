# DuoScore · Windows x64 完整版

将整个 ZIP 解压到本地文件夹，双击 **duoscore.exe**。请勿直接从压缩包中运行。可移动整个文件夹，保留 runtime、data、DLL 和 DuoScore.runtime.json 的相对位置。

1. 打开五线谱 PDF，点击“识别乐谱”。面板显示“内置引擎”。
2. 选择当前页、指定页或全谱，点击“开始识别”。首次识别会在本机准备适配器，可能比之后稍慢。
3. 核对简谱和疑点，根据需要调整标注。另存为 .duoscore 保留可编辑工程，导出 PDF 获取带标注的谱面。

完整包内置 Audiveris 5.11.0 识别引擎（55 个 JAR）、Temurin JDK 25、Python 3.14、PyMuPDF 2.3、fontTools 4.62.1 和 x64 VC++ 运行库。无需安装 Flutter、设置环境变量或配置引擎路径。具体版本见 DuoScore.runtime.json。标准包中的旧引擎路径偏好会保留，完整包运行时自动使用随包文件。

若提示文件缺失，请在新文件夹完整解压，确认没有单独移动 exe 或删除运行库。路径建议简短，避免半角分号。内置数字字形可直接使用，所选 Windows 系统字体需在本机可用。未附加歌词文字 OCR 语言包。

工作区、缓存和识别日志默认位于 %APPDATA%\com.duoscore\duoscore。移动应用不会移动工作区。换机前请保存工程或在退出后备份整个工作区。

此包用于本地测试。第三方组件保留原有许可说明，见 JAR 内元数据、runtime/jdk/legal、runtime/python/LICENSE.txt 和 Python 包元数据。公开分发前须另行核实各组件许可和源码提供要求。
