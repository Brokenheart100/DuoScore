///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsZh = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zh,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$app$zh app = Translations$app$zh._(_root);
	late final Translations$common$zh common = Translations$common$zh._(_root);
	late final Translations$editor$zh editor = Translations$editor$zh._(_root);
	late final Translations$leftbar$zh leftbar = Translations$leftbar$zh._(_root);
	late final Translations$library$zh library = Translations$library$zh._(_root);
	late final Translations$logs$zh logs = Translations$logs$zh._(_root);
	late final Translations$music$zh music = Translations$music$zh._(_root);
	late final Translations$project$zh project = Translations$project$zh._(_root);
	late final Translations$reader$zh reader = Translations$reader$zh._(_root);
	late final Translations$recognition$zh recognition = Translations$recognition$zh._(_root);
	late final Translations$rightbar$zh rightbar = Translations$rightbar$zh._(_root);
	late final Translations$settings$zh settings = Translations$settings$zh._(_root);
}

// Path: app
class Translations$app$zh {
	Translations$app$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '请放大窗口'
	String get resizeWindow => '请放大窗口';

	/// zh: '发现未归档的本机修改'
	String get unarchivedTitle => '发现未归档的本机修改';

	/// zh: '$name 的本机修订为 $localRevision，工程文件为修订 $archiveRevision。另开副本会保留这两个版本。'
	String unarchivedBody({required Object name, required Object localRevision, required Object archiveRevision}) => '${name} 的本机修订为 ${localRevision}，工程文件为修订 ${archiveRevision}。另开副本会保留这两个版本。';

	/// zh: '继续本机版本'
	String get keepLocal => '继续本机版本';

	/// zh: '另开工程副本'
	String get openCopy => '另开工程副本';

	/// zh: '无法打开文件选择器。'
	String get pickerFailed => '无法打开文件选择器。';

	/// zh: '关闭提示'
	String get closeErrorTip => '关闭提示';

	/// zh: '启动失败，请检查工作区版本、本机存储权限及 PDFium 安装。'
	String get startupFailed => '启动失败，请检查工作区版本、本机存储权限及 PDFium 安装。';

	late final Translations$app$filePicker$zh filePicker = Translations$app$filePicker$zh._(_root);
	late final Translations$app$errors$zh errors = Translations$app$errors$zh._(_root);
}

// Path: common
class Translations$common$zh {
	Translations$common$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '取消'
	String get cancel => '取消';

	/// zh: '关闭'
	String get close => '关闭';

	/// zh: '返回'
	String get back => '返回';

	/// zh: '完成'
	String get done => '完成';

	/// zh: '删除'
	String get delete => '删除';

	/// zh: '自动'
	String get auto => '自动';

	/// zh: '未知'
	String get unknown => '未知';

	/// zh: '否'
	String get no => '否';

	/// zh: '确定'
	String get ok => '确定';

	/// zh: '打开'
	String get open => '打开';

	/// zh: '无'
	String get none => '无';

	/// zh: '第 $page 页'
	String pageN({required Object page}) => '第 ${page} 页';

	late final Translations$common$problem$zh problem = Translations$common$problem$zh._(_root);
	late final Translations$common$digit$zh digit = Translations$common$digit$zh._(_root);
}

// Path: editor
class Translations$editor$zh {
	Translations$editor$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$editor$merge$zh merge = Translations$editor$merge$zh._(_root);
	late final Translations$editor$pending$zh pending = Translations$editor$pending$zh._(_root);
	late final Translations$editor$reason$zh reason = Translations$editor$reason$zh._(_root);
	late final Translations$editor$panel$zh panel = Translations$editor$panel$zh._(_root);
	late final Translations$editor$style$zh style = Translations$editor$style$zh._(_root);
	late final Translations$editor$layout$zh layout = Translations$editor$layout$zh._(_root);
}

// Path: leftbar
class Translations$leftbar$zh {
	Translations$leftbar$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '导航'
	String get navigation => '导航';

	/// zh: '首页'
	String get home => '首页';

	/// zh: '打开乐谱'
	String get open => '打开乐谱';

	/// zh: '当前乐谱'
	String get current => '当前乐谱';

	/// zh: '收起侧边栏'
	String get collapse => '收起侧边栏';

	/// zh: '展开侧边栏'
	String get expand => '展开侧边栏';

	/// zh: '外观'
	String get appearance => '外观';
}

// Path: library
class Translations$library$zh {
	Translations$library$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '打开一份乐谱'
	String get heroTitle => '打开一份乐谱';

	/// zh: '支持 PDF、.duoscore 工程和 .bak 备份。修改自动保存到本机。'
	String get heroBody => '支持 PDF、.duoscore 工程和 .bak 备份。修改自动保存到本机。';

	/// zh: '正在导入…'
	String get importing => '正在导入…';

	/// zh: '打开 PDF 或工程'
	String get openAction => '打开 PDF 或工程';

	/// zh: '最近打开'
	String get recentTitle => '最近打开';

	/// zh: '无法读取本机工作区，请检查数据库版本和权限。'
	String get recentError => '无法读取本机工作区，请检查数据库版本和权限。';

	/// zh: '暂无最近打开的乐谱'
	String get recentEmpty => '暂无最近打开的乐谱';

	/// zh: '本机副本 · $id'
	String localCopy({required Object id}) => '本机副本  ·  ${id}';

	/// zh: '本地离线乐谱工作台'
	String get eyebrow => '本地离线乐谱工作台';

	/// zh: '从这里继续最近的乐谱'
	String get recentSubtitle => '从这里继续最近的乐谱';

	/// zh: '打开 PDF 或工程后，会显示在这里，方便下次继续。'
	String get recentEmptyHint => '打开 PDF 或工程后，会显示在这里，方便下次继续。';

	/// zh: '乐谱与修改只保存在本机 · 支持离线使用'
	String get privacyNote => '乐谱与修改只保存在本机 · 支持离线使用';
}

// Path: logs
class Translations$logs$zh {
	Translations$logs$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: 'DuoScore 运行日志'
	String get title => 'DuoScore 运行日志';

	/// zh: '运行日志'
	String get short => '运行日志';
}

// Path: music
class Translations$music$zh {
	Translations$music$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '读取失败 · $error'
	String loadFailed({required Object error}) => '读取失败 · ${error}';

	/// zh: '$count 个符头'
	String noteCount({required Object count}) => '${count} 个符头';

	/// zh: '仅疑点 · $count'
	String issuesOnly({required Object count}) => '仅疑点 · ${count}';

	/// zh: '本页没有待校对项'
	String get noReviewItems => '本页没有待校对项';

	/// zh: '本页未检出符头'
	String get noHeadsDetected => '本页未检出符头';

	/// zh: '谱表 $staff · 小节 $bar'
	String staffBarSummary({required Object staff, required Object bar}) => '谱表 ${staff}   ·   小节 ${bar}';

	/// zh: '待确认'
	String get pending => '待确认';

	/// zh: '谱表 $staff / 第 $bar 小节 / 声部 $voice'
	String positionSummary({required Object staff, required Object bar, required Object voice}) => '谱表 ${staff}    /    第 ${bar} 小节    /    声部 ${voice}';

	/// zh: '识别 $recognized → 实际 $actual'
	String pitchComparison({required Object recognized, required Object actual}) => '识别 ${recognized}    →    实际 ${actual}';

	/// zh: '谱号 $clef · 调号升降数 $fifths'
	String clefAndFifths({required Object clef, required Object fifths}) => '谱号 ${clef}    ·    调号升降数 ${fifths}';

	/// zh: '依据 人工修正'
	String get basisManual => '依据    人工修正';

	/// zh: '依据 谱号证据有冲突，请核对原谱'
	String get basisConflict => '依据    谱号证据有冲突，请核对原谱';

	/// zh: '依据 识别结果与谱表位置'
	String get basisDefault => '依据    识别结果与谱表位置';

	/// zh: '调整唱名或音高'
	String get adjustAction => '调整唱名或音高';

	/// zh: '移除$kind修正'
	String removeEdit({required Object kind}) => '移除${kind}修正';

	/// zh: '移除$kind修正 · $start 小节起'
	String removeEditFrom({required Object kind, required Object start}) => '移除${kind}修正 · ${start} 小节起';

	/// zh: '已更新 $count 个音符'
	String updatedNotes({required Object count}) => '已更新 ${count} 个音符';

	/// zh: '保存失败 · $error'
	String saveFailed({required Object error}) => '保存失败 · ${error}';

	/// zh: '唱名区间'
	String get kindNaming => '唱名区间';

	/// zh: '谱号'
	String get kindClef => '谱号';

	/// zh: '调号'
	String get kindKey => '调号';

	/// zh: '实际音高'
	String get kindPitch => '实际音高';

	/// zh: '固定调'
	String get modeFixed => '固定调';

	/// zh: '首调'
	String get modeMovable => '首调';

	/// zh: '自定义调'
	String get modeCustom => '自定义调';

	/// zh: '修改内容'
	String get editField => '修改内容';

	/// zh: '唱名方式'
	String get namingMode => '唱名方式';

	/// zh: '参考音 1，例如 G4 或 Bb3'
	String get referencePitchHint => '参考音 1，例如 G4 或 Bb3';

	/// zh: '调号未知，先修正调号或使用自定义调。'
	String get unknownKeyHint => '调号未知，先修正调号或使用自定义调。';

	/// zh: '确认参考音'
	String get confirmTonic => '确认参考音';

	/// zh: '$tonic · 大调'
	String majorKey({required Object tonic}) => '${tonic} · 大调';

	/// zh: '$tonic · 关系小调'
	String relativeMinor({required Object tonic}) => '${tonic} · 关系小调';

