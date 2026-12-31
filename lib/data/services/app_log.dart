import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:talker/talker.dart';

/// Titles shown by Talker and used as filter keys in the in-app log viewer.
const logTitles = <String, String>{
  'app': '应用',
  'library': '打开',
  'recognition': '识别',
  'project': '工程',
  'render': '渲染',
  'riverpod': '状态',
  'editor': '编辑',
  'music': '校对',
};

const _historyLimit = 2000;
const _reservedKeys = {
  'ts',
  'seq',
  'level',
  'event',
  'category',
  'session',
  'message',
  'error',
  'error_type',
  'stack',
};

String _categoryOf(String event) {
  final dot = event.indexOf('.');
  return dot <= 0 ? 'app' : event.substring(0, dot);
}

String _levelName(LogLevel level) => switch (level) {
  LogLevel.critical => 'critical',
  LogLevel.error => 'error',
  LogLevel.warning => 'warning',
  LogLevel.info => 'info',
  LogLevel.debug => 'debug',
  LogLevel.verbose => 'verbose',
};

AnsiPen _penFor(LogLevel level) => switch (level) {
  LogLevel.critical || LogLevel.error => AnsiPen()..red(),
  LogLevel.warning => AnsiPen()..yellow(),
  LogLevel.info => AnsiPen()..blue(),
  LogLevel.debug || LogLevel.verbose => AnsiPen()..gray(),
};

String _clip(String value, [int max = 120]) =>
    value.length <= max ? value : '${value.substring(0, max - 1)}…';

String _formatValue(Object? value) {
  if (value == null) return 'null';
  if (value is num || value is bool) return '$value';
  if (value is String) {
    final single = value.replaceAll('\n', '\\n');
    final clipped = _clip(single);
    return clipped.contains(RegExp(r'\s')) ? jsonEncode(clipped) : clipped;
  }
  if (value is DateTime) return value.toIso8601String();
  final encoded = jsonEncode(value, toEncodable: (o) => '$o');
  return _clip(encoded);
}

String _displayMessage(
  String event,
  String message,
  Map<String, Object?> data, {
  Object? bareError,
}) {
  final fields = [
    for (final entry in data.entries)
      if (entry.value != null) '${entry.key}=${_formatValue(entry.value)}',
    if (bareError != null) 'error=${_formatValue(bareError.toString())}',
  ];
  return [event, if (message.isNotEmpty) message, ...fields].join(' · ');
}

/// A Talker log entry that also carries a stable [event] name and structured
/// [data]. The persisted JSONL form is produced by the [AppLog] observer;
/// Talker's console and in-app history display the readable message.
class AppEventLog extends TalkerLog {
  AppEventLog({
    required this.event,
    required String message,
    required this.data,
    required LogLevel level,
    Object? error,
    super.stackTrace,
  }) : category = _categoryOf(event),
       humanMessage = message,
       super(
         _displayMessage(
           event,
           message,
           data,
           bareError: error is Error || error is Exception ? null : error,
         ),
         key: _categoryOf(event),
         logLevel: level,
         exception: error,
         pen: _penFor(level),
       );

  final String event;
  final String category;
  final String humanMessage;
  final Map<String, Object?> data;
}

/// Application-wide structured logging facade backed by Talker.
///
/// Every entry carries a stable dotted event name, a session id and a
/// monotonic sequence number. Event fields are flattened into a JSON Lines
/// record written to `<directory>/<fileName>` when a file sink is configured.
/// Logging must never throw into application code, so write and format
/// failures are swallowed after the first I/O error.
class AppLog {
  AppLog._(this.talker, this.session, this.logDirectory, this._sink);

  /// Creates a logger with console, in-memory history and rotating JSONL file
  /// output. The directory is created lazily on the first write; a filesystem
  /// failure disables file output without affecting console or history.
  static AppLog open({
    required Directory directory,
    String fileName = 'duoscore.log',
    int maxBytes = 2 * 1024 * 1024,
    int maxRotatedFiles = 4,
    bool console = true,
    String? session,
  }) {
    final id = session ?? _newSession();
    final sink = _LogFileSink(
      directory: directory,
      fileName: fileName,
      maxBytes: maxBytes,
      maxRotatedFiles: maxRotatedFiles,
    );
    return _create(
      session: id,
      sink: sink,
      console: console,
      logDirectory: directory.path,
    );
  }

