///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsEn with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key);

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$app$en app = _Translations$app$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$editor$en editor = _Translations$editor$en._(_root);
	@override late final _Translations$leftbar$en leftbar = _Translations$leftbar$en._(_root);
	@override late final _Translations$library$en library = _Translations$library$en._(_root);
	@override late final _Translations$logs$en logs = _Translations$logs$en._(_root);
	@override late final _Translations$music$en music = _Translations$music$en._(_root);
	@override late final _Translations$project$en project = _Translations$project$en._(_root);
	@override late final _Translations$reader$en reader = _Translations$reader$en._(_root);
	@override late final _Translations$recognition$en recognition = _Translations$recognition$en._(_root);
	@override late final _Translations$rightbar$en rightbar = _Translations$rightbar$en._(_root);
	@override late final _Translations$settings$en settings = _Translations$settings$en._(_root);
}

// Path: app
class _Translations$app$en implements Translations$app$zh {
	_Translations$app$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get resizeWindow => 'Enlarge the window';
	@override String get unarchivedTitle => 'Unarchived local changes found';
	@override String unarchivedBody({required Object name, required Object localRevision, required Object archiveRevision}) => '${name} has local revision ${localRevision}, while the project file is at revision ${archiveRevision}. Opening a copy keeps both versions.';
	@override String get keepLocal => 'Keep local version';
	@override String get openCopy => 'Open project copy';
	@override String get pickerFailed => 'Could not open the file picker.';
	@override String get closeErrorTip => 'Dismiss message';
	@override String get startupFailed => 'Startup failed. Check the workspace version, local storage permissions, and the PDFium installation.';
	@override late final _Translations$app$filePicker$en filePicker = _Translations$app$filePicker$en._(_root);
	@override late final _Translations$app$errors$en errors = _Translations$app$errors$en._(_root);
}

// Path: common
class _Translations$common$en implements Translations$common$zh {
	_Translations$common$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Cancel';
	@override String get close => 'Close';
	@override String get back => 'Back';
	@override String get done => 'Done';
	@override String get delete => 'Delete';
	@override String get auto => 'Auto';
	@override String get unknown => 'Unknown';
	@override String get no => 'No';
	@override String get ok => 'OK';
	@override String get open => 'Open';
	@override String get none => 'None';
	@override String pageN({required Object page}) => 'Page ${page}';
	@override late final _Translations$common$problem$en problem = _Translations$common$problem$en._(_root);
	@override late final _Translations$common$digit$en digit = _Translations$common$digit$en._(_root);
}

// Path: editor
class _Translations$editor$en implements Translations$editor$zh {
	_Translations$editor$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$editor$merge$en merge = _Translations$editor$merge$en._(_root);
	@override late final _Translations$editor$pending$en pending = _Translations$editor$pending$en._(_root);
	@override late final _Translations$editor$reason$en reason = _Translations$editor$reason$en._(_root);
	@override late final _Translations$editor$panel$en panel = _Translations$editor$panel$en._(_root);
	@override late final _Translations$editor$style$en style = _Translations$editor$style$en._(_root);
	@override late final _Translations$editor$layout$en layout = _Translations$editor$layout$en._(_root);
}

// Path: leftbar
class _Translations$leftbar$en implements Translations$leftbar$zh {
	_Translations$leftbar$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get navigation => 'Navigation';
	@override String get home => 'Home';
	@override String get open => 'Open file';
	@override String get current => 'Current score';
	@override String get collapse => 'Collapse sidebar';
	@override String get expand => 'Expand sidebar';
	@override String get appearance => 'Appearance';
}

// Path: library
class _Translations$library$en implements Translations$library$zh {
	_Translations$library$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get heroTitle => 'Open a score';
	@override String get heroBody => 'Supports PDF, .duoscore projects, and .bak backups. Changes are saved locally as you work.';
	@override String get importing => 'Importing…';
	@override String get openAction => 'Open PDF or project';
	@override String get recentTitle => 'Recently opened';
	@override String get recentError => 'Cannot read local workspaces. Check the database version and permissions.';
	@override String get recentEmpty => 'No recently opened scores';
	@override String localCopy({required Object id}) => 'Local copy  ·  ${id}';
	@override String get eyebrow => 'Local offline sheet music studio';
	@override String get recentSubtitle => 'Pick up where you left off';
	@override String get recentEmptyHint => 'Scores you open will appear here so you can continue next time.';
	@override String get privacyNote => 'Scores and edits stay on this device · Works offline';
}

// Path: logs
class _Translations$logs$en implements Translations$logs$zh {
	_Translations$logs$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'DuoScore Logs';
	@override String get short => 'Logs';
}

// Path: music
class _Translations$music$en implements Translations$music$zh {
	_Translations$music$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String loadFailed({required Object error}) => 'Load failed · ${error}';
	@override String noteCount({required Object count}) => '${count} noteheads';
	@override String issuesOnly({required Object count}) => 'Issues only · ${count}';
	@override String get noReviewItems => 'No items to review on this page';
	@override String get noHeadsDetected => 'No noteheads detected on this page';
	@override String staffBarSummary({required Object staff, required Object bar}) => 'Staff ${staff}   ·   Measure ${bar}';
	@override String get pending => 'Unconfirmed';
	@override String positionSummary({required Object staff, required Object bar, required Object voice}) => 'Staff ${staff}    /    Measure ${bar}    /    Voice ${voice}';
	@override String pitchComparison({required Object recognized, required Object actual}) => 'Recognized ${recognized}    →    Sounding ${actual}';
	@override String clefAndFifths({required Object clef, required Object fifths}) => 'Clef ${clef}    ·    Key signature fifths ${fifths}';
	@override String get basisManual => 'Basis    Manual correction';
	@override String get basisConflict => 'Basis    Clef evidence conflicts; check the source score';
	@override String get basisDefault => 'Basis    Recognition result and staff position';
	@override String get adjustAction => 'Adjust solfège or pitch';
	@override String removeEdit({required Object kind}) => 'Remove ${kind} edit';
	@override String removeEditFrom({required Object kind, required Object start}) => 'Remove ${kind} edit · from measure ${start}';
	@override String updatedNotes({required Object count}) => 'Notes updated: ${count}';
	@override String saveFailed({required Object error}) => 'Save failed · ${error}';
	@override String get kindNaming => 'Solfège range';
	@override String get kindClef => 'Clef';
	@override String get kindKey => 'Key signature';
	@override String get kindPitch => 'Sounding pitch';
	@override String get modeFixed => 'Fixed-do';
	@override String get modeMovable => 'Movable-do';
	@override String get modeCustom => 'Custom';
	@override String get editField => 'What to change';
	@override String get namingMode => 'Solfège mode';
	@override String get referencePitchHint => 'Reference pitch 1, e.g. G4 or Bb3';
	@override String get unknownKeyHint => 'Key signature unknown. Fix the key signature first or choose Custom.';
	@override String get confirmTonic => 'Confirm reference pitch';
	@override String majorKey({required Object tonic}) => '${tonic} · major';
	@override String relativeMinor({required Object tonic}) => '${tonic} · relative minor';
	@override String get startBar => 'Start measure';
	@override String get endBar => 'End measure (inclusive)';
	@override String get namingScopeHint => 'Applies to every staff on this page. Leave the end empty to continue until the next setting or the end of the page.';
	@override String get trebleClef => 'Treble clef';
	@override String get bassClef => 'Bass clef';
	@override String get fifthsLabel => 'Key signature fifths';
	@override String get noAccidentals => 'No sharps or flats';
	@override String get oneSharp => '1 sharp';
	@override String sharpCount({required Object count}) => '${count} sharps';
	@override String get oneFlat => '1 flat';
	@override String flatCount({required Object count}) => '${count} flats';
	@override String get clefKeyScopeHint => 'Starts at this position and continues until the next event of the same kind on this staff or the end of the staff.';
	@override String get pitchHint => 'Sounding pitch, e.g. F#4';
	@override String get invalidMeasureRange => 'Check the start and end measures';
	@override String get invalidPitch => 'Enter a note name and octave, e.g. G4, Bb3, or F#4';
	@override String get applyAction => 'Apply changes';
}