	/// zh: '起始小节'
	String get startBar => '起始小节';

	/// zh: '结束小节（含）'
	String get endBar => '结束小节（含）';

	/// zh: '应用于本页各谱表。结束留空时持续到下一设置或本页末。'
	String get namingScopeHint => '应用于本页各谱表。结束留空时持续到下一设置或本页末。';

	/// zh: '高音谱号'
	String get trebleClef => '高音谱号';

	/// zh: '低音谱号'
	String get bassClef => '低音谱号';

	/// zh: '调号升降数'
	String get fifthsLabel => '调号升降数';

	/// zh: '无升降号'
	String get noAccidentals => '无升降号';

	/// zh: '1 个升号'
	String get oneSharp => '1 个升号';

	/// zh: '$count 个升号'
	String sharpCount({required Object count}) => '${count} 个升号';

	/// zh: '1 个降号'
	String get oneFlat => '1 个降号';

	/// zh: '$count 个降号'
	String flatCount({required Object count}) => '${count} 个降号';

	/// zh: '从该位置开始，持续到本谱表下一个同类事件或谱表末。'
	String get clefKeyScopeHint => '从该位置开始，持续到本谱表下一个同类事件或谱表末。';

	/// zh: '实际音高，例如 F#4'
	String get pitchHint => '实际音高，例如 F#4';

	/// zh: '请检查起止小节'
	String get invalidMeasureRange => '请检查起止小节';

	/// zh: '请填写音名及八度，例如 G4、Bb3 或 F#4'
	String get invalidPitch => '请填写音名及八度，例如 G4、Bb3 或 F#4';

	/// zh: '应用修改'
	String get applyAction => '应用修改';
}

// Path: project
class Translations$project$zh {
	Translations$project$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '保存工程与导出 PDF'
	String get menuTooltip => '保存工程与导出 PDF';

	/// zh: '保存工程'
	String get saveProject => '保存工程';

	/// zh: '工程另存为…'
	String get saveProjectAs => '工程另存为…';

	/// zh: '导出 PDF…'
	String get exportPdf => '导出 PDF…';

	/// zh: '修订 $revision 已写入工程文件 · $file'
	String saved({required Object revision, required Object file}) => '修订 ${revision} 已写入工程文件 · ${file}';

	/// zh: '已导出 $pages 页 · $file'
	String exported({required Object pages, required Object file}) => '已导出 ${pages} 页 · ${file}';

	/// zh: '$name-简谱'
	String exportFileName({required Object name}) => '${name}-简谱';

	/// zh: '写入失败，请检查文件是否被占用、目录权限和可用磁盘空间。'
	String get writeFailed => '写入失败，请检查文件是否被占用、目录权限和可用磁盘空间。';

	/// zh: '导出前检查 · $pages 页需留意'
	String preflightTitle({required Object pages}) => '导出前检查 · ${pages} 页需留意';

	/// zh: '将保留全部原页，仅导出当前可见的标注。未识别页保留原谱。'
	String get preflightBody => '将保留全部原页，仅导出当前可见的标注。未识别页保留原谱。';

	/// zh: '返回处理'
	String get backToEdit => '返回处理';

	/// zh: '按当前内容继续'
	String get continueCurrent => '按当前内容继续';

	/// zh: '导出预览 修订 $revision · $count 个标注'
	String previewTitle({required Object revision, required Object count}) => '导出预览　修订 ${revision} · ${count} 个标注';

	/// zh: '上一页'
	String get previousPage => '上一页';

	/// zh: '下一页'
	String get nextPage => '下一页';

	/// zh: '导出 PDF'
	String get exportPdfAction => '导出 PDF';
}

// Path: reader
class Translations$reader$zh {
	Translations$reader$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '最近打开'
	String get recent => '最近打开';

	/// zh: '页面缩略图'
	String get thumbnails => '页面缩略图';

	/// zh: '页面 · $count'
	String pageCount({required Object count}) => '页面  ·  ${count}';

	/// zh: '缩小'
	String get zoomOut => '缩小';

	/// zh: '缩放比例'
	String get zoomLevel => '缩放比例';

	/// zh: '放大'
	String get zoomIn => '放大';

	/// zh: '适页'
	String get fitPage => '适页';

	/// zh: '适宽'
	String get fitWidth => '适宽';

	/// zh: '调试定位点 (F8)'
	String get debugLocator => '调试定位点 (F8)';

	/// zh: '编辑标注'
	String get editAnnotations => '编辑标注';

	/// zh: '识别乐谱'
	String get recognize => '识别乐谱';

	/// zh: '识别中'
	String get recognizing => '识别中';

	/// zh: '识别中 $percent%'
	String recognizingPercent({required Object percent}) => '识别中 ${percent}%';

	/// zh: '打开 PDF 或工程'
	String get openFile => '打开 PDF 或工程';

	/// zh: '未提交 · $e'
	String notSaved({required Object e}) => '未提交 · ${e}';

	/// zh: '保存配色失败 · $e'
	String paletteFailed({required Object e}) => '保存配色失败 · ${e}';

	/// zh: '补漏 · 实际音高'
	String get addNoteTitle => '补漏 · 实际音高';

	/// zh: '例如 G4、Bb3 或 F#4'
	String get addNoteHint => '例如 G4、Bb3 或 F#4';

	/// zh: '上一页'
	String get previousPage => '上一页';

	/// zh: '下一页'
	String get nextPage => '下一页';

	/// zh: '定位模式 · 点击查看坐标'
	String get locatorHint => '定位模式 · 点击查看坐标';

	/// zh: '$x, $y pt'
	String locatorPoint({required Object x, required Object y}) => '${x}, ${y} pt';

	/// zh: 'Ctrl + 滚轮缩放 · 拖动简谱移动 · 拖动空白平移 · ← → 翻页'
	String get navigationHint => 'Ctrl + 滚轮缩放    ·    拖动简谱移动    ·    拖动空白平移    ·    ← → 翻页';

	/// zh: '工作区 $id · 修订 $rev'
	String revisionTooltip({required Object id, required Object rev}) => '工作区 ${id} · 修订 ${rev}';

	/// zh: '已写入工程文件'
	String get archived => '已写入工程文件';

	/// zh: '已在本机保存 · 未归档'
	String get unarchived => '已在本机保存 · 未归档';

	/// zh: '本机状态不可用'
	String get stateUnavailable => '本机状态不可用';

	/// zh: '正在读取…'
	String get reading => '正在读取…';

	/// zh: '渲染失败，点击重试'
	String get renderFailed => '渲染失败，点击重试';

	late final Translations$reader$errors$zh errors = Translations$reader$errors$zh._(_root);
	late final Translations$reader$annotations$zh annotations = Translations$reader$annotations$zh._(_root);
}

// Path: recognition
class Translations$recognition$zh {
	Translations$recognition$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '跟随工程'
	String get labelInherit => '跟随工程';

	/// zh: '手动指定'
	String get labelManual => '手动指定';

	/// zh: '多模板评分'
	String get labelRanked => '多模板评分';

	/// zh: '字体线索与评分一致'
	String get labelFontHint => '字体线索与评分一致';

	/// zh: '得分接近'
	String get labelTie => '得分接近';

	/// zh: '质量证据不足'
	String get labelWeak => '质量证据不足';

	/// zh: '部分模板不可用'
	String get labelPartial => '部分模板不可用';

	/// zh: '页面无谱'
	String get labelNoMusic => '页面无谱';

	/// zh: '没有可用模板'
	String get labelNoValidTemplate => '没有可用模板';

	/// zh: '识别乐谱'
	String get title => '识别乐谱';

	/// zh: '随应用提供 Audiveris、JDK 和 Python，无需配置'
	String get bundledTooltip => '随应用提供 Audiveris、JDK 和 Python，无需配置';

	/// zh: '内置引擎'
	String get bundledBadge => '内置引擎';

	/// zh: '引擎设置'
	String get engineSettingsTooltip => '引擎设置';

	/// zh: '收起识别面板'
	String get collapseTooltip => '收起识别面板';

	/// zh: '本机识别配置读取失败。'
	String get configReadFailed => '本机识别配置读取失败。';

	/// zh: '配置 Audiveris 和 JDK'
	String get configureAudiveris => '配置 Audiveris 和 JDK';

	/// zh: '识别范围'
	String get scopeLabel => '识别范围';

	/// zh: '当前页 · $page'
	String scopeCurrent({required Object page}) => '当前页  ·  ${page}';

	/// zh: '全部 $total 页'
	String scopeAll({required Object total}) => '全部 ${total} 页';

	/// zh: '指定页码'
	String get scopeRange => '指定页码';

	/// zh: '页码，例如 1,3-5'
	String get pageRangeLabel => '页码，例如 1,3-5';

	/// zh: '工程模板'
	String get templateLabel => '工程模板';

	/// zh: '第 $page 页覆盖'
	String pageOverrideLabel({required Object page}) => '第 ${page} 页覆盖';

	/// zh: '识别参数 · $dpi DPI'
	String paramsTitle({required Object dpi}) => '识别参数   ·   ${dpi} DPI';

	/// zh: '分辨率'
	String get resolutionLabel => '分辨率';

	/// zh: '$dpi DPI'
	String dpiValue({required Object dpi}) => '${dpi} DPI';

	/// zh: '提前结束阈值'
	String get earlyThresholdLabel => '提前结束阈值';

	/// zh: '单模板超时'
	String get timeoutLabel => '单模板超时';

	/// zh: '$seconds 秒'
	String timeoutSeconds({required Object seconds}) => '${seconds} 秒';

	/// zh: '开始识别'
	String get start => '开始识别';

	/// zh: '取消任务'
	String get cancelTask => '取消任务';

