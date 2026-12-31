import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import '../../domain/recognition.dart';

part 'isolated_process.dart';

bool get isolatedWindows => Platform.isWindows && _inAppContainer;

/// Each child gets its own Windows Job Object. The OS also kills descendants
/// if the Flutter process terminates without running dispose.
class _WindowsJob {
  static final _dll = DynamicLibrary.open('kernel32.dll');
  static final _create = _dll
      .lookupFunction<IntPtr Function(IntPtr, IntPtr), int Function(int, int)>(
        'CreateJobObjectW',
      );
  static final _open = _dll
      .lookupFunction<
        IntPtr Function(Uint32, Int32, Uint32),
        int Function(int, int, int)
      >('OpenProcess');
  static final _assign = _dll
      .lookupFunction<Int32 Function(IntPtr, IntPtr), int Function(int, int)>(
        'AssignProcessToJobObject',
      );
  static final _set = _dll
      .lookupFunction<
        Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32),
        int Function(int, int, Pointer<Void>, int)
      >('SetInformationJobObject');
  static final _close = _dll
      .lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');
  int _handle = 0;
  void attach(int pid) {
    // JOBOBJECT_EXTENDED_LIMIT_INFORMATION, Windows x64.
    const size = 144;
    final buffer = calloc<Uint8>(size);
    final process = _open(0x0101, 0, pid);
    try {
      _handle = _create(0, 0);
      buffer.cast<Uint32>()[4] = 0x2000; // JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
      if (sizeOf<IntPtr>() != 8 ||
          process == 0 ||
          _handle == 0 ||
          _set(_handle, 9, buffer.cast(), size) == 0 ||
          _assign(_handle, process) == 0) {
        close();
        throw const RecognitionFailure('process', '无法创建 Windows 识别进程组');
      }
    } finally {
      if (process != 0) _close(process);
      calloc.free(buffer);
    }
  }

  void close() {
    if (_handle != 0) {
      _close(_handle);
      _handle = 0;
    }
  }
}

Future<void> runChild(
  String executable,
  List<String> args,
  Directory cwd,
  String label,
  StopToken token,
  Duration timeout, {
  void Function(int)? started,
}) async {
  token.check();
  if (isolatedWindows) {
    return _runIsolated(executable, args, cwd, label, token, timeout, started);
  }
  final log = File('${cwd.path}/$label.log').openWrite();
  final watch = Stopwatch()..start();
  final job = _WindowsJob();
  Process? process;
  Timer? timer;
  bool expired = false;
  void kill() {
    job.close();
    process?.kill();
  }

  try {
    final child = process = await Process.start(
      executable,
      args,
      workingDirectory: cwd.path,
    );
    token.terminate = kill;
    final stdout = child.stdout.listen(log.add).asFuture<void>();
    final stderr = child.stderr.listen(log.add).asFuture<void>();
    try {
      job.attach(child.pid);
      started?.call(child.pid);
      if (token.cancelled) kill();
      timer = Timer(timeout, () {
        expired = true;
        kill();
      });
      final exit = await child.exitCode;
      timer.cancel();
      job.close();
      await Future.wait([stdout, stderr]);
      log.writeln(
        '\npid=${child.pid} exit=$exit elapsedMs=${watch.elapsedMilliseconds} timeout=$expired cancelled=${token.cancelled}',
      );
      token.check();
      if (expired) {
        throw RecognitionFailure('timeout', '$label 超过 ${timeout.inSeconds} 秒');
      }
      if (exit != 0) {
        throw RecognitionFailure('engine', '$label 执行失败（退出码 $exit），请检查运行环境和日志');
      }
    } catch (_) {
      kill();
      await child.exitCode;
      rethrow;
    }
  } on ProcessException {
    throw RecognitionFailure('missing', '找不到或无法启动 $executable');
  } finally {
    timer?.cancel();
    token.terminate = null;
    job.close();
    await log.close();
  }
}