  /// Creates a logger that keeps Talker history only. Used by tests and as
  /// the Riverpod fallback when the composition root did not override it.
  static AppLog inMemory({bool console = false, String? session}) => _create(
    session: session ?? _newSession(),
    sink: null,
    console: console,
    logDirectory: null,
  );

  static AppLog _create({
    required String session,
    required _LogFileSink? sink,
    required bool console,
    required String? logDirectory,
  }) {
    final observer = sink == null
        ? null
        : _PersistingTalkerObserver(sink, session);
    final talker = Talker(
      settings: TalkerSettings(
        useConsoleLogs: console,
        maxHistoryItems: _historyLimit,
        titles: logTitles,
      ),
      observer: observer,
    );
    talker.settings.registerKeys(logTitles.keys.toList());
    return AppLog._(talker, session, logDirectory, sink);
  }

  /// The shared Talker instance used by the in-app log viewer.
  final Talker talker;

  /// Identifier shared by every record of this process run.
  final String session;

  /// Directory holding the active and rotated log files, if file output is on.
  final String? logDirectory;

  final _LogFileSink? _sink;
  final Map<String, int> _counters = {};

  /// Active JSONL file path, or null for an in-memory logger.
  String? get logFile =>
      _sink == null ? null : p.join(logDirectory!, _sink.fileName);

  /// Short correlation id such as `open-2` or `export-1`, unique per session.
  String nextId(String prefix) {
    final next = (_counters[prefix] ?? 0) + 1;
    _counters[prefix] = next;
    return '$prefix-$next';
  }