	/// zh: '其他工作区正在识别，请稍候。'
	String get otherWorkspaceBusy => '其他工作区正在识别，请稍候。';

	/// zh: '仅重试失败页（$count）'
	String retryFailed({required Object count}) => '仅重试失败页（${count}）';

	/// zh: '恢复中断任务'
	String get resumeInterrupted => '恢复中断任务';

	/// zh: '逐页结果'
	String get pageResults => '逐页结果';

	/// zh: '$count 个符头'
	String headCount({required Object count}) => '${count} 个符头';

	/// zh: '结果按页保存。识别时可继续翻页、缩放或收起面板。'
	String get resultsHint => '结果按页保存。识别时可继续翻页、缩放或收起面板。';

	/// zh: '检查引擎'
	String get stageEngine => '检查引擎';

	/// zh: '准备页面'
	String get stagePrepare => '准备页面';

	/// zh: '提交识别结果'
	String get stageSubmit => '提交识别结果';

	/// zh: '渲染页面'
	String get stageRender => '渲染页面';

	/// zh: '请输入有效页码，例如 1,3-5'
	String get invalidPageRange => '请输入有效页码，例如 1,3-5';

	/// zh: '、'
	String get listSeparator => '、';

	/// zh: '字体线索 $hints'
	String fontHints({required Object hints}) => '字体线索  ${hints}';

	/// zh: '$count 个符头 · $seconds s'
	String diagnosticSummary({required Object count, required Object seconds}) => '${count} 个符头  ·  ${seconds} s';

	/// zh: '缓存'
	String get cached => '缓存';

	/// zh: '生效模板 $name'
	String effectiveTemplate({required Object name}) => '生效模板 ${name}';

	/// zh: '证据不足'
	String get insufficientEvidence => '证据不足';

	/// zh: '可信度'
	String get partGrade => '可信度';

	/// zh: '谱线位置'
	String get partGrid => '谱线位置';

	/// zh: '符干关联'
	String get partLink => '符干关联';

	/// zh: '节奏'
	String get partRhythm => '节奏';

	/// zh: '重复'
	String get partDuplicate => '重复';

	/// zh: '孤立'
	String get partOrphan => '孤立';

	/// zh: '缺失'
	String get partGap => '缺失';

	/// zh: '当前仍保留旧批次。确认后切换到新结果。'
	String get keepOldBatch => '当前仍保留旧批次。确认后切换到新结果。';

	/// zh: '采用新批次'
	String get adoptNewBatch => '采用新批次';

	/// zh: '紫框标出谱号。点击符头框查看来源与 ID。'
	String get inspectHint => '紫框标出谱号。点击符头框查看来源与 ID。';

	/// zh: '本机识别引擎'
	String get pathDialogTitle => '本机识别引擎';

	/// zh: '选择含 app 文件夹的 Audiveris 目录、含 bin 文件夹的 JDK 目录，以及已安装 PyMuPDF 的 Python。'
	String get pathDialogInstructions => '选择含 app 文件夹的 Audiveris 目录、含 bin 文件夹的 JDK 目录，以及已安装 PyMuPDF 的 Python。';

	/// zh: 'Audiveris 目录'
	String get audiverisDir => 'Audiveris 目录';

	/// zh: 'JDK 目录'
	String get jdkDir => 'JDK 目录';

	/// zh: 'Python 可执行文件'
	String get pythonExe => 'Python 可执行文件';

	/// zh: '选择$label'
	String chooseField({required Object label}) => '选择${label}';

	/// zh: '保存设置'
	String get saveSettings => '保存设置';

	/// zh: '保存失败 $error'
	String saveFailed({required Object error}) => '保存失败 ${error}';

	/// zh: '在阅读器右侧“简谱修改”栏的“音高校对”页签中查看与修改；打开本面板或按 F8 后点击符头框也可直接定位到该符头。'
	String get reviewInRightbar => '在阅读器右侧“简谱修改”栏的“音高校对”页签中查看与修改；打开本面板或按 F8 后点击符头框也可直接定位到该符头。';

	/// zh: '$pitch · $template · 可信度 $grade'
	String descLine1({required Object pitch, required Object template, required Object grade}) => '${pitch}   ·   ${template}   ·   可信度 ${grade}';

	/// zh: '系统 $system 谱表 $staff 小节 $measure'
	String descSystem({required Object system, required Object staff, required Object measure}) => '系统 ${system}   谱表 ${staff}   小节 ${measure}';

	/// zh: '和弦 $chord 声部 $voice'
	String descVoicing({required Object chord, required Object voice}) => '和弦 ${chord}   声部 ${voice}';

	/// zh: '图像谱号 $visualClef PDF 谱号 $pdfClef'
	String descClefs({required Object visualClef, required Object pdfClef}) => '图像谱号 ${visualClef}   PDF 谱号 ${pdfClef}';

	/// zh: '引擎谱号 $clef 调号升降数 $fifths'
	String descEngineClef({required Object clef, required Object fifths}) => '引擎谱号 ${clef}   调号升降数 ${fifths}';

	/// zh: '临时记号 $accidental 八度线索 $octaveShift'
	String descAccidental({required Object accidental, required Object octaveShift}) => '临时记号 ${accidental}   八度线索 ${octaveShift}';

	/// zh: '符头框 $box pt'
	String descBox({required Object box}) => '符头框 ${box} pt';

	/// zh: 'Audiveris #$id 批次 $batch'
	String descBatch({required Object id, required Object batch}) => 'Audiveris #${id}   批次 ${batch}';

	late final Translations$recognition$status$zh status = Translations$recognition$status$zh._(_root);
}

// Path: rightbar
class Translations$rightbar$zh {
	Translations$rightbar$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '简谱修改'
	String get title => '简谱修改';

	/// zh: '简谱'
	String get tabNotation => '简谱';

	/// zh: '音高校对'
	String get tabReview => '音高校对';

	/// zh: '符头详情'
	String get detailsTitle => '符头详情';

	/// zh: '请先加宽窗口，再打开音高校对。'
	String get widenHint => '请先加宽窗口，再打开音高校对。';

	/// zh: '收起简谱栏'
	String get collapse => '收起简谱栏';

	/// zh: '展开简谱栏'
	String get show => '展开简谱栏';

	/// zh: '更多编辑…'
	String get more => '更多编辑…';

	/// zh: '数字'
	String get number => '数字';

	/// zh: '升降号'
	String get alter => '升降号';

	/// zh: '八度点'
	String get dots => '八度点';

	/// zh: '降号'
	String get flat => '降号';

	/// zh: '还原号'
	String get natural => '还原号';

	/// zh: '升号'
	String get sharp => '升号';

	/// zh: '增加八度点'
	String get dotAdd => '增加八度点';

	/// zh: '减少八度点'
	String get dotRemove => '减少八度点';

	/// zh: '无点'
	String get dotNone => '无点';

	/// zh: '恢复唱名'
	String get restore => '恢复唱名';

	/// zh: '已锁定'
	String get locked => '已锁定';

	/// zh: '解锁后可修改简谱'
	String get lockedHint => '解锁后可修改简谱';

	/// zh: '未选中标注'
	String get emptyTitle => '未选中标注';

	/// zh: '拖动简谱数字可自由调整位置；点选数字或符头，即可在这里修改。'
	String get emptyHint => '拖动简谱数字可自由调整位置；点选数字或符头，即可在这里修改。';

	/// zh: '已选 $count 项'
	String selected({required Object count}) => '已选 ${count} 项';

	/// zh: '实际音高'
	String get pitch => '实际音高';

	/// zh: '谱表 $staff'
	String staff({required Object staff}) => '谱表 ${staff}';

	/// zh: '小节 $bar'
	String bar({required Object bar}) => '小节 ${bar}';

	/// zh: '解锁'
	String get unlock => '解锁';

	/// zh: '加点'
	String get dotAddShort => '加点';

	/// zh: '减点'
	String get dotRemoveShort => '减点';
}

// Path: settings
class Translations$settings$zh {
	Translations$settings$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '外观与语言'
	String get title => '外观与语言';

	/// zh: '更改立即生效并保存在本机。'
	String get subtitle => '更改立即生效并保存在本机。';

	/// zh: '主题'
	String get theme => '主题';

	/// zh: '跟随系统'
	String get themeSystem => '跟随系统';

	/// zh: '浅色'
	String get themeLight => '浅色';

	/// zh: '深色'
	String get themeDark => '深色';

	/// zh: '语言'
	String get language => '语言';

	/// zh: '简体中文'
	String get languageZh => '简体中文';

	/// zh: 'English'
	String get languageEn => 'English';

	/// zh: '外观与语言'
	String get openSettings => '外观与语言';

	/// zh: '偏好仅保存在本机'
	String get localHint => '偏好仅保存在本机';
}

// Path: app.filePicker
class Translations$app$filePicker$zh {
	Translations$app$filePicker$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: 'PDF 乐谱与 DuoScore 工程'
	String get pdfOrProject => 'PDF 乐谱与 DuoScore 工程';

	/// zh: 'DuoScore 工程'
	String get project => 'DuoScore 工程';

	/// zh: 'PDF 文档'
	String get pdfDocument => 'PDF 文档';

	/// zh: 'PDF'
	String get pdf => 'PDF';
}

// Path: app.errors
class Translations$app$errors$zh {
	Translations$app$errors$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '缺少工作区配置'
	String get missingWorkspace => '缺少工作区配置';

	/// zh: '同名文件已存在，请指定带 .$ext 扩展名的文件名。'
	String duplicateFile({required Object ext}) => '同名文件已存在，请指定带 .${ext} 扩展名的文件名。';
}

// Path: common.problem
class Translations$common$problem$zh {
	Translations$common$problem$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '谱号识别结果不一致'
	String get clefConflict => '谱号识别结果不一致';