// Path: project
class _Translations$project$en implements Translations$project$zh {
	_Translations$project$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get menuTooltip => 'Save project and export PDF';
	@override String get saveProject => 'Save project';
	@override String get saveProjectAs => 'Save project as…';
	@override String get exportPdf => 'Export PDF…';
	@override String saved({required Object revision, required Object file}) => 'Revision ${revision} written to project file · ${file}';
	@override String exported({required Object pages, required Object file}) => 'Exported ${pages} pages · ${file}';
	@override String exportFileName({required Object name}) => '${name}-numbered';
	@override String get writeFailed => 'Write failed. Check whether the file is in use, the folder permissions, and available disk space.';
	@override String preflightTitle({required Object pages}) => 'Pre-export check · ${pages} pages need attention';
	@override String get preflightBody => 'All original pages are kept; only currently visible annotations are exported. Unrecognized pages keep their original score.';
	@override String get backToEdit => 'Back to edit';
	@override String get continueCurrent => 'Continue with current content';
	@override String previewTitle({required Object revision, required Object count}) => 'Export preview　Revision ${revision} · ${count} annotations';
	@override String get previousPage => 'Previous page';
	@override String get nextPage => 'Next page';
	@override String get exportPdfAction => 'Export PDF';
}

// Path: reader
class _Translations$reader$en implements Translations$reader$zh {
	_Translations$reader$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get recent => 'Recently opened';
	@override String get thumbnails => 'Page thumbnails';
	@override String pageCount({required Object count}) => 'Pages  ·  ${count}';
	@override String get zoomOut => 'Zoom out';
	@override String get zoomLevel => 'Zoom level';
	@override String get zoomIn => 'Zoom in';
	@override String get fitPage => 'Fit page';
	@override String get fitWidth => 'Fit width';
	@override String get debugLocator => 'Debug locator (F8)';
	@override String get editAnnotations => 'Edit annotations';
	@override String get recognize => 'Recognize score';
	@override String get recognizing => 'Recognizing…';
	@override String recognizingPercent({required Object percent}) => 'Recognizing ${percent}%';
	@override String get openFile => 'Open PDF or project';
	@override String notSaved({required Object e}) => 'Not saved · ${e}';
	@override String paletteFailed({required Object e}) => 'Failed to save colors · ${e}';
	@override String get addNoteTitle => 'Add missing note · Actual pitch';
	@override String get addNoteHint => 'e.g. G4, Bb3, or F#4';
	@override String get previousPage => 'Previous page';
	@override String get nextPage => 'Next page';
	@override String get locatorHint => 'Locator mode · Click to inspect coordinates';
	@override String locatorPoint({required Object x, required Object y}) => '${x}, ${y} pt';
	@override String get navigationHint => 'Ctrl + scroll to zoom    ·    Drag a digit to move it    ·    Drag empty space to pan    ·    ← → to turn pages';
	@override String revisionTooltip({required Object id, required Object rev}) => 'Workspace ${id} · Revision ${rev}';
	@override String get archived => 'Saved to project file';
	@override String get unarchived => 'Saved locally · Not archived';
	@override String get stateUnavailable => 'Local status unavailable';
	@override String get reading => 'Reading…';
	@override String get renderFailed => 'Rendering failed. Click to retry';
	@override late final _Translations$reader$errors$en errors = _Translations$reader$errors$en._(_root);
	@override late final _Translations$reader$annotations$en annotations = _Translations$reader$annotations$en._(_root);
}

// Path: recognition
class _Translations$recognition$en implements Translations$recognition$zh {
	_Translations$recognition$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get labelInherit => 'Follow project';
	@override String get labelManual => 'Manual override';
	@override String get labelRanked => 'Multi-template scoring';
	@override String get labelFontHint => 'Font hints match scoring';
	@override String get labelTie => 'Scores too close';
	@override String get labelWeak => 'Insufficient quality evidence';
	@override String get labelPartial => 'Some templates unavailable';
	@override String get labelNoMusic => 'No music on page';
	@override String get labelNoValidTemplate => 'No template available';
	@override String get title => 'Recognize score';
	@override String get bundledTooltip => 'Audiveris, JDK, and Python are bundled with the app; no setup needed';
	@override String get bundledBadge => 'Bundled engine';
	@override String get engineSettingsTooltip => 'Engine settings';
	@override String get collapseTooltip => 'Collapse recognition panel';
	@override String get configReadFailed => 'Failed to read local recognition configuration.';
	@override String get configureAudiveris => 'Configure Audiveris and JDK';
	@override String get scopeLabel => 'Recognition scope';
	@override String scopeCurrent({required Object page}) => 'Current page  ·  ${page}';
	@override String scopeAll({required Object total}) => 'All ${total} pages';
	@override String get scopeRange => 'Page range';
	@override String get pageRangeLabel => 'Pages, e.g. 1,3-5';
	@override String get templateLabel => 'Project template';
	@override String pageOverrideLabel({required Object page}) => 'Page ${page} override';
	@override String paramsTitle({required Object dpi}) => 'Recognition parameters   ·   ${dpi} DPI';
	@override String get resolutionLabel => 'Resolution';
	@override String dpiValue({required Object dpi}) => '${dpi} DPI';
	@override String get earlyThresholdLabel => 'Early-stop threshold';
	@override String get timeoutLabel => 'Per-template timeout';
	@override String timeoutSeconds({required Object seconds}) => '${seconds} s';
	@override String get start => 'Start recognition';
	@override String get cancelTask => 'Cancel task';
	@override String get otherWorkspaceBusy => 'Another workspace is being recognized. Please wait.';
	@override String retryFailed({required Object count}) => 'Retry failed pages only (${count})';
	@override String get resumeInterrupted => 'Resume interrupted task';
	@override String get pageResults => 'Per-page results';
	@override String headCount({required Object count}) => '${count} noteheads';
	@override String get resultsHint => 'Results are saved per page. You can keep turning pages, zooming, or collapsing the panel while recognition runs.';
	@override String get stageEngine => 'Checking engine';
	@override String get stagePrepare => 'Preparing page';
	@override String get stageSubmit => 'Submitting results';
	@override String get stageRender => 'Rendering page';
	@override String get invalidPageRange => 'Enter a valid page range, e.g. 1,3-5';
	@override String get listSeparator => ', ';
	@override String fontHints({required Object hints}) => 'Font hints  ${hints}';
	@override String diagnosticSummary({required Object count, required Object seconds}) => '${count} noteheads  ·  ${seconds} s';
	@override String get cached => 'Cached';
	@override String effectiveTemplate({required Object name}) => 'Effective template: ${name}';
	@override String get insufficientEvidence => 'Insufficient evidence';
	@override String get partGrade => 'Confidence';
	@override String get partGrid => 'Staff position';
	@override String get partLink => 'Stem link';
	@override String get partRhythm => 'Rhythm';
	@override String get partDuplicate => 'Duplicate';
	@override String get partOrphan => 'Orphan';
	@override String get partGap => 'Gap';
	@override String get keepOldBatch => 'The old batch is still active. Confirm to switch to the new result.';
	@override String get adoptNewBatch => 'Use new batch';
	@override String get inspectHint => 'Purple boxes mark clefs. Click a notehead box to view its source and ID.';
	@override String get pathDialogTitle => 'Local recognition engine';
	@override String get pathDialogInstructions => 'Choose the Audiveris folder containing app, the JDK folder containing bin, and the Python executable with PyMuPDF installed.';
	@override String get audiverisDir => 'Audiveris folder';
	@override String get jdkDir => 'JDK folder';
	@override String get pythonExe => 'Python executable';
	@override String chooseField({required Object label}) => 'Choose ${label}';
	@override String get saveSettings => 'Save settings';
	@override String saveFailed({required Object error}) => 'Save failed: ${error}';
	@override String get reviewInRightbar => 'Review and adjust pitches in the right bar\'s Pitch review tab. With this panel open or F8 pressed, click a notehead box to jump straight to that note.';
	@override String descLine1({required Object pitch, required Object template, required Object grade}) => '${pitch}   ·   ${template}   ·   Confidence ${grade}';
	@override String descSystem({required Object system, required Object staff, required Object measure}) => 'System ${system}   Staff ${staff}   Measure ${measure}';
	@override String descVoicing({required Object chord, required Object voice}) => 'Chord ${chord}   Voice ${voice}';
	@override String descClefs({required Object visualClef, required Object pdfClef}) => 'Visual clef ${visualClef}   PDF clef ${pdfClef}';
	@override String descEngineClef({required Object clef, required Object fifths}) => 'Engine clef ${clef}   Key signature fifths ${fifths}';
	@override String descAccidental({required Object accidental, required Object octaveShift}) => 'Accidental ${accidental}   Octave clue ${octaveShift}';
	@override String descBox({required Object box}) => 'Notehead box ${box} pt';
	@override String descBatch({required Object id, required Object batch}) => 'Audiveris #${id}   Batch ${batch}';
	@override late final _Translations$recognition$status$en status = _Translations$recognition$status$en._(_root);
}