  void debug(
    String event,
    String message, {
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(event, message, LogLevel.debug, data, error, stackTrace);

  void info(
    String event,
    String message, {
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(event, message, LogLevel.info, data, error, stackTrace);

  void warning(
    String event,
    String message, {
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(event, message, LogLevel.warning, data, error, stackTrace);

  void error(
    String event,
    String message, {
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(event, message, LogLevel.error, data, error, stackTrace);

  void critical(
    String event,
    String message, {
    Map<String, Object?> data = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(event, message, LogLevel.critical, data, error, stackTrace);

  void _log(
    String event,
    String message,
    LogLevel level,
    Map<String, Object?> data,
    Object? error,
    StackTrace? stackTrace,
  ) {
    try {
      talker.logCustom(
        AppEventLog(
          event: event,
          message: message,
          data: Map.unmodifiable(data),
          level: level,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    } catch (_) {
      // Logging must never break the caller.
    }
  }

  /// Waits for queued file writes and stops accepting new ones.
  Future<void> close() async {
    await _sink?.close();
  }
}

class _PersistingTalkerObserver extends TalkerObserver {
  _PersistingTalkerObserver(this._sink, this._session);

  final _LogFileSink _sink;
  final String _session;
  int _seq = 0;

  @override
  void onLog(TalkerData log) => _write(log);

  @override
  void onError(TalkerError err) => _write(err);

  @override
  void onException(TalkerException err) => _write(err);

  void _write(TalkerData data) {
    try {
      _sink.write(jsonEncode(_record(data, ++_seq)));
    } catch (_) {
      // Observer callbacks are unguarded by Talker; never throw from here.
    }
  }

  Map<String, Object?> _record(TalkerData data, int seq) {
    final fallbackLevel = data is TalkerError || data is TalkerException
        ? LogLevel.error
        : LogLevel.info;
    final record = <String, Object?>{
      'ts': data.time.toUtc().toIso8601String(),
      'seq': seq,
      'level': _levelName(data.logLevel ?? fallbackLevel),
    };
    final error = data.exception ?? data.error;
    if (data is AppEventLog) {
      record['event'] = data.event;
      record['category'] = data.category;
      record['session'] = _session;
      record['message'] = data.humanMessage;
      if (error != null) {
        record['error_type'] = error.runtimeType.toString();
        record['error'] = error.toString();
      }
      if (data.stackTrace case final stack? when stack != StackTrace.empty) {
        record['stack'] = stack.toString();
      }
      for (final entry in data.data.entries) {
        if (entry.value == null) continue;
        final key = _reservedKeys.contains(entry.key)
            ? 'field_${entry.key}'
            : entry.key;
        record[key] = _jsonSafe(entry.value);
      }
      return record;
    }
    final key = data.key;
    final riverpod = key != null && key.startsWith('riverpod');
    record['event'] = _genericEvent(key);
    record['category'] = riverpod ? 'riverpod' : 'app';
    record['session'] = _session;
    record['message'] = data.message ?? '';
    if (error != null) {
      record['error_type'] = error.runtimeType.toString();
      record['error'] = error.toString();
    }
    if (data.stackTrace case final stack? when stack != StackTrace.empty) {
      record['stack'] = stack.toString();
    }
    if (riverpod && error == null) {
      record['text'] = data.generateTextMessage();
    }
    return record;
  }

  static String _genericEvent(String? key) => switch (key) {
    null => 'talker.log',
    TalkerKey.riverpodFail => 'riverpod.provider_failed',
    TalkerKey.riverpodMutationFailed => 'riverpod.mutation_failed',
    TalkerKey.route => 'app.route',
    _ => 'talker.$key',
  };
}

Object? _jsonSafe(Object? value) {
  if (value == null || value is num || value is bool || value is String) {
    return value;
  }
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is Iterable) return [for (final item in value) _jsonSafe(item)];
  if (value is Map) {
    return {
      for (final entry in value.entries) '${entry.key}': _jsonSafe(entry.value),
    };
  }
  return value.toString();
}

String _newSession() {
  final now = DateTime.now();
  String two(int value) => value.toString().padLeft(2, '0');
  final random = Random.secure()
      .nextInt(0x10000)
      .toRadixString(16)
      .padLeft(4, '0');
  return 's${now.year}${two(now.month)}${two(now.day)}-'
      '${two(now.hour)}${two(now.minute)}${two(now.second)}-$random';
}

/// Append-only JSONL writer with size-based rotation. At most [maxRotatedFiles]
/// rotated files are kept beside the active file (`.1` is newest). Writes are
/// serialized and flushed per line so a crash loses at most the in-flight line.
class _LogFileSink {
  _LogFileSink({
    required this.directory,
    required this.fileName,
    required this.maxBytes,
    required this.maxRotatedFiles,
  });

  final Directory directory;
  final String fileName;
  final int maxBytes;
  final int maxRotatedFiles;
  Future<void> _queue = Future<void>.value();
  int? _bytes;
  bool _closed = false;
  bool _failed = false;

  File get file => File(p.join(directory.path, fileName));

  void write(String line) {
    if (_closed || _failed) return;
    final bytes = utf8.encode('$line\n');
    _queue = _queue.then((_) async {
      if (_failed) return;
      try {
        await _append(bytes);
      } catch (_) {
        // A broken or full disk must not break the application.
        _failed = true;
      }
    });
  }

  Future<void> _append(List<int> bytes) async {
    await directory.create(recursive: true);
    var size = _bytes;
    if (size == null) {
      final current = file;
      size = await current.exists() ? await current.length() : 0;
    }
    if (size > 0 && size + bytes.length > maxBytes) {
      await _rotate();
      size = 0;
    }
    await file.writeAsBytes(bytes, mode: FileMode.append, flush: true);
    _bytes = size + bytes.length;
  }

  Future<void> _rotate() async {
    final current = file;
    if (!await current.exists()) return;
    if (maxRotatedFiles <= 0) {
      await current.delete();
      return;
    }
    final last = File('${current.path}.$maxRotatedFiles');
    if (await last.exists()) await last.delete();
    for (var i = maxRotatedFiles - 1; i >= 1; i--) {
      final from = File('${current.path}.$i');
      if (await from.exists()) {
        await from.rename('${current.path}.${i + 1}');
      }
    }
    await current.rename('${current.path}.1');
  }

  Future<void> close() async {
    _closed = true;
    await _queue;
  }
}