	/// zh: '谱号未知'
	String get unknownClef => '谱号未知';

	/// zh: '符头位置与音高不符'
	String get geometry => '符头位置与音高不符';

	/// zh: '符头偏离线间位置'
	String get offGrid => '符头偏离线间位置';

	/// zh: '声部未知'
	String get unknownVoice => '声部未知';

	/// zh: '谱表未知'
	String get unknownStaff => '谱表未知';

	/// zh: '小节未知'
	String get unknownMeasure => '小节未知';

	/// zh: '变音存在歧义'
	String get accidental => '变音存在歧义';

	/// zh: '八度移位不明确'
	String get shift => '八度移位不明确';

	/// zh: '延音起点待核对'
	String get tie => '延音起点待核对';

	/// zh: '跨谱表关系待核对'
	String get ambiguousStaff => '跨谱表关系待核对';

	/// zh: '跨声部关系待核对'
	String get ambiguousVoice => '跨声部关系待核对';

	/// zh: '请确认调性'
	String get tonality => '请确认调性';

	/// zh: '音高未知'
	String get unknownPitch => '音高未知';

	/// zh: '重升降需校对'
	String get complexAlter => '重升降需校对';

	/// zh: '符头可信度偏低'
	String get weak => '符头可信度偏低';

	/// zh: '原谱附近没有足够空白'
	String get layoutInk => '原谱附近没有足够空白';

	/// zh: '邻近标注或保护区占用空间'
	String get layoutSpace => '邻近标注或保护区占用空间';

	/// zh: '页面边界或偏移限制内无解'
	String get layoutLimit => '页面边界或偏移限制内无解';
}

// Path: common.digit
class Translations$common$digit$zh {
	Translations$common$digit$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '上1点'
	String get aboveOne => '上1点';

	/// zh: '上$n点'
	String aboveMany({required Object n}) => '上${n}点';

	/// zh: '下1点'
	String get belowOne => '下1点';

	/// zh: '下$n点'
	String belowMany({required Object n}) => '下${n}点';
}

// Path: editor.merge
class Translations$editor$merge$zh {
	Translations$editor$merge$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '合并预览 · 第 $page 页'
	String title({required Object page}) => '合并预览 · 第 ${page} 页';

	/// zh: '自动迁移 $bound 项 待确认 $pending 项'
	String summary({required Object bound, required Object pending}) => '自动迁移 ${bound} 项　待确认 ${pending} 项';

	/// zh: '确认后切换识别批次。待确认项可在编辑面板找回或改绑。'
	String get notice => '确认后切换识别批次。待确认项可在编辑面板找回或改绑。';

	/// zh: '谱表 $staff · 小节 $measure · $pitch'
	String row({required Object staff, required Object measure, required Object pitch}) => '谱表 ${staff} · 小节 ${measure} · ${pitch}';

	/// zh: '待校对'
	String get pendingPitch => '待校对';

	/// zh: '确认合并'
	String get confirm => '确认合并';

	/// zh: '未合并 · $error'
	String failed({required Object error}) => '未合并 · ${error}';
}

// Path: editor.pending
class Translations$editor$pending$zh {
	Translations$editor$pending$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '待确认修改 · $count'
	String section({required Object count}) => '待确认修改 · ${count}';

	/// zh: '第 $page 页 · $pitch · $reason'
	String item({required Object page, required Object pitch, required Object reason}) => '第 ${page} 页 · ${pitch} · ${reason}';

	/// zh: '待核对'
	String get defaultReason => '待核对';

	/// zh: '原位置 ($x, $y)'
	String original({required Object x, required Object y}) => '原位置 (${x}, ${y})';

	/// zh: '前往原页'
	String get goToPage => '前往原页';

	/// zh: '独立找回'
	String get recover => '独立找回';

	/// zh: '改绑所选'
	String get rebind => '改绑所选';

	/// zh: '放弃'
	String get discard => '放弃';

	/// zh: '放弃这项修改？'
	String get discardTitle => '放弃这项修改？';

	/// zh: '确认放弃'
	String get confirmDiscard => '确认放弃';
}

// Path: editor.reason
class Translations$editor$reason$zh {
	Translations$editor$reason$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '符头消失或谱表、小节已变'
	String get noteGone => '符头消失或谱表、小节已变';

	/// zh: '近邻歧义'
	String get neighbor => '近邻歧义';

	/// zh: '音高或声部改变'
	String get musicChanged => '音高或声部改变';

	/// zh: '和弦拆分或合并'
	String get chordChanged => '和弦拆分或合并';
}

// Path: editor.panel
class Translations$editor$panel$zh {
	Translations$editor$panel$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '编辑 · 已选 $count'
	String title({required Object count}) => '编辑 · 已选 ${count}';

	/// zh: '撤销'
	String get undo => '撤销';

	/// zh: '重做'
	String get redo => '重做';

	/// zh: '结束编辑'
	String get finish => '结束编辑';

	/// zh: '冲突检查未完成，请重新打开编辑器'
	String get checkFailed => '冲突检查未完成，请重新打开编辑器';

	/// zh: '$count 处可能重叠或越界，已保留位置'
	String warnings({required Object count}) => '${count} 处可能重叠或越界，已保留位置';

	/// zh: '补漏'
	String get addMissing => '补漏';

	/// zh: '取消补漏'
	String get cancelAdd => '取消补漏';

	/// zh: '吸附'
	String get snap => '吸附';

	/// zh: '点击遗漏的符头并输入实际音高。'
	String get addHint => '点击遗漏的符头并输入实际音高。';

	/// zh: '拖动简谱可自由移动；拖动空白处框选，Ctrl 加选。按住空格拖动平移。'
	String get selectHint => '拖动简谱可自由移动；拖动空白处框选，Ctrl 加选。按住空格拖动平移。';

	/// zh: '数值超出可用范围'
	String get outOfRange => '数值超出可用范围';

	late final Translations$editor$panel$state$zh state = Translations$editor$panel$state$zh._(_root);

	/// zh: '第 $page 页 · $state'
	String status({required Object page, required Object state}) => '第 ${page} 页 · ${state}';

	/// zh: '$pitch → $digit · 谱表 $staff / 小节 $bar'
	String selection({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}   ·   谱表 ${staff} / 小节 ${bar}';

	late final Translations$editor$panel$digit$zh digit = Translations$editor$panel$digit$zh._(_root);

	/// zh: '锁定内容与当前音乐结果不同'
	String get mismatch => '锁定内容与当前音乐结果不同';

	/// zh: '解锁'
	String get unlock => '解锁';

	/// zh: '锁定'
	String get lock => '锁定';

	/// zh: '自动位置'
	String get autoPosition => '自动位置';

	/// zh: '选择整组'
	String get selectGroup => '选择整组';

	/// zh: '数字'
	String get number => '数字';

	/// zh: '八度点'
	String get dots => '八度点';

	/// zh: '无点'
	String get dotNone => '无点';

	/// zh: '上 $count 点'
	String dotUp({required Object count}) => '上 ${count} 点';

	/// zh: '下 $count 点'
	String dotDown({required Object count}) => '下 ${count} 点';

	/// zh: '演奏手'
	String get hand => '演奏手';

	/// zh: '左手'
	String get handLeft => '左手';

	/// zh: '右手'
	String get handRight => '右手';

	/// zh: '恢复唱名'
	String get restoreDigit => '恢复唱名';

	/// zh: '升八度'
	String get octaveUp => '升八度';

	/// zh: '降八度'
	String get octaveDown => '降八度';

	/// zh: '位置与分组'
	String get positionGroup => '位置与分组';

	/// zh: '水平对齐'
	String get alignY => '水平对齐';

	/// zh: '垂直对齐'
	String get alignX => '垂直对齐';

	/// zh: '横向等距'
	String get spaceX => '横向等距';

	/// zh: '纵向等距'
	String get spaceY => '纵向等距';

	/// zh: '合并组'
	String get merge => '合并组';

	/// zh: '拆分组'
	String get split => '拆分组';
}

// Path: editor.style
class Translations$editor$style$zh {
	Translations$editor$style$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '样式范围'
	String get scope => '样式范围';

	late final Translations$editor$style$scopeName$zh scopeName = Translations$editor$style$scopeName$zh._(_root);

	/// zh: '常规'
	String get regular => '常规';

	/// zh: '加粗'
	String get bold => '加粗';

	/// zh: '透明度'
	String get opacity => '透明度';

	/// zh: '不透明度'
	String get opacityTitle => '不透明度';

	/// zh: '组内间距'
	String get gap => '组内间距';

	/// zh: '字号'
	String get fontSize => '字号';

	/// zh: '恢复继承'
	String get inherit => '恢复继承';

	late final Translations$editor$style$field$zh field = Translations$editor$style$field$zh._(_root);

	/// zh: '预设名称'
	String get presetName => '预设名称';

	/// zh: '保存预设'
	String get savePreset => '保存预设';

	/// zh: '套用预设'
	String get applyPreset => '套用预设';
}

// Path: editor.layout
class Translations$editor$layout$zh {
	Translations$editor$layout$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '智能排版'
	String get title => '智能排版';

	/// zh: '排版范围'
	String get scope => '排版范围';

	late final Translations$editor$layout$scopeName$zh scopeName = Translations$editor$layout$scopeName$zh._(_root);

	/// zh: '位置偏好'
	String get preference => '位置偏好';

	late final Translations$editor$layout$placement$zh placement = Translations$editor$layout$placement$zh._(_root);

	/// zh: '目标字号'
	String get target => '目标字号';

	/// zh: '最小字号'
	String get minimum => '最小字号';

	/// zh: '安全距离'
	String get gap => '安全距离';