// Path: rightbar
class _Translations$rightbar$en implements Translations$rightbar$zh {
	_Translations$rightbar$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Numbered notation';
	@override String get tabNotation => 'Notation';
	@override String get tabReview => 'Pitch review';
	@override String get detailsTitle => 'Notehead details';
	@override String get widenHint => 'Widen the window first to open pitch review.';
	@override String get collapse => 'Collapse notation panel';
	@override String get show => 'Show notation panel';
	@override String get more => 'More editing…';
	@override String get number => 'Number';
	@override String get alter => 'Accidental';
	@override String get dots => 'Octave dots';
	@override String get flat => 'Flat';
	@override String get natural => 'Natural';
	@override String get sharp => 'Sharp';
	@override String get dotAdd => 'Add octave dot';
	@override String get dotRemove => 'Remove octave dot';
	@override String get dotNone => 'No dots';
	@override String get restore => 'Restore solfège';
	@override String get locked => 'Locked';
	@override String get lockedHint => 'Unlock to edit the notation';
	@override String get emptyTitle => 'No annotation selected';
	@override String get emptyHint => 'Drag a digit to move it anywhere, or click a number or notehead to edit it here.';
	@override String selected({required Object count}) => '${count} selected';
	@override String get pitch => 'Actual pitch';
	@override String staff({required Object staff}) => 'Staff ${staff}';
	@override String bar({required Object bar}) => 'Bar ${bar}';
	@override String get unlock => 'Unlock';
	@override String get dotAddShort => 'Add';
	@override String get dotRemoveShort => 'Remove';
}

// Path: settings
class _Translations$settings$en implements Translations$settings$zh {
	_Translations$settings$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Appearance & Language';
	@override String get subtitle => 'Changes apply immediately and are saved on this device.';
	@override String get theme => 'Theme';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Light';
	@override String get themeDark => 'Dark';
	@override String get language => 'Language';
	@override String get languageZh => '简体中文';
	@override String get languageEn => 'English';
	@override String get openSettings => 'Appearance & language';
	@override String get localHint => 'Preferences stay on this device';
}

// Path: app.filePicker
class _Translations$app$filePicker$en implements Translations$app$filePicker$zh {
	_Translations$app$filePicker$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get pdfOrProject => 'PDF scores & DuoScore projects';
	@override String get project => 'DuoScore projects';
	@override String get pdfDocument => 'PDF document';
	@override String get pdf => 'PDF';
}

// Path: app.errors
class _Translations$app$errors$en implements Translations$app$errors$zh {
	_Translations$app$errors$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get missingWorkspace => 'Workspace configuration is missing';
	@override String duplicateFile({required Object ext}) => 'A file with that name already exists. Choose a filename ending in .${ext}.';
}

// Path: common.problem
class _Translations$common$problem$en implements Translations$common$problem$zh {
	_Translations$common$problem$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get clefConflict => 'Conflicting clef results';
	@override String get unknownClef => 'Unknown clef';
	@override String get geometry => 'Head position disagrees with pitch';
	@override String get offGrid => 'Head off the staff line/space grid';
	@override String get unknownVoice => 'Unknown voice';
	@override String get unknownStaff => 'Unknown staff';
	@override String get unknownMeasure => 'Unknown measure';
	@override String get accidental => 'Ambiguous accidental';
	@override String get shift => 'Unclear octave shift';
	@override String get tie => 'Check tie start';
	@override String get ambiguousStaff => 'Check cross-staff relation';
	@override String get ambiguousVoice => 'Check cross-voice relation';
	@override String get tonality => 'Confirm key/tonality';
	@override String get unknownPitch => 'Unknown pitch';
	@override String get complexAlter => 'Review double accidental';
	@override String get weak => 'Low head confidence';
	@override String get layoutInk => 'Not enough blank space near the original score';
	@override String get layoutSpace => 'Blocked by nearby annotations or protected areas';
	@override String get layoutLimit => 'No solution within page bounds or offset limits';
}

// Path: common.digit
class _Translations$common$digit$en implements Translations$common$digit$zh {
	_Translations$common$digit$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get aboveOne => '1 octave dot above';
	@override String aboveMany({required Object n}) => '${n} octave dots above';
	@override String get belowOne => '1 octave dot below';
	@override String belowMany({required Object n}) => '${n} octave dots below';
}

// Path: editor.merge
class _Translations$editor$merge$en implements Translations$editor$merge$zh {
	_Translations$editor$merge$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required Object page}) => 'Merge preview · Page ${page}';
	@override String summary({required Object bound, required Object pending}) => 'Auto-migrated: ${bound}  ·  Awaiting confirmation: ${pending}';
	@override String get notice => 'Confirming switches the recognition batch. Pending items can be recovered or rebound in the edit panel.';
	@override String row({required Object staff, required Object measure, required Object pitch}) => 'Staff ${staff} · Measure ${measure} · ${pitch}';
	@override String get pendingPitch => 'Needs review';
	@override String get confirm => 'Confirm merge';
	@override String failed({required Object error}) => 'Not merged · ${error}';
}

// Path: editor.pending
class _Translations$editor$pending$en implements Translations$editor$pending$zh {
	_Translations$editor$pending$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String section({required Object count}) => 'Pending changes · ${count}';
	@override String item({required Object page, required Object pitch, required Object reason}) => 'Page ${page} · ${pitch} · ${reason}';
	@override String get defaultReason => 'Needs checking';
	@override String original({required Object x, required Object y}) => 'Original position (${x}, ${y})';
	@override String get goToPage => 'Go to original page';
	@override String get recover => 'Recover separately';
	@override String get rebind => 'Rebind selection';
	@override String get discard => 'Discard';
	@override String get discardTitle => 'Discard this change?';
	@override String get confirmDiscard => 'Discard';
}

// Path: editor.reason
class _Translations$editor$reason$en implements Translations$editor$reason$zh {
	_Translations$editor$reason$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get noteGone => 'Notehead missing or staff/measure changed';
	@override String get neighbor => 'Ambiguous nearby match';
	@override String get musicChanged => 'Pitch or voice changed';
	@override String get chordChanged => 'Chord split or merged';
}