	/// zh: '最大水平偏移'
	String get offset => '最大水平偏移';

	/// zh: '4–20'
	String get minimumHint => '4–20';

	/// zh: '0–6'
	String get gapHint => '0–6';

	/// zh: '0–12'
	String get offsetHint => '0–12';

	/// zh: '允许缩小'
	String get allowShrink => '允许缩小';

	/// zh: '允许换边'
	String get allowFlip => '允许换边';

	/// zh: '智能排版先对齐每个谱表下方的数字，放不下时再向八个方向找空白。目标字号留空时跟随谱线间距。锁定和人工定位的标注保留原位。'
	String get hint => '智能排版先对齐每个谱表下方的数字，放不下时再向八个方向找空白。目标字号留空时跟随谱线间距。锁定和人工定位的标注保留原位。';

	late final Translations$editor$layout$conflict$zh conflict = Translations$editor$layout$conflict$zh._(_root);

	/// zh: '请检查字号下限、安全距离及水平偏移'
	String get invalidOptions => '请检查字号下限、安全距离及水平偏移';

	/// zh: '准备排版…'
	String get prepare => '准备排版…';

	/// zh: '正在排版 $done / $total'
	String progress({required Object done, required Object total}) => '正在排版  ${done} / ${total}';

	/// zh: '应用排版'
	String get apply => '应用排版';

	/// zh: '未保存 · $error'
	String unsaved({required Object error}) => '未保存 · ${error}';

	/// zh: '已排版 $pages 页 · 放置 $placed · 冲突 $conflicts · 保护 $protected'
	String done({required Object pages, required Object placed, required Object conflicts, required Object protected}) => '已排版 ${pages} 页  ·  放置 ${placed}  ·  冲突 ${conflicts}  ·  保护 ${protected}';

	/// zh: '无法读取排版参数 · $error'
	String loadFailed({required Object error}) => '无法读取排版参数 · ${error}';
}

// Path: reader.errors
class Translations$reader$errors$zh {
	Translations$reader$errors$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '无法读写文件，请检查权限和磁盘空间。'
	String get fileRead => '无法读写文件，请检查权限和磁盘空间。';

	/// zh: '无法打开工作区，请检查文件格式、存储空间或应用版本。'
	String get openWorkspace => '无法打开工作区，请检查文件格式、存储空间或应用版本。';
}

// Path: reader.annotations
class Translations$reader$annotations$zh {
	Translations$reader$annotations$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '谱表配色'
	String get paletteStaff => '谱表配色';

	/// zh: '演奏手配色'
	String get paletteHand => '演奏手配色';

	/// zh: '单色'
	String get paletteMono => '单色';

	/// zh: '标注配色'
	String get paletteTooltip => '标注配色';

	/// zh: '全谱疑点'
	String get allIssuesTitle => '全谱疑点';

	/// zh: '只看排版冲突 · $count'
	String onlyConflicts({required Object count}) => '只看排版冲突 · ${count}';

	/// zh: '第 $page 页 · 符头 $uid'
	String issueLocation({required Object page, required Object uid}) => '第 ${page} 页 · 符头 ${uid}';

	/// zh: '按住对照原谱 (V)'
	String get holdCompare => '按住对照原谱 (V)';

	/// zh: '原谱'
	String get original => '原谱';

	/// zh: '排版'
	String get layout => '排版';

	/// zh: '上一处疑点 (Shift+F3)'
	String get previousIssue => '上一处疑点 (Shift+F3)';

	/// zh: '下一处疑点 (F3)'
	String get nextIssue => '下一处疑点 (F3)';

	/// zh: '疑点 $current/$total'
	String issueCounter({required Object current, required Object total}) => '疑点 ${current}/${total}';

	/// zh: '疑点 $total'
	String issueCount({required Object total}) => '疑点 ${total}';

	/// zh: '调整排版'
	String get adjustLayout => '调整排版';

	/// zh: '校对所选'
	String get reviewSelected => '校对所选';

	/// zh: '标注读取失败，请重新打开'
	String get loadFailed => '标注读取失败，请重新打开';

	/// zh: '原谱对照中'
	String get comparing => '原谱对照中';

	/// zh: '第 $page 页 · $label'
	String issueStatus({required Object page, required Object label}) => '第 ${page} 页 · ${label}';

	/// zh: '$pitch → $digit 谱表 $staff · 小节 $bar'
	String rowStatus({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}    谱表 ${staff} · 小节 ${bar}';

	/// zh: '识别乐谱后显示简谱'
	String get recognizeHint => '识别乐谱后显示简谱';

	/// zh: '本页 $visible / $total 个标注'
	String pageMarks({required Object visible, required Object total}) => '本页 ${visible} / ${total} 个标注';

	/// zh: '本页 $visible / $total 个标注 · 冲突 $conflicts'
	String pageMarksConflicts({required Object visible, required Object total, required Object conflicts}) => '本页 ${visible} / ${total} 个标注 · 冲突 ${conflicts}';

	/// zh: '谱表'
	String get staff => '谱表';

	/// zh: '声部'
	String get voice => '声部';

	/// zh: '筛选谱表'
	String get filterStaff => '筛选谱表';

	/// zh: '筛选声部'
	String get filterVoice => '筛选声部';

	/// zh: '全部谱表'
	String get allStaff => '全部谱表';

	/// zh: '全部声部'
	String get allVoice => '全部声部';

	/// zh: '谱表 $value'
	String staffValue({required Object value}) => '谱表 ${value}';

	/// zh: '声部 $value'
	String voiceValue({required Object value}) => '声部 ${value}';
}

// Path: recognition.status
class Translations$recognition$status$zh {
	Translations$recognition$status$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '排队中'
	String get queued => '排队中';

	/// zh: '识别中'
	String get running => '识别中';

	/// zh: '已完成'
	String get ok => '已完成';

	/// zh: '无谱'
	String get blank => '无谱';

	/// zh: '待校对'
	String get review => '待校对';

	/// zh: '失败'
	String get failed => '失败';

	/// zh: '已中断'
	String get interrupted => '已中断';

	/// zh: '已取消'
	String get cancelled => '已取消';
}

// Path: editor.panel.state
class Translations$editor$panel$state$zh {
	Translations$editor$panel$state$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '已锁定'
	String get locked => '已锁定';

	/// zh: '人工定位'
	String get manual => '人工定位';

	/// zh: '人工覆盖'
	String get overridden => '人工覆盖';

	/// zh: '自动标注'
	String get auto => '自动标注';
}

// Path: editor.panel.digit
class Translations$editor$panel$digit$zh {
	Translations$editor$panel$digit$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '$symbol · 上$count点'
	String up({required Object symbol, required Object count}) => '${symbol} · 上${count}点';

	/// zh: '$symbol · 下$count点'
	String down({required Object symbol, required Object count}) => '${symbol} · 下${count}点';
}

// Path: editor.style.scopeName
class Translations$editor$style$scopeName$zh {
	Translations$editor$style$scopeName$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '默认'
	String get defaults => '默认';

	/// zh: '工程'
	String get project => '工程';

	/// zh: '页面'
	String get page => '页面';

	/// zh: '谱表'
	String get staff => '谱表';

	/// zh: '小节'
	String get measure => '小节';

	/// zh: '标注组'
	String get group => '标注组';

	/// zh: '单个标注'
	String get note => '单个标注';
}

// Path: editor.style.field
class Translations$editor$style$field$zh {
	Translations$editor$style$field$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '颜色'
	String get color => '颜色';

	/// zh: '字号'
	String get size => '字号';

	/// zh: '字体'
	String get font => '字体';

	/// zh: '粗细'
	String get bold => '粗细';

	/// zh: '透明度'
	String get opacity => '透明度';

	/// zh: '组内间距'
	String get gap => '组内间距';

	/// zh: '全部样式'
	String get all => '全部样式';
}

// Path: editor.layout.scopeName
class Translations$editor$layout$scopeName$zh {
	Translations$editor$layout$scopeName$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '所选组'
	String get group => '所选组';

	/// zh: '所在小节'
	String get measure => '所在小节';

	/// zh: '当前页'
	String get page => '当前页';

	/// zh: '全谱'
	String get book => '全谱';
}

// Path: editor.layout.placement
class Translations$editor$layout$placement$zh {
	Translations$editor$layout$placement$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '统一下方，八向避让'
	String get smart => '统一下方，八向避让';

	/// zh: '下方优先'
	String get below => '下方优先';

	/// zh: '上方优先'
	String get above => '上方优先';

	/// zh: '内侧'
	String get inside => '内侧';

	/// zh: '外侧'
	String get outside => '外侧';

	/// zh: '统一基线'
	String get aligned => '统一基线';

	/// zh: '紧贴音符'
	String get close => '紧贴音符';
}

// Path: editor.layout.conflict
class Translations$editor$layout$conflict$zh {
	Translations$editor$layout$conflict$zh._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh: '原谱附近没有足够空白'
	String get layoutInk => '原谱附近没有足够空白';

	/// zh: '邻近标注或保护区占用空间'
	String get layoutSpace => '邻近标注或保护区占用空间';