// Path: editor.panel
class _Translations$editor$panel$en implements Translations$editor$panel$zh {
	_Translations$editor$panel$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required Object count}) => 'Edit · ${count} selected';
	@override String get undo => 'Undo';
	@override String get redo => 'Redo';
	@override String get finish => 'Done editing';
	@override String get checkFailed => 'Conflict check did not finish. Reopen the editor.';
	@override String warnings({required Object count}) => 'Possible overlaps or out-of-bounds: ${count} (positions kept)';
	@override String get addMissing => 'Add missing';
	@override String get cancelAdd => 'Cancel adding';
	@override String get snap => 'Snap';
	@override String get addHint => 'Click a missing notehead and enter its actual pitch.';
	@override String get selectHint => 'Drag a digit to move it freely; drag on empty space to box-select, Ctrl adds to the selection. Hold Space and drag to pan.';
	@override String get outOfRange => 'Value is out of the allowed range';
	@override late final _Translations$editor$panel$state$en state = _Translations$editor$panel$state$en._(_root);
	@override String status({required Object page, required Object state}) => 'Page ${page} · ${state}';
	@override String selection({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}   ·   Staff ${staff} / Measure ${bar}';
	@override late final _Translations$editor$panel$digit$en digit = _Translations$editor$panel$digit$en._(_root);
	@override String get mismatch => 'Locked content differs from the current music result';
	@override String get unlock => 'Unlock';
	@override String get lock => 'Lock';
	@override String get autoPosition => 'Auto position';
	@override String get selectGroup => 'Select whole group';
	@override String get number => 'Number';
	@override String get dots => 'Octave dots';
	@override String get dotNone => 'No dots';
	@override String dotUp({required Object count}) => 'Dots up: ${count}';
	@override String dotDown({required Object count}) => 'Dots down: ${count}';
	@override String get hand => 'Hand';
	@override String get handLeft => 'Left hand';
	@override String get handRight => 'Right hand';
	@override String get restoreDigit => 'Restore solfège';
	@override String get octaveUp => 'Octave up';
	@override String get octaveDown => 'Octave down';
	@override String get positionGroup => 'Position & grouping';
	@override String get alignY => 'Align horizontally';
	@override String get alignX => 'Align vertically';
	@override String get spaceX => 'Distribute horizontally';
	@override String get spaceY => 'Distribute vertically';
	@override String get merge => 'Merge groups';
	@override String get split => 'Split groups';
}

// Path: editor.style
class _Translations$editor$style$en implements Translations$editor$style$zh {
	_Translations$editor$style$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get scope => 'Style scope';
	@override late final _Translations$editor$style$scopeName$en scopeName = _Translations$editor$style$scopeName$en._(_root);
	@override String get regular => 'Regular';
	@override String get bold => 'Bold';
	@override String get opacity => 'Opacity';
	@override String get opacityTitle => 'Opacity';
	@override String get gap => 'Group spacing';
	@override String get fontSize => 'Font size';
	@override String get inherit => 'Reset inherited';
	@override late final _Translations$editor$style$field$en field = _Translations$editor$style$field$en._(_root);
	@override String get presetName => 'Preset name';
	@override String get savePreset => 'Save preset';
	@override String get applyPreset => 'Apply preset';
}

// Path: editor.layout
class _Translations$editor$layout$en implements Translations$editor$layout$zh {
	_Translations$editor$layout$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Smart layout';
	@override String get scope => 'Layout scope';
	@override late final _Translations$editor$layout$scopeName$en scopeName = _Translations$editor$layout$scopeName$en._(_root);
	@override String get preference => 'Placement preference';
	@override late final _Translations$editor$layout$placement$en placement = _Translations$editor$layout$placement$en._(_root);
	@override String get target => 'Target size';
	@override String get minimum => 'Minimum size';
	@override String get gap => 'Safe distance';
	@override String get offset => 'Max horizontal offset';
	@override String get minimumHint => '4–20';
	@override String get gapHint => '0–6';
	@override String get offsetHint => '0–12';
	@override String get allowShrink => 'Allow shrinking';
	@override String get allowFlip => 'Allow flipping side';
	@override String get hint => 'Smart layout aligns digits below each staff, then tries eight directions for blocked marks. Leave the target size blank to follow staff spacing. Locked and manually positioned marks stay in place.';
	@override late final _Translations$editor$layout$conflict$en conflict = _Translations$editor$layout$conflict$en._(_root);
	@override String get invalidOptions => 'Check the minimum size, safe distance, and horizontal offset.';
	@override String get prepare => 'Preparing layout…';
	@override String progress({required Object done, required Object total}) => 'Laying out  ${done} / ${total}';
	@override String get apply => 'Apply layout';
	@override String unsaved({required Object error}) => 'Not saved · ${error}';
	@override String done({required Object pages, required Object placed, required Object conflicts, required Object protected}) => 'Pages laid out: ${pages}  ·  placed: ${placed}  ·  conflicts: ${conflicts}  ·  protected: ${protected}';
	@override String loadFailed({required Object error}) => 'Could not read layout settings · ${error}';
}

// Path: reader.errors
class _Translations$reader$errors$en implements Translations$reader$errors$zh {
	_Translations$reader$errors$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get fileRead => 'Cannot read or write the file. Check permissions and disk space.';
	@override String get openWorkspace => 'Cannot open the workspace. Check the file format, storage space, or app version.';
}

// Path: reader.annotations
class _Translations$reader$annotations$en implements Translations$reader$annotations$zh {
	_Translations$reader$annotations$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get paletteStaff => 'Staff colors';
	@override String get paletteHand => 'Playing-hand colors';
	@override String get paletteMono => 'Monochrome';
	@override String get paletteTooltip => 'Annotation colors';
	@override String get allIssuesTitle => 'All issues';
	@override String onlyConflicts({required Object count}) => 'Layout conflicts only · ${count}';
	@override String issueLocation({required Object page, required Object uid}) => 'Page ${page} · Notehead ${uid}';
	@override String get holdCompare => 'Hold to compare original (V)';
	@override String get original => 'Original';
	@override String get layout => 'Layout';
	@override String get previousIssue => 'Previous issue (Shift+F3)';
	@override String get nextIssue => 'Next issue (F3)';
	@override String issueCounter({required Object current, required Object total}) => 'Issue ${current}/${total}';
	@override String issueCount({required Object total}) => 'Issues: ${total}';
	@override String get adjustLayout => 'Adjust layout';
	@override String get reviewSelected => 'Review selected';
	@override String get loadFailed => 'Failed to load annotations. Reopen the score.';
	@override String get comparing => 'Showing original score';
	@override String issueStatus({required Object page, required Object label}) => 'Page ${page} · ${label}';
	@override String rowStatus({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}    Staff ${staff} · Bar ${bar}';
	@override String get recognizeHint => 'Recognize the score to show numbered notation';
	@override String pageMarks({required Object visible, required Object total}) => 'This page: ${visible} / ${total} annotations';
	@override String pageMarksConflicts({required Object visible, required Object total, required Object conflicts}) => 'This page: ${visible} / ${total} annotations · ${conflicts} conflicts';
	@override String get staff => 'Staff';
	@override String get voice => 'Voice';
	@override String get filterStaff => 'Filter by staff';
	@override String get filterVoice => 'Filter by voice';
	@override String get allStaff => 'All staves';
	@override String get allVoice => 'All voices';
	@override String staffValue({required Object value}) => 'Staff ${value}';
	@override String voiceValue({required Object value}) => 'Voice ${value}';
}

// Path: recognition.status
class _Translations$recognition$status$en implements Translations$recognition$status$zh {
	_Translations$recognition$status$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get queued => 'Queued';
	@override String get running => 'Recognizing';
	@override String get ok => 'Completed';
	@override String get blank => 'No music';
	@override String get review => 'Needs review';
	@override String get failed => 'Failed';
	@override String get interrupted => 'Interrupted';
	@override String get cancelled => 'Cancelled';
}

// Path: editor.panel.state
class _Translations$editor$panel$state$en implements Translations$editor$panel$state$zh {
	_Translations$editor$panel$state$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get locked => 'Locked';
	@override String get manual => 'Manually positioned';
	@override String get overridden => 'Manually overridden';
	@override String get auto => 'Auto annotation';
}

// Path: editor.panel.digit
class _Translations$editor$panel$digit$en implements Translations$editor$panel$digit$zh {
	_Translations$editor$panel$digit$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String up({required Object symbol, required Object count}) => '${symbol} · dots above: ${count}';
	@override String down({required Object symbol, required Object count}) => '${symbol} · dots below: ${count}';
}

// Path: editor.style.scopeName
class _Translations$editor$style$scopeName$en implements Translations$editor$style$scopeName$zh {
	_Translations$editor$style$scopeName$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get defaults => 'Default';
	@override String get project => 'Project';
	@override String get page => 'Page';
	@override String get staff => 'Staff';
	@override String get measure => 'Measure';
	@override String get group => 'Group';
	@override String get note => 'Single annotation';
}

// Path: editor.style.field
class _Translations$editor$style$field$en implements Translations$editor$style$field$zh {
	_Translations$editor$style$field$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get color => 'Color';
	@override String get size => 'Size';
	@override String get font => 'Font';
	@override String get bold => 'Weight';
	@override String get opacity => 'Opacity';
	@override String get gap => 'Group spacing';
	@override String get all => 'All styles';
}

// Path: editor.layout.scopeName
class _Translations$editor$layout$scopeName$en implements Translations$editor$layout$scopeName$zh {
	_Translations$editor$layout$scopeName$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get group => 'Selected group';
	@override String get measure => 'Measure';
	@override String get page => 'Current page';
	@override String get book => 'Whole score';
}

// Path: editor.layout.placement
class _Translations$editor$layout$placement$en implements Translations$editor$layout$placement$zh {
	_Translations$editor$layout$placement$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get smart => 'Align below, then search 8 directions';
	@override String get below => 'Below first';
	@override String get above => 'Above first';
	@override String get inside => 'Inside';
	@override String get outside => 'Outside';
	@override String get aligned => 'Shared baseline';
	@override String get close => 'Close to notes';
}

// Path: editor.layout.conflict
class _Translations$editor$layout$conflict$en implements Translations$editor$layout$conflict$zh {
	_Translations$editor$layout$conflict$en._(this._root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get layoutInk => 'Not enough blank space around the original score';
	@override String get layoutSpace => 'Occupied by nearby marks or protected areas';
	@override String get layoutLimit => 'No solution within the page bounds or offset limit';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.resizeWindow' => 'Enlarge the window',
			'app.unarchivedTitle' => 'Unarchived local changes found',
			'app.unarchivedBody' => ({required Object name, required Object localRevision, required Object archiveRevision}) => '${name} has local revision ${localRevision}, while the project file is at revision ${archiveRevision}. Opening a copy keeps both versions.',
			'app.keepLocal' => 'Keep local version',
			'app.openCopy' => 'Open project copy',
			'app.pickerFailed' => 'Could not open the file picker.',
			'app.closeErrorTip' => 'Dismiss message',
			'app.startupFailed' => 'Startup failed. Check the workspace version, local storage permissions, and the PDFium installation.',
			'app.filePicker.pdfOrProject' => 'PDF scores & DuoScore projects',
			'app.filePicker.project' => 'DuoScore projects',
			'app.filePicker.pdfDocument' => 'PDF document',
			'app.filePicker.pdf' => 'PDF',
			'app.errors.missingWorkspace' => 'Workspace configuration is missing',
			'app.errors.duplicateFile' => ({required Object ext}) => 'A file with that name already exists. Choose a filename ending in .${ext}.',
			'common.cancel' => 'Cancel',
			'common.close' => 'Close',
			'common.back' => 'Back',
			'common.done' => 'Done',
			'common.delete' => 'Delete',
			'common.auto' => 'Auto',
			'common.unknown' => 'Unknown',
			'common.no' => 'No',
			'common.ok' => 'OK',
			'common.open' => 'Open',
			'common.none' => 'None',
			'common.pageN' => ({required Object page}) => 'Page ${page}',
			'common.problem.clefConflict' => 'Conflicting clef results',
			'common.problem.unknownClef' => 'Unknown clef',
			'common.problem.geometry' => 'Head position disagrees with pitch',
			'common.problem.offGrid' => 'Head off the staff line/space grid',
			'common.problem.unknownVoice' => 'Unknown voice',
			'common.problem.unknownStaff' => 'Unknown staff',
			'common.problem.unknownMeasure' => 'Unknown measure',
			'common.problem.accidental' => 'Ambiguous accidental',
			'common.problem.shift' => 'Unclear octave shift',
			'common.problem.tie' => 'Check tie start',
			'common.problem.ambiguousStaff' => 'Check cross-staff relation',
			'common.problem.ambiguousVoice' => 'Check cross-voice relation',
			'common.problem.tonality' => 'Confirm key/tonality',
			'common.problem.unknownPitch' => 'Unknown pitch',
			'common.problem.complexAlter' => 'Review double accidental',
			'common.problem.weak' => 'Low head confidence',
			'common.problem.layoutInk' => 'Not enough blank space near the original score',
			'common.problem.layoutSpace' => 'Blocked by nearby annotations or protected areas',
			'common.problem.layoutLimit' => 'No solution within page bounds or offset limits',
			'common.digit.aboveOne' => '1 octave dot above',
			'common.digit.aboveMany' => ({required Object n}) => '${n} octave dots above',
			'common.digit.belowOne' => '1 octave dot below',
			'common.digit.belowMany' => ({required Object n}) => '${n} octave dots below',
			'editor.merge.title' => ({required Object page}) => 'Merge preview · Page ${page}',
			'editor.merge.summary' => ({required Object bound, required Object pending}) => 'Auto-migrated: ${bound}  ·  Awaiting confirmation: ${pending}',
			'editor.merge.notice' => 'Confirming switches the recognition batch. Pending items can be recovered or rebound in the edit panel.',
			'editor.merge.row' => ({required Object staff, required Object measure, required Object pitch}) => 'Staff ${staff} · Measure ${measure} · ${pitch}',
			'editor.merge.pendingPitch' => 'Needs review',
			'editor.merge.confirm' => 'Confirm merge',
			'editor.merge.failed' => ({required Object error}) => 'Not merged · ${error}',
			'editor.pending.section' => ({required Object count}) => 'Pending changes · ${count}',
			'editor.pending.item' => ({required Object page, required Object pitch, required Object reason}) => 'Page ${page} · ${pitch} · ${reason}',
			'editor.pending.defaultReason' => 'Needs checking',
			'editor.pending.original' => ({required Object x, required Object y}) => 'Original position (${x}, ${y})',
			'editor.pending.goToPage' => 'Go to original page',
			'editor.pending.recover' => 'Recover separately',
			'editor.pending.rebind' => 'Rebind selection',
			'editor.pending.discard' => 'Discard',
			'editor.pending.discardTitle' => 'Discard this change?',
			'editor.pending.confirmDiscard' => 'Discard',
			'editor.reason.noteGone' => 'Notehead missing or staff/measure changed',
			'editor.reason.neighbor' => 'Ambiguous nearby match',
			'editor.reason.musicChanged' => 'Pitch or voice changed',
			'editor.reason.chordChanged' => 'Chord split or merged',
			'editor.panel.title' => ({required Object count}) => 'Edit · ${count} selected',
			'editor.panel.undo' => 'Undo',
			'editor.panel.redo' => 'Redo',
			'editor.panel.finish' => 'Done editing',
			'editor.panel.checkFailed' => 'Conflict check did not finish. Reopen the editor.',
			'editor.panel.warnings' => ({required Object count}) => 'Possible overlaps or out-of-bounds: ${count} (positions kept)',
			'editor.panel.addMissing' => 'Add missing',
			'editor.panel.cancelAdd' => 'Cancel adding',
			'editor.panel.snap' => 'Snap',
			'editor.panel.addHint' => 'Click a missing notehead and enter its actual pitch.',
			'editor.panel.selectHint' => 'Drag a digit to move it freely; drag on empty space to box-select, Ctrl adds to the selection. Hold Space and drag to pan.',
			'editor.panel.outOfRange' => 'Value is out of the allowed range',
			'editor.panel.state.locked' => 'Locked',
			'editor.panel.state.manual' => 'Manually positioned',
			'editor.panel.state.overridden' => 'Manually overridden',
			'editor.panel.state.auto' => 'Auto annotation',
			'editor.panel.status' => ({required Object page, required Object state}) => 'Page ${page} · ${state}',
			'editor.panel.selection' => ({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}   ·   Staff ${staff} / Measure ${bar}',
			'editor.panel.digit.up' => ({required Object symbol, required Object count}) => '${symbol} · dots above: ${count}',
			'editor.panel.digit.down' => ({required Object symbol, required Object count}) => '${symbol} · dots below: ${count}',
			'editor.panel.mismatch' => 'Locked content differs from the current music result',
			'editor.panel.unlock' => 'Unlock',
			'editor.panel.lock' => 'Lock',
			'editor.panel.autoPosition' => 'Auto position',
			'editor.panel.selectGroup' => 'Select whole group',
			'editor.panel.number' => 'Number',
			'editor.panel.dots' => 'Octave dots',
			'editor.panel.dotNone' => 'No dots',
			'editor.panel.dotUp' => ({required Object count}) => 'Dots up: ${count}',
			'editor.panel.dotDown' => ({required Object count}) => 'Dots down: ${count}',
			'editor.panel.hand' => 'Hand',
			'editor.panel.handLeft' => 'Left hand',
			'editor.panel.handRight' => 'Right hand',
			'editor.panel.restoreDigit' => 'Restore solfège',
			'editor.panel.octaveUp' => 'Octave up',
			'editor.panel.octaveDown' => 'Octave down',
			'editor.panel.positionGroup' => 'Position & grouping',
			'editor.panel.alignY' => 'Align horizontally',
			'editor.panel.alignX' => 'Align vertically',
			'editor.panel.spaceX' => 'Distribute horizontally',
			'editor.panel.spaceY' => 'Distribute vertically',
			'editor.panel.merge' => 'Merge groups',
			'editor.panel.split' => 'Split groups',
			'editor.style.scope' => 'Style scope',
			'editor.style.scopeName.defaults' => 'Default',
			'editor.style.scopeName.project' => 'Project',
			'editor.style.scopeName.page' => 'Page',
			'editor.style.scopeName.staff' => 'Staff',
			'editor.style.scopeName.measure' => 'Measure',
			'editor.style.scopeName.group' => 'Group',
			'editor.style.scopeName.note' => 'Single annotation',
			'editor.style.regular' => 'Regular',
			'editor.style.bold' => 'Bold',
			'editor.style.opacity' => 'Opacity',
			'editor.style.opacityTitle' => 'Opacity',
			'editor.style.gap' => 'Group spacing',
			'editor.style.fontSize' => 'Font size',
			'editor.style.inherit' => 'Reset inherited',
			'editor.style.field.color' => 'Color',
			'editor.style.field.size' => 'Size',
			'editor.style.field.font' => 'Font',
			'editor.style.field.bold' => 'Weight',
			'editor.style.field.opacity' => 'Opacity',
			'editor.style.field.gap' => 'Group spacing',
			'editor.style.field.all' => 'All styles',
			'editor.style.presetName' => 'Preset name',
			'editor.style.savePreset' => 'Save preset',
			'editor.style.applyPreset' => 'Apply preset',
			'editor.layout.title' => 'Smart layout',
			'editor.layout.scope' => 'Layout scope',
			'editor.layout.scopeName.group' => 'Selected group',
			'editor.layout.scopeName.measure' => 'Measure',
			'editor.layout.scopeName.page' => 'Current page',
			'editor.layout.scopeName.book' => 'Whole score',
			'editor.layout.preference' => 'Placement preference',
			'editor.layout.placement.smart' => 'Align below, then search 8 directions',
			'editor.layout.placement.below' => 'Below first',
			'editor.layout.placement.above' => 'Above first',
			'editor.layout.placement.inside' => 'Inside',
			'editor.layout.placement.outside' => 'Outside',
			'editor.layout.placement.aligned' => 'Shared baseline',
			'editor.layout.placement.close' => 'Close to notes',
			'editor.layout.target' => 'Target size',
			'editor.layout.minimum' => 'Minimum size',
			'editor.layout.gap' => 'Safe distance',
			'editor.layout.offset' => 'Max horizontal offset',
			'editor.layout.minimumHint' => '4–20',
			'editor.layout.gapHint' => '0–6',
			'editor.layout.offsetHint' => '0–12',
			'editor.layout.allowShrink' => 'Allow shrinking',
			'editor.layout.allowFlip' => 'Allow flipping side',
			'editor.layout.hint' => 'Smart layout aligns digits below each staff, then tries eight directions for blocked marks. Leave the target size blank to follow staff spacing. Locked and manually positioned marks stay in place.',
			'editor.layout.conflict.layoutInk' => 'Not enough blank space around the original score',
			'editor.layout.conflict.layoutSpace' => 'Occupied by nearby marks or protected areas',
			'editor.layout.conflict.layoutLimit' => 'No solution within the page bounds or offset limit',
			'editor.layout.invalidOptions' => 'Check the minimum size, safe distance, and horizontal offset.',
			'editor.layout.prepare' => 'Preparing layout…',
			'editor.layout.progress' => ({required Object done, required Object total}) => 'Laying out  ${done} / ${total}',
			'editor.layout.apply' => 'Apply layout',
			'editor.layout.unsaved' => ({required Object error}) => 'Not saved · ${error}',
			'editor.layout.done' => ({required Object pages, required Object placed, required Object conflicts, required Object protected}) => 'Pages laid out: ${pages}  ·  placed: ${placed}  ·  conflicts: ${conflicts}  ·  protected: ${protected}',
			'editor.layout.loadFailed' => ({required Object error}) => 'Could not read layout settings · ${error}',
			'leftbar.navigation' => 'Navigation',
			'leftbar.home' => 'Home',
			'leftbar.open' => 'Open file',
			'leftbar.current' => 'Current score',
			'leftbar.collapse' => 'Collapse sidebar',
			'leftbar.expand' => 'Expand sidebar',
			'leftbar.appearance' => 'Appearance',
			'library.heroTitle' => 'Open a score',
			'library.heroBody' => 'Supports PDF, .duoscore projects, and .bak backups. Changes are saved locally as you work.',
			'library.importing' => 'Importing…',
			'library.openAction' => 'Open PDF or project',
			'library.recentTitle' => 'Recently opened',
			'library.recentError' => 'Cannot read local workspaces. Check the database version and permissions.',
			'library.recentEmpty' => 'No recently opened scores',
			'library.localCopy' => ({required Object id}) => 'Local copy  ·  ${id}',
			'library.eyebrow' => 'Local offline sheet music studio',
			'library.recentSubtitle' => 'Pick up where you left off',
			'library.recentEmptyHint' => 'Scores you open will appear here so you can continue next time.',
			'library.privacyNote' => 'Scores and edits stay on this device · Works offline',
			'logs.title' => 'DuoScore Logs',
			'logs.short' => 'Logs',
			'music.loadFailed' => ({required Object error}) => 'Load failed · ${error}',
			'music.noteCount' => ({required Object count}) => '${count} noteheads',
			'music.issuesOnly' => ({required Object count}) => 'Issues only · ${count}',
			'music.noReviewItems' => 'No items to review on this page',
			'music.noHeadsDetected' => 'No noteheads detected on this page',
			'music.staffBarSummary' => ({required Object staff, required Object bar}) => 'Staff ${staff}   ·   Measure ${bar}',
			'music.pending' => 'Unconfirmed',
			'music.positionSummary' => ({required Object staff, required Object bar, required Object voice}) => 'Staff ${staff}    /    Measure ${bar}    /    Voice ${voice}',
			'music.pitchComparison' => ({required Object recognized, required Object actual}) => 'Recognized ${recognized}    →    Sounding ${actual}',
			'music.clefAndFifths' => ({required Object clef, required Object fifths}) => 'Clef ${clef}    ·    Key signature fifths ${fifths}',
			'music.basisManual' => 'Basis    Manual correction',
			'music.basisConflict' => 'Basis    Clef evidence conflicts; check the source score',
			'music.basisDefault' => 'Basis    Recognition result and staff position',
			'music.adjustAction' => 'Adjust solfège or pitch',
			'music.removeEdit' => ({required Object kind}) => 'Remove ${kind} edit',
			'music.removeEditFrom' => ({required Object kind, required Object start}) => 'Remove ${kind} edit · from measure ${start}',
			'music.updatedNotes' => ({required Object count}) => 'Notes updated: ${count}',
			'music.saveFailed' => ({required Object error}) => 'Save failed · ${error}',
			'music.kindNaming' => 'Solfège range',
			'music.kindClef' => 'Clef',
			'music.kindKey' => 'Key signature',
			'music.kindPitch' => 'Sounding pitch',
			'music.modeFixed' => 'Fixed-do',
			'music.modeMovable' => 'Movable-do',
			'music.modeCustom' => 'Custom',
			'music.editField' => 'What to change',
			'music.namingMode' => 'Solfège mode',
			'music.referencePitchHint' => 'Reference pitch 1, e.g. G4 or Bb3',
			'music.unknownKeyHint' => 'Key signature unknown. Fix the key signature first or choose Custom.',
			'music.confirmTonic' => 'Confirm reference pitch',
			'music.majorKey' => ({required Object tonic}) => '${tonic} · major',
			'music.relativeMinor' => ({required Object tonic}) => '${tonic} · relative minor',
			'music.startBar' => 'Start measure',
			'music.endBar' => 'End measure (inclusive)',
			'music.namingScopeHint' => 'Applies to every staff on this page. Leave the end empty to continue until the next setting or the end of the page.',
			'music.trebleClef' => 'Treble clef',
			'music.bassClef' => 'Bass clef',
			'music.fifthsLabel' => 'Key signature fifths',
			'music.noAccidentals' => 'No sharps or flats',
			'music.oneSharp' => '1 sharp',
			'music.sharpCount' => ({required Object count}) => '${count} sharps',
			'music.oneFlat' => '1 flat',
			'music.flatCount' => ({required Object count}) => '${count} flats',
			'music.clefKeyScopeHint' => 'Starts at this position and continues until the next event of the same kind on this staff or the end of the staff.',
			'music.pitchHint' => 'Sounding pitch, e.g. F#4',
			'music.invalidMeasureRange' => 'Check the start and end measures',
			'music.invalidPitch' => 'Enter a note name and octave, e.g. G4, Bb3, or F#4',
			'music.applyAction' => 'Apply changes',
			'project.menuTooltip' => 'Save project and export PDF',
			'project.saveProject' => 'Save project',
			'project.saveProjectAs' => 'Save project as…',
			'project.exportPdf' => 'Export PDF…',
			'project.saved' => ({required Object revision, required Object file}) => 'Revision ${revision} written to project file · ${file}',
			'project.exported' => ({required Object pages, required Object file}) => 'Exported ${pages} pages · ${file}',
			'project.exportFileName' => ({required Object name}) => '${name}-numbered',
			'project.writeFailed' => 'Write failed. Check whether the file is in use, the folder permissions, and available disk space.',
			'project.preflightTitle' => ({required Object pages}) => 'Pre-export check · ${pages} pages need attention',
			'project.preflightBody' => 'All original pages are kept; only currently visible annotations are exported. Unrecognized pages keep their original score.',
			'project.backToEdit' => 'Back to edit',
			'project.continueCurrent' => 'Continue with current content',
			'project.previewTitle' => ({required Object revision, required Object count}) => 'Export preview　Revision ${revision} · ${count} annotations',
			'project.previousPage' => 'Previous page',
			'project.nextPage' => 'Next page',
			'project.exportPdfAction' => 'Export PDF',
			'reader.recent' => 'Recently opened',
			'reader.thumbnails' => 'Page thumbnails',
			'reader.pageCount' => ({required Object count}) => 'Pages  ·  ${count}',
			'reader.zoomOut' => 'Zoom out',
			'reader.zoomLevel' => 'Zoom level',
			'reader.zoomIn' => 'Zoom in',
			'reader.fitPage' => 'Fit page',
			'reader.fitWidth' => 'Fit width',
			'reader.debugLocator' => 'Debug locator (F8)',
			'reader.editAnnotations' => 'Edit annotations',
			'reader.recognize' => 'Recognize score',
			'reader.recognizing' => 'Recognizing…',
			'reader.recognizingPercent' => ({required Object percent}) => 'Recognizing ${percent}%',
			'reader.openFile' => 'Open PDF or project',
			'reader.notSaved' => ({required Object e}) => 'Not saved · ${e}',
			'reader.paletteFailed' => ({required Object e}) => 'Failed to save colors · ${e}',
			'reader.addNoteTitle' => 'Add missing note · Actual pitch',
			'reader.addNoteHint' => 'e.g. G4, Bb3, or F#4',
			'reader.previousPage' => 'Previous page',
			'reader.nextPage' => 'Next page',
			'reader.locatorHint' => 'Locator mode · Click to inspect coordinates',
			'reader.locatorPoint' => ({required Object x, required Object y}) => '${x}, ${y} pt',
			'reader.navigationHint' => 'Ctrl + scroll to zoom    ·    Drag a digit to move it    ·    Drag empty space to pan    ·    ← → to turn pages',
			'reader.revisionTooltip' => ({required Object id, required Object rev}) => 'Workspace ${id} · Revision ${rev}',
			'reader.archived' => 'Saved to project file',
			'reader.unarchived' => 'Saved locally · Not archived',
			'reader.stateUnavailable' => 'Local status unavailable',
			'reader.reading' => 'Reading…',
			'reader.renderFailed' => 'Rendering failed. Click to retry',
			'reader.errors.fileRead' => 'Cannot read or write the file. Check permissions and disk space.',
			'reader.errors.openWorkspace' => 'Cannot open the workspace. Check the file format, storage space, or app version.',
			'reader.annotations.paletteStaff' => 'Staff colors',
			'reader.annotations.paletteHand' => 'Playing-hand colors',
			'reader.annotations.paletteMono' => 'Monochrome',
			'reader.annotations.paletteTooltip' => 'Annotation colors',
			'reader.annotations.allIssuesTitle' => 'All issues',
			'reader.annotations.onlyConflicts' => ({required Object count}) => 'Layout conflicts only · ${count}',
			'reader.annotations.issueLocation' => ({required Object page, required Object uid}) => 'Page ${page} · Notehead ${uid}',
			'reader.annotations.holdCompare' => 'Hold to compare original (V)',
			'reader.annotations.original' => 'Original',
			'reader.annotations.layout' => 'Layout',
			'reader.annotations.previousIssue' => 'Previous issue (Shift+F3)',
			'reader.annotations.nextIssue' => 'Next issue (F3)',
			'reader.annotations.issueCounter' => ({required Object current, required Object total}) => 'Issue ${current}/${total}',
			'reader.annotations.issueCount' => ({required Object total}) => 'Issues: ${total}',
			'reader.annotations.adjustLayout' => 'Adjust layout',
			'reader.annotations.reviewSelected' => 'Review selected',
			'reader.annotations.loadFailed' => 'Failed to load annotations. Reopen the score.',
			'reader.annotations.comparing' => 'Showing original score',
			'reader.annotations.issueStatus' => ({required Object page, required Object label}) => 'Page ${page} · ${label}',
			'reader.annotations.rowStatus' => ({required Object pitch, required Object digit, required Object staff, required Object bar}) => '${pitch}  →  ${digit}    Staff ${staff} · Bar ${bar}',
			'reader.annotations.recognizeHint' => 'Recognize the score to show numbered notation',
			'reader.annotations.pageMarks' => ({required Object visible, required Object total}) => 'This page: ${visible} / ${total} annotations',
			'reader.annotations.pageMarksConflicts' => ({required Object visible, required Object total, required Object conflicts}) => 'This page: ${visible} / ${total} annotations · ${conflicts} conflicts',
			'reader.annotations.staff' => 'Staff',
			'reader.annotations.voice' => 'Voice',
			'reader.annotations.filterStaff' => 'Filter by staff',
			'reader.annotations.filterVoice' => 'Filter by voice',
			'reader.annotations.allStaff' => 'All staves',
			'reader.annotations.allVoice' => 'All voices',
			'reader.annotations.staffValue' => ({required Object value}) => 'Staff ${value}',
			'reader.annotations.voiceValue' => ({required Object value}) => 'Voice ${value}',
			'recognition.labelInherit' => 'Follow project',
			'recognition.labelManual' => 'Manual override',
			'recognition.labelRanked' => 'Multi-template scoring',
			'recognition.labelFontHint' => 'Font hints match scoring',
			'recognition.labelTie' => 'Scores too close',
			'recognition.labelWeak' => 'Insufficient quality evidence',
			'recognition.labelPartial' => 'Some templates unavailable',
			'recognition.labelNoMusic' => 'No music on page',
			'recognition.labelNoValidTemplate' => 'No template available',
			'recognition.title' => 'Recognize score',
			'recognition.bundledTooltip' => 'Audiveris, JDK, and Python are bundled with the app; no setup needed',
			'recognition.bundledBadge' => 'Bundled engine',
			'recognition.engineSettingsTooltip' => 'Engine settings',
			'recognition.collapseTooltip' => 'Collapse recognition panel',
			'recognition.configReadFailed' => 'Failed to read local recognition configuration.',
			'recognition.configureAudiveris' => 'Configure Audiveris and JDK',
			'recognition.scopeLabel' => 'Recognition scope',
			'recognition.scopeCurrent' => ({required Object page}) => 'Current page  ·  ${page}',
			'recognition.scopeAll' => ({required Object total}) => 'All ${total} pages',
			'recognition.scopeRange' => 'Page range',
			'recognition.pageRangeLabel' => 'Pages, e.g. 1,3-5',
			'recognition.templateLabel' => 'Project template',
			'recognition.pageOverrideLabel' => ({required Object page}) => 'Page ${page} override',
			'recognition.paramsTitle' => ({required Object dpi}) => 'Recognition parameters   ·   ${dpi} DPI',
			'recognition.resolutionLabel' => 'Resolution',
			'recognition.dpiValue' => ({required Object dpi}) => '${dpi} DPI',
			'recognition.earlyThresholdLabel' => 'Early-stop threshold',
			'recognition.timeoutLabel' => 'Per-template timeout',
			'recognition.timeoutSeconds' => ({required Object seconds}) => '${seconds} s',
			'recognition.start' => 'Start recognition',
			'recognition.cancelTask' => 'Cancel task',
			'recognition.otherWorkspaceBusy' => 'Another workspace is being recognized. Please wait.',
			'recognition.retryFailed' => ({required Object count}) => 'Retry failed pages only (${count})',
			'recognition.resumeInterrupted' => 'Resume interrupted task',
			'recognition.pageResults' => 'Per-page results',
			'recognition.headCount' => ({required Object count}) => '${count} noteheads',
			'recognition.resultsHint' => 'Results are saved per page. You can keep turning pages, zooming, or collapsing the panel while recognition runs.',
			'recognition.stageEngine' => 'Checking engine',
			'recognition.stagePrepare' => 'Preparing page',
			'recognition.stageSubmit' => 'Submitting results',
			'recognition.stageRender' => 'Rendering page',
			'recognition.invalidPageRange' => 'Enter a valid page range, e.g. 1,3-5',
			'recognition.listSeparator' => ', ',
			'recognition.fontHints' => ({required Object hints}) => 'Font hints  ${hints}',
			'recognition.diagnosticSummary' => ({required Object count, required Object seconds}) => '${count} noteheads  ·  ${seconds} s',
			'recognition.cached' => 'Cached',
			'recognition.effectiveTemplate' => ({required Object name}) => 'Effective template: ${name}',
			'recognition.insufficientEvidence' => 'Insufficient evidence',
			'recognition.partGrade' => 'Confidence',
			'recognition.partGrid' => 'Staff position',
			'recognition.partLink' => 'Stem link',
			'recognition.partRhythm' => 'Rhythm',
			'recognition.partDuplicate' => 'Duplicate',
			'recognition.partOrphan' => 'Orphan',
			'recognition.partGap' => 'Gap',
			'recognition.keepOldBatch' => 'The old batch is still active. Confirm to switch to the new result.',
			'recognition.adoptNewBatch' => 'Use new batch',
			'recognition.inspectHint' => 'Purple boxes mark clefs. Click a notehead box to view its source and ID.',
			'recognition.pathDialogTitle' => 'Local recognition engine',
			'recognition.pathDialogInstructions' => 'Choose the Audiveris folder containing app, the JDK folder containing bin, and the Python executable with PyMuPDF installed.',
			'recognition.audiverisDir' => 'Audiveris folder',
			'recognition.jdkDir' => 'JDK folder',
			'recognition.pythonExe' => 'Python executable',
			'recognition.chooseField' => ({required Object label}) => 'Choose ${label}',
			'recognition.saveSettings' => 'Save settings',
			'recognition.saveFailed' => ({required Object error}) => 'Save failed: ${error}',
			'recognition.reviewInRightbar' => 'Review and adjust pitches in the right bar\'s Pitch review tab. With this panel open or F8 pressed, click a notehead box to jump straight to that note.',
			'recognition.descLine1' => ({required Object pitch, required Object template, required Object grade}) => '${pitch}   ·   ${template}   ·   Confidence ${grade}',
			'recognition.descSystem' => ({required Object system, required Object staff, required Object measure}) => 'System ${system}   Staff ${staff}   Measure ${measure}',
			'recognition.descVoicing' => ({required Object chord, required Object voice}) => 'Chord ${chord}   Voice ${voice}',
			'recognition.descClefs' => ({required Object visualClef, required Object pdfClef}) => 'Visual clef ${visualClef}   PDF clef ${pdfClef}',
			'recognition.descEngineClef' => ({required Object clef, required Object fifths}) => 'Engine clef ${clef}   Key signature fifths ${fifths}',
			'recognition.descAccidental' => ({required Object accidental, required Object octaveShift}) => 'Accidental ${accidental}   Octave clue ${octaveShift}',
			'recognition.descBox' => ({required Object box}) => 'Notehead box ${box} pt',
			'recognition.descBatch' => ({required Object id, required Object batch}) => 'Audiveris #${id}   Batch ${batch}',
			'recognition.status.queued' => 'Queued',
			'recognition.status.running' => 'Recognizing',
			'recognition.status.ok' => 'Completed',
			'recognition.status.blank' => 'No music',
			'recognition.status.review' => 'Needs review',
			'recognition.status.failed' => 'Failed',
			'recognition.status.interrupted' => 'Interrupted',
			'recognition.status.cancelled' => 'Cancelled',
			'rightbar.title' => 'Numbered notation',
			'rightbar.tabNotation' => 'Notation',
			'rightbar.tabReview' => 'Pitch review',
			'rightbar.detailsTitle' => 'Notehead details',
			'rightbar.widenHint' => 'Widen the window first to open pitch review.',
			'rightbar.collapse' => 'Collapse notation panel',
			'rightbar.show' => 'Show notation panel',
			'rightbar.more' => 'More editing…',
			'rightbar.number' => 'Number',
			'rightbar.alter' => 'Accidental',
			'rightbar.dots' => 'Octave dots',
			'rightbar.flat' => 'Flat',
			'rightbar.natural' => 'Natural',
			'rightbar.sharp' => 'Sharp',
			'rightbar.dotAdd' => 'Add octave dot',
			'rightbar.dotRemove' => 'Remove octave dot',
			'rightbar.dotNone' => 'No dots',
			'rightbar.restore' => 'Restore solfège',
			'rightbar.locked' => 'Locked',
			'rightbar.lockedHint' => 'Unlock to edit the notation',
			'rightbar.emptyTitle' => 'No annotation selected',
			'rightbar.emptyHint' => 'Drag a digit to move it anywhere, or click a number or notehead to edit it here.',
			'rightbar.selected' => ({required Object count}) => '${count} selected',
			'rightbar.pitch' => 'Actual pitch',
			'rightbar.staff' => ({required Object staff}) => 'Staff ${staff}',
			'rightbar.bar' => ({required Object bar}) => 'Bar ${bar}',
			'rightbar.unlock' => 'Unlock',
			'rightbar.dotAddShort' => 'Add',
			'rightbar.dotRemoveShort' => 'Remove',
			'settings.title' => 'Appearance & Language',
			'settings.subtitle' => 'Changes apply immediately and are saved on this device.',
			'settings.theme' => 'Theme',
			'settings.themeSystem' => 'System',
			'settings.themeLight' => 'Light',
			'settings.themeDark' => 'Dark',
			'settings.language' => 'Language',
			'settings.languageZh' => '简体中文',
			'settings.languageEn' => 'English',
			'settings.openSettings' => 'Appearance & language',
			'settings.localHint' => 'Preferences stay on this device',
			_ => null,
		};
	}
}