	/// zh: '页面边界或偏移限制内无解'
	String get layoutLimit => '页面边界或偏移限制内无解';
}

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.resizeWindow' => '请放大窗口',
			'app.unarchivedTitle' => '发现未归档的本机修改',
			'app.unarchivedBody' => ({required Object name, required Object localRevision, required Object archiveRevision}) => '${name} 的本机修订为 ${localRevision}，工程文件为修订 ${archiveRevision}。另开副本会保留这两个版本。',
			'app.keepLocal' => '继续本机版本',
			'app.openCopy' => '另开工程副本',
			'app.pickerFailed' => '无法打开文件选择器。',
			'app.closeErrorTip' => '关闭提示',
			'app.startupFailed' => '启动失败，请检查工作区版本、本机存储权限及 PDFium 安装。',
			'app.filePicker.pdfOrProject' => 'PDF 乐谱与 DuoScore 工程',
			'app.filePicker.project' => 'DuoScore 工程',
			'app.filePicker.pdfDocument' => 'PDF 文档',
			'app.filePicker.pdf' => 'PDF',
			'app.errors.missingWorkspace' => '缺少工作区配置',
			'app.errors.duplicateFile' => ({required Object ext}) => '同名文件已存在，请指定带 .${ext} 扩展名的文件名。',
			'common.cancel' => '取消',
			'common.close' => '关闭',
			'common.back' => '返回',
			'common.done' => '完成',
			'common.delete' => '删除',
			'common.auto' => '自动',
			'common.unknown' => '未知',
			'common.no' => '否',
			'common.ok' => '确定',
			'common.open' => '打开',
			'common.none' => '无',
			'common.pageN' => ({required Object page}) => '第 ${page} 页',
			'common.problem.clefConflict' => '谱号识别结果不一致',
			'common.problem.unknownClef' => '谱号未知',
			'common.problem.geometry' => '符头位置与音高不符',
			'common.problem.offGrid' => '符头偏离线间位置',
			'common.problem.unknownVoice' => '声部未知',
			'common.problem.unknownStaff' => '谱表未知',
			'common.problem.unknownMeasure' => '小节未知',
			'common.problem.accidental' => '变音存在歧义',
			'common.problem.shift' => '八度移位不明确',
			'common.problem.tie' => '延音起点待核对',
			'common.problem.ambiguousStaff' => '跨谱表关系待核对',
			'common.problem.ambiguousVoice' => '跨声部关系待核对',
			'common.problem.tonality' => '请确认调性',
			'common.problem.unknownPitch' => '音高未知',
			'common.problem.complexAlter' => '重升降需校对',
			'common.problem.weak' => '符头可信度偏低',
			'common.problem.layoutInk' => '原谱附近没有足够空白',
			'common.problem.layoutSpace' => '邻近标注或保护区占用空间',
			'common.problem.layoutLimit' => '页面边界或偏移限制内无解',
			'common.digit.aboveOne' => '上1点',
			'common.digit.aboveMany' => ({required Object n}) => '上${n}点',
			'common.digit.belowOne' => '下1点',
			'common.digit.belowMany' => ({required Object n}) => '下${n}点',
			'editor.merge.title' => ({required Object page}) => '合并预览 · 第 ${page} 页',
			'editor.merge.summary' => ({required Object bound, required Object pending}) => '自动迁移 ${bound} 项　待确认 ${pending} 项',
			'editor.merge.notice' => '确认后切换识别批次。待确认项可在编辑面板找回或改绑。',
			'editor.merge.row' => ({required Object staff, required Object measure, required Object pitch}) => '谱表 ${staff} · 小节 ${measure} · ${pitch}',
			'editor.merge.pendingPitch' => '待校对',
			'editor.merge.confirm' => '确认合并',
			'editor.merge.failed' => ({required Object error}) => '未合并 · ${error}',
			'editor.pending.section' => ({required Object count}) => '待确认修改 · ${count}',
			'editor.pending.item' => ({required Object page, required Object pitch, required Object reason}) => '第 ${page} 页 · ${pitch} · ${reason}',
			'editor.pending.defaultReason' => '待核对',
			'editor.pending.original' => ({required Object x, required Object y}) => '原位置 (${x}, ${y})',
			'editor.pending.goToPage' => '前往原页',
			'editor.pending.recover' => '独立找回',
			'editor.pending.rebind' => '改绑所选',
			'editor.pending.discard' => '放弃',
			'editor.pending.discardTitle' => '放弃这项修改？',
			'editor.pending.confirmDiscard' => '确认放弃',
			'editor.reason.noteGone' => '符头消失或谱表、小节已变',
			'editor.reason.neighbor' => '近邻歧义',
			'editor.reason.musicChanged' => '音高或声部改变',
			'editor.reason.chordChanged' => '和弦拆分或合并',
			'editor.panel.title' => ({required Object count}) => '编辑 · 已选 ${count}',
			'editor.panel.undo' => '撤销',
			'editor.panel.redo' => '重做',
			'editor.panel.finish' => '结束编辑',
			'editor.panel.checkFailed' => '冲突检查未完成，请重新打开编辑器',
			'editor.panel.warnings' => ({required Object count}) => '${count} 处可能重叠或越界，已保留位置',
			'editor.panel.addMissing' => '补漏',
			'editor.panel.cancelAdd' => '取消补漏',
			'editor.panel.snap' => '吸附',
			'editor.panel.addHint' => '点击遗漏的符头并输入实际音高。',
			'editor.panel.selectHint' => '拖动简谱可自由移动；拖动空白处框选，Ctrl 加选。按住空格拖动平移。',
			'editor.panel.outOfRange' => '数值超出可用范围',
			'editor.panel.state.locked' => '已锁定',
			'editor.panel.state.manual' => '人工定位',
			'editor.panel.state.overridden' => '人工覆盖',
			'editor.panel.state.auto' => '自动标注',
			'editor.panel.status' => ({required Object page, required Object state}) => '第 ${page} 页 · ${state}',
			'editor.panel.selection' => ({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}   ·   谱表 ${staff} / 小节 ${bar}',
			'editor.panel.digit.up' => ({required Object symbol, required Object count}) => '${symbol} · 上${count}点',
			'editor.panel.digit.down' => ({required Object symbol, required Object count}) => '${symbol} · 下${count}点',
			'editor.panel.mismatch' => '锁定内容与当前音乐结果不同',
			'editor.panel.unlock' => '解锁',
			'editor.panel.lock' => '锁定',
			'editor.panel.autoPosition' => '自动位置',
			'editor.panel.selectGroup' => '选择整组',
			'editor.panel.number' => '数字',
			'editor.panel.dots' => '八度点',
			'editor.panel.dotNone' => '无点',
			'editor.panel.dotUp' => ({required Object count}) => '上 ${count} 点',
			'editor.panel.dotDown' => ({required Object count}) => '下 ${count} 点',
			'editor.panel.hand' => '演奏手',
			'editor.panel.handLeft' => '左手',
			'editor.panel.handRight' => '右手',
			'editor.panel.restoreDigit' => '恢复唱名',
			'editor.panel.octaveUp' => '升八度',
			'editor.panel.octaveDown' => '降八度',
			'editor.panel.positionGroup' => '位置与分组',
			'editor.panel.alignY' => '水平对齐',
			'editor.panel.alignX' => '垂直对齐',
			'editor.panel.spaceX' => '横向等距',
			'editor.panel.spaceY' => '纵向等距',
			'editor.panel.merge' => '合并组',
			'editor.panel.split' => '拆分组',
			'editor.style.scope' => '样式范围',
			'editor.style.scopeName.defaults' => '默认',
			'editor.style.scopeName.project' => '工程',
			'editor.style.scopeName.page' => '页面',
			'editor.style.scopeName.staff' => '谱表',
			'editor.style.scopeName.measure' => '小节',
			'editor.style.scopeName.group' => '标注组',
			'editor.style.scopeName.note' => '单个标注',
			'editor.style.regular' => '常规',
			'editor.style.bold' => '加粗',
			'editor.style.opacity' => '透明度',
			'editor.style.opacityTitle' => '不透明度',
			'editor.style.gap' => '组内间距',
			'editor.style.fontSize' => '字号',
			'editor.style.inherit' => '恢复继承',
			'editor.style.field.color' => '颜色',
			'editor.style.field.size' => '字号',
			'editor.style.field.font' => '字体',
			'editor.style.field.bold' => '粗细',
			'editor.style.field.opacity' => '透明度',
			'editor.style.field.gap' => '组内间距',
			'editor.style.field.all' => '全部样式',
			'editor.style.presetName' => '预设名称',
			'editor.style.savePreset' => '保存预设',
			'editor.style.applyPreset' => '套用预设',
			'editor.layout.title' => '智能排版',
			'editor.layout.scope' => '排版范围',
			'editor.layout.scopeName.group' => '所选组',
			'editor.layout.scopeName.measure' => '所在小节',
			'editor.layout.scopeName.page' => '当前页',
			'editor.layout.scopeName.book' => '全谱',
			'editor.layout.preference' => '位置偏好',
			'editor.layout.placement.smart' => '统一下方，八向避让',
			'editor.layout.placement.below' => '下方优先',
			'editor.layout.placement.above' => '上方优先',
			'editor.layout.placement.inside' => '内侧',
			'editor.layout.placement.outside' => '外侧',
			'editor.layout.placement.aligned' => '统一基线',
			'editor.layout.placement.close' => '紧贴音符',
			'editor.layout.target' => '目标字号',
			'editor.layout.minimum' => '最小字号',
			'editor.layout.gap' => '安全距离',
			'editor.layout.offset' => '最大水平偏移',
			'editor.layout.minimumHint' => '4–20',
			'editor.layout.gapHint' => '0–6',
			'editor.layout.offsetHint' => '0–12',
			'editor.layout.allowShrink' => '允许缩小',
			'editor.layout.allowFlip' => '允许换边',
			'editor.layout.hint' => '智能排版先对齐每个谱表下方的数字，放不下时再向八个方向找空白。目标字号留空时跟随谱线间距。锁定和人工定位的标注保留原位。',
			'editor.layout.conflict.layoutInk' => '原谱附近没有足够空白',
			'editor.layout.conflict.layoutSpace' => '邻近标注或保护区占用空间',
			'editor.layout.conflict.layoutLimit' => '页面边界或偏移限制内无解',
			'editor.layout.invalidOptions' => '请检查字号下限、安全距离及水平偏移',
			'editor.layout.prepare' => '准备排版…',
			'editor.layout.progress' => ({required Object done, required Object total}) => '正在排版  ${done} / ${total}',
			'editor.layout.apply' => '应用排版',
			'editor.layout.unsaved' => ({required Object error}) => '未保存 · ${error}',
			'editor.layout.done' => ({required Object pages, required Object placed, required Object conflicts, required Object protected}) => '已排版 ${pages} 页  ·  放置 ${placed}  ·  冲突 ${conflicts}  ·  保护 ${protected}',
			'editor.layout.loadFailed' => ({required Object error}) => '无法读取排版参数 · ${error}',
			'leftbar.navigation' => '导航',
			'leftbar.home' => '首页',
			'leftbar.open' => '打开乐谱',
			'leftbar.current' => '当前乐谱',
			'leftbar.collapse' => '收起侧边栏',
			'leftbar.expand' => '展开侧边栏',
			'leftbar.appearance' => '外观',
			'library.heroTitle' => '打开一份乐谱',
			'library.heroBody' => '支持 PDF、.duoscore 工程和 .bak 备份。修改自动保存到本机。',
			'library.importing' => '正在导入…',
			'library.openAction' => '打开 PDF 或工程',
			'library.recentTitle' => '最近打开',
			'library.recentError' => '无法读取本机工作区，请检查数据库版本和权限。',
			'library.recentEmpty' => '暂无最近打开的乐谱',
			'library.localCopy' => ({required Object id}) => '本机副本  ·  ${id}',
			'library.eyebrow' => '本地离线乐谱工作台',
			'library.recentSubtitle' => '从这里继续最近的乐谱',
			'library.recentEmptyHint' => '打开 PDF 或工程后，会显示在这里，方便下次继续。',
			'library.privacyNote' => '乐谱与修改只保存在本机 · 支持离线使用',
			'logs.title' => 'DuoScore 运行日志',
			'logs.short' => '运行日志',
			'music.loadFailed' => ({required Object error}) => '读取失败 · ${error}',
			'music.noteCount' => ({required Object count}) => '${count} 个符头',
			'music.issuesOnly' => ({required Object count}) => '仅疑点 · ${count}',
			'music.noReviewItems' => '本页没有待校对项',
			'music.noHeadsDetected' => '本页未检出符头',
			'music.staffBarSummary' => ({required Object staff, required Object bar}) => '谱表 ${staff}   ·   小节 ${bar}',
			'music.pending' => '待确认',
			'music.positionSummary' => ({required Object staff, required Object bar, required Object voice}) => '谱表 ${staff}    /    第 ${bar} 小节    /    声部 ${voice}',
			'music.pitchComparison' => ({required Object recognized, required Object actual}) => '识别 ${recognized}    →    实际 ${actual}',
			'music.clefAndFifths' => ({required Object clef, required Object fifths}) => '谱号 ${clef}    ·    调号升降数 ${fifths}',
			'music.basisManual' => '依据    人工修正',
			'music.basisConflict' => '依据    谱号证据有冲突，请核对原谱',
			'music.basisDefault' => '依据    识别结果与谱表位置',
			'music.adjustAction' => '调整唱名或音高',
			'music.removeEdit' => ({required Object kind}) => '移除${kind}修正',
			'music.removeEditFrom' => ({required Object kind, required Object start}) => '移除${kind}修正 · ${start} 小节起',
			'music.updatedNotes' => ({required Object count}) => '已更新 ${count} 个音符',
			'music.saveFailed' => ({required Object error}) => '保存失败 · ${error}',
			'music.kindNaming' => '唱名区间',
			'music.kindClef' => '谱号',
			'music.kindKey' => '调号',
			'music.kindPitch' => '实际音高',
			'music.modeFixed' => '固定调',
			'music.modeMovable' => '首调',
			'music.modeCustom' => '自定义调',
			'music.editField' => '修改内容',
			'music.namingMode' => '唱名方式',
			'music.referencePitchHint' => '参考音 1，例如 G4 或 Bb3',
			'music.unknownKeyHint' => '调号未知，先修正调号或使用自定义调。',
			'music.confirmTonic' => '确认参考音',
			'music.majorKey' => ({required Object tonic}) => '${tonic} · 大调',
			'music.relativeMinor' => ({required Object tonic}) => '${tonic} · 关系小调',
			'music.startBar' => '起始小节',
			'music.endBar' => '结束小节（含）',
			'music.namingScopeHint' => '应用于本页各谱表。结束留空时持续到下一设置或本页末。',
			'music.trebleClef' => '高音谱号',
			'music.bassClef' => '低音谱号',
			'music.fifthsLabel' => '调号升降数',
			'music.noAccidentals' => '无升降号',
			'music.oneSharp' => '1 个升号',
			'music.sharpCount' => ({required Object count}) => '${count} 个升号',
			'music.oneFlat' => '1 个降号',
			'music.flatCount' => ({required Object count}) => '${count} 个降号',
			'music.clefKeyScopeHint' => '从该位置开始，持续到本谱表下一个同类事件或谱表末。',
			'music.pitchHint' => '实际音高，例如 F#4',
			'music.invalidMeasureRange' => '请检查起止小节',
			'music.invalidPitch' => '请填写音名及八度，例如 G4、Bb3 或 F#4',
			'music.applyAction' => '应用修改',
			'project.menuTooltip' => '保存工程与导出 PDF',
			'project.saveProject' => '保存工程',
			'project.saveProjectAs' => '工程另存为…',
			'project.exportPdf' => '导出 PDF…',
			'project.saved' => ({required Object revision, required Object file}) => '修订 ${revision} 已写入工程文件 · ${file}',
			'project.exported' => ({required Object pages, required Object file}) => '已导出 ${pages} 页 · ${file}',
			'project.exportFileName' => ({required Object name}) => '${name}-简谱',
			'project.writeFailed' => '写入失败，请检查文件是否被占用、目录权限和可用磁盘空间。',
			'project.preflightTitle' => ({required Object pages}) => '导出前检查 · ${pages} 页需留意',
			'project.preflightBody' => '将保留全部原页，仅导出当前可见的标注。未识别页保留原谱。',
			'project.backToEdit' => '返回处理',
			'project.continueCurrent' => '按当前内容继续',
			'project.previewTitle' => ({required Object revision, required Object count}) => '导出预览　修订 ${revision} · ${count} 个标注',
			'project.previousPage' => '上一页',
			'project.nextPage' => '下一页',
			'project.exportPdfAction' => '导出 PDF',
			'reader.recent' => '最近打开',
			'reader.thumbnails' => '页面缩略图',
			'reader.pageCount' => ({required Object count}) => '页面  ·  ${count}',
			'reader.zoomOut' => '缩小',
			'reader.zoomLevel' => '缩放比例',
			'reader.zoomIn' => '放大',
			'reader.fitPage' => '适页',
			'reader.fitWidth' => '适宽',
			'reader.debugLocator' => '调试定位点 (F8)',
			'reader.editAnnotations' => '编辑标注',
			'reader.recognize' => '识别乐谱',
			'reader.recognizing' => '识别中',
			'reader.recognizingPercent' => ({required Object percent}) => '识别中 ${percent}%',
			'reader.openFile' => '打开 PDF 或工程',
			'reader.notSaved' => ({required Object e}) => '未提交 · ${e}',
			'reader.paletteFailed' => ({required Object e}) => '保存配色失败 · ${e}',
			'reader.addNoteTitle' => '补漏 · 实际音高',
			'reader.addNoteHint' => '例如 G4、Bb3 或 F#4',
			'reader.previousPage' => '上一页',
			'reader.nextPage' => '下一页',
			'reader.locatorHint' => '定位模式 · 点击查看坐标',
			'reader.locatorPoint' => ({required Object x, required Object y}) => '${x}, ${y} pt',
			'reader.navigationHint' => 'Ctrl + 滚轮缩放    ·    拖动简谱移动    ·    拖动空白平移    ·    ← → 翻页',
			'reader.revisionTooltip' => ({required Object id, required Object rev}) => '工作区 ${id} · 修订 ${rev}',
			'reader.archived' => '已写入工程文件',
			'reader.unarchived' => '已在本机保存 · 未归档',
			'reader.stateUnavailable' => '本机状态不可用',
			'reader.reading' => '正在读取…',
			'reader.renderFailed' => '渲染失败，点击重试',
			'reader.errors.fileRead' => '无法读写文件，请检查权限和磁盘空间。',
			'reader.errors.openWorkspace' => '无法打开工作区，请检查文件格式、存储空间或应用版本。',
			'reader.annotations.paletteStaff' => '谱表配色',
			'reader.annotations.paletteHand' => '演奏手配色',
			'reader.annotations.paletteMono' => '单色',
			'reader.annotations.paletteTooltip' => '标注配色',
			'reader.annotations.allIssuesTitle' => '全谱疑点',
			'reader.annotations.onlyConflicts' => ({required Object count}) => '只看排版冲突 · ${count}',
			'reader.annotations.issueLocation' => ({required Object page, required Object uid}) => '第 ${page} 页 · 符头 ${uid}',
			'reader.annotations.holdCompare' => '按住对照原谱 (V)',
			'reader.annotations.original' => '原谱',
			'reader.annotations.layout' => '排版',
			'reader.annotations.previousIssue' => '上一处疑点 (Shift+F3)',
			'reader.annotations.nextIssue' => '下一处疑点 (F3)',
			'reader.annotations.issueCounter' => ({required Object current, required Object total}) => '疑点 ${current}/${total}',
			'reader.annotations.issueCount' => ({required Object total}) => '疑点 ${total}',
			'reader.annotations.adjustLayout' => '调整排版',
			'reader.annotations.reviewSelected' => '校对所选',
			'reader.annotations.loadFailed' => '标注读取失败，请重新打开',
			'reader.annotations.comparing' => '原谱对照中',
			'reader.annotations.issueStatus' => ({required Object page, required Object label}) => '第 ${page} 页 · ${label}',
			'reader.annotations.rowStatus' => ({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}    谱表 ${staff} · 小节 ${bar}',
			'reader.annotations.recognizeHint' => '识别乐谱后显示简谱',
			'reader.annotations.pageMarks' => ({required Object visible, required Object total}) => '本页 ${visible} / ${total} 个标注',
			'reader.annotations.pageMarksConflicts' => ({required Object visible, required Object total, required Object conflicts}) => '本页 ${visible} / ${total} 个标注 · 冲突 ${conflicts}',
			'reader.annotations.staff' => '谱表',
			'reader.annotations.voice' => '声部',
			'reader.annotations.filterStaff' => '筛选谱表',
			'reader.annotations.filterVoice' => '筛选声部',
			'reader.annotations.allStaff' => '全部谱表',
			'reader.annotations.allVoice' => '全部声部',
			'reader.annotations.staffValue' => ({required Object value}) => '谱表 ${value}',
			'reader.annotations.voiceValue' => ({required Object value}) => '声部 ${value}',
			'recognition.labelInherit' => '跟随工程',
			'recognition.labelManual' => '手动指定',
			'recognition.labelRanked' => '多模板评分',
			'recognition.labelFontHint' => '字体线索与评分一致',
			'recognition.labelTie' => '得分接近',
			'recognition.labelWeak' => '质量证据不足',
			'recognition.labelPartial' => '部分模板不可用',
			'recognition.labelNoMusic' => '页面无谱',
			'recognition.labelNoValidTemplate' => '没有可用模板',
			'recognition.title' => '识别乐谱',
			'recognition.bundledTooltip' => '随应用提供 Audiveris、JDK 和 Python，无需配置',
			'recognition.bundledBadge' => '内置引擎',
			'recognition.engineSettingsTooltip' => '引擎设置',
			'recognition.collapseTooltip' => '收起识别面板',
			'recognition.configReadFailed' => '本机识别配置读取失败。',
			'recognition.configureAudiveris' => '配置 Audiveris 和 JDK',
			'recognition.scopeLabel' => '识别范围',
			'recognition.scopeCurrent' => ({required Object page}) => '当前页  ·  ${page}',
			'recognition.scopeAll' => ({required Object total}) => '全部 ${total} 页',
			'recognition.scopeRange' => '指定页码',
			'recognition.pageRangeLabel' => '页码，例如 1,3-5',
			'recognition.templateLabel' => '工程模板',
			'recognition.pageOverrideLabel' => ({required Object page}) => '第 ${page} 页覆盖',
			'recognition.paramsTitle' => ({required Object dpi}) => '识别参数   ·   ${dpi} DPI',
			'recognition.resolutionLabel' => '分辨率',
			'recognition.dpiValue' => ({required Object dpi}) => '${dpi} DPI',
			'recognition.earlyThresholdLabel' => '提前结束阈值',
			'recognition.timeoutLabel' => '单模板超时',
			'recognition.timeoutSeconds' => ({required Object seconds}) => '${seconds} 秒',
			'recognition.start' => '开始识别',
			'recognition.cancelTask' => '取消任务',
			'recognition.otherWorkspaceBusy' => '其他工作区正在识别，请稍候。',
			'recognition.retryFailed' => ({required Object count}) => '仅重试失败页（${count}）',
			'recognition.resumeInterrupted' => '恢复中断任务',
			'recognition.pageResults' => '逐页结果',
			'recognition.headCount' => ({required Object count}) => '${count} 个符头',
			'recognition.resultsHint' => '结果按页保存。识别时可继续翻页、缩放或收起面板。',
			'recognition.stageEngine' => '检查引擎',
			'recognition.stagePrepare' => '准备页面',
			'recognition.stageSubmit' => '提交识别结果',
			'recognition.stageRender' => '渲染页面',
			'recognition.invalidPageRange' => '请输入有效页码，例如 1,3-5',
			'recognition.listSeparator' => '、',
			'recognition.fontHints' => ({required Object hints}) => '字体线索  ${hints}',
			'recognition.diagnosticSummary' => ({required Object count, required Object seconds}) => '${count} 个符头  ·  ${seconds} s',
			'recognition.cached' => '缓存',
			'recognition.effectiveTemplate' => ({required Object name}) => '生效模板 ${name}',
			'recognition.insufficientEvidence' => '证据不足',
			'recognition.partGrade' => '可信度',
			'recognition.partGrid' => '谱线位置',
			'recognition.partLink' => '符干关联',
			'recognition.partRhythm' => '节奏',
			'recognition.partDuplicate' => '重复',
			'recognition.partOrphan' => '孤立',
			'recognition.partGap' => '缺失',
			'recognition.keepOldBatch' => '当前仍保留旧批次。确认后切换到新结果。',
			'recognition.adoptNewBatch' => '采用新批次',
			'recognition.inspectHint' => '紫框标出谱号。点击符头框查看来源与 ID。',
			'recognition.pathDialogTitle' => '本机识别引擎',
			'recognition.pathDialogInstructions' => '选择含 app 文件夹的 Audiveris 目录、含 bin 文件夹的 JDK 目录，以及已安装 PyMuPDF 的 Python。',
			'recognition.audiverisDir' => 'Audiveris 目录',
			'recognition.jdkDir' => 'JDK 目录',
			'recognition.pythonExe' => 'Python 可执行文件',
			'recognition.chooseField' => ({required Object label}) => '选择${label}',
			'recognition.saveSettings' => '保存设置',
			'recognition.saveFailed' => ({required Object error}) => '保存失败 ${error}',
			'recognition.reviewInRightbar' => '在阅读器右侧“简谱修改”栏的“音高校对”页签中查看与修改；打开本面板或按 F8 后点击符头框也可直接定位到该符头。',
			'recognition.descLine1' => ({required Object pitch, required Object template, required Object grade}) => '${pitch}   ·   ${template}   ·   可信度 ${grade}',
			'recognition.descSystem' => ({required Object system, required Object staff, required Object measure}) => '系统 ${system}   谱表 ${staff}   小节 ${measure}',
			'recognition.descVoicing' => ({required Object chord, required Object voice}) => '和弦 ${chord}   声部 ${voice}',
			'recognition.descClefs' => ({required Object visualClef, required Object pdfClef}) => '图像谱号 ${visualClef}   PDF 谱号 ${pdfClef}',
			'recognition.descEngineClef' => ({required Object clef, required Object fifths}) => '引擎谱号 ${clef}   调号升降数 ${fifths}',
			'recognition.descAccidental' => ({required Object accidental, required Object octaveShift}) => '临时记号 ${accidental}   八度线索 ${octaveShift}',
			'recognition.descBox' => ({required Object box}) => '符头框 ${box} pt',
			'recognition.descBatch' => ({required Object id, required Object batch}) => 'Audiveris #${id}   批次 ${batch}',
			'recognition.status.queued' => '排队中',
			'recognition.status.running' => '识别中',
			'recognition.status.ok' => '已完成',
			'recognition.status.blank' => '无谱',
			'recognition.status.review' => '待校对',
			'recognition.status.failed' => '失败',
			'recognition.status.interrupted' => '已中断',
			'recognition.status.cancelled' => '已取消',
			'rightbar.title' => '简谱修改',
			'rightbar.tabNotation' => '简谱',
			'rightbar.tabReview' => '音高校对',
			'rightbar.detailsTitle' => '符头详情',
			'rightbar.widenHint' => '请先加宽窗口，再打开音高校对。',
			'rightbar.collapse' => '收起简谱栏',
			'rightbar.show' => '展开简谱栏',
			'rightbar.more' => '更多编辑…',
			'rightbar.number' => '数字',
			'rightbar.alter' => '升降号',
			'rightbar.dots' => '八度点',
			'rightbar.flat' => '降号',
			'rightbar.natural' => '还原号',
			'rightbar.sharp' => '升号',
			'rightbar.dotAdd' => '增加八度点',
			'rightbar.dotRemove' => '减少八度点',
			'rightbar.dotNone' => '无点',
			'rightbar.restore' => '恢复唱名',
			'rightbar.locked' => '已锁定',
			'rightbar.lockedHint' => '解锁后可修改简谱',
			'rightbar.emptyTitle' => '未选中标注',
			'rightbar.emptyHint' => '拖动简谱数字可自由调整位置；点选数字或符头，即可在这里修改。',
			'rightbar.selected' => ({required Object count}) => '已选 ${count} 项',
			'rightbar.pitch' => '实际音高',
			'rightbar.staff' => ({required Object staff}) => '谱表 ${staff}',
			'rightbar.bar' => ({required Object bar}) => '小节 ${bar}',
			'rightbar.unlock' => '解锁',
			'rightbar.dotAddShort' => '加点',
			'rightbar.dotRemoveShort' => '减点',
			'settings.title' => '外观与语言',
			'settings.subtitle' => '更改立即生效并保存在本机。',
			'settings.theme' => '主题',
			'settings.themeSystem' => '跟随系统',
			'settings.themeLight' => '浅色',
			'settings.themeDark' => '深色',
			'settings.language' => '语言',
			'settings.languageZh' => '简体中文',
			'settings.languageEn' => 'English',
			'settings.openSettings' => '外观与语言',
			'settings.localHint' => '偏好仅保存在本机',
			_ => null,
		};
	}
}
