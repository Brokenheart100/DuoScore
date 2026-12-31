part of 'process_tree.dart';

// AppContainer limits named pipes to a private namespace. The desktop Dart
// process launcher uses regular pipes. In this case redirect into the same
// task log via inherited file handles, keeping the original restricted token.
final _inAppContainer = using((arena) {
  final query = DynamicLibrary.open('advapi32.dll')
      .lookupFunction<
        Int32 Function(
          IntPtr,
          Uint32,
          Pointer<Uint32>,
          Uint32,
          Pointer<Uint32>,
        ),
        int Function(int, int, Pointer<Uint32>, int, Pointer<Uint32>)
      >('GetTokenInformation');
  final value = arena<Uint32>();
  // GetCurrentProcessToken pseudo-handle, TokenIsAppContainer.
  return query(-4, 29, value, 4, arena<Uint32>()) != 0 && value.value == 1;
});

final _fileHandle = _WindowsJob._dll
    .lookupFunction<
      IntPtr Function(
        Pointer<Utf16>,
        Uint32,
        Uint32,
        Pointer<Uint8>,
        Uint32,
        Uint32,
        IntPtr,
      ),
      int Function(Pointer<Utf16>, int, int, Pointer<Uint8>, int, int, int)
    >('CreateFileW');
final _spawn = _WindowsJob._dll
    .lookupFunction<
      Int32 Function(
        Pointer<Utf16>,
        Pointer<Utf16>,
        IntPtr,
        IntPtr,
        Int32,
        Uint32,
        IntPtr,
        Pointer<Utf16>,
        Pointer<Uint8>,
        Pointer<Uint8>,
      ),
      int Function(
        Pointer<Utf16>,
        Pointer<Utf16>,
        int,
        int,
        int,
        int,
        int,
        Pointer<Utf16>,
        Pointer<Uint8>,
        Pointer<Uint8>,
      )
    >('CreateProcessW');
final _resume = _WindowsJob._dll
    .lookupFunction<Uint32 Function(IntPtr), int Function(int)>('ResumeThread');
final _wait = _WindowsJob._dll
    .lookupFunction<Uint32 Function(IntPtr, Uint32), int Function(int, int)>(
      'WaitForSingleObject',
    );
final _code = _WindowsJob._dll
    .lookupFunction<
      Int32 Function(IntPtr, Pointer<Uint32>),
      int Function(int, Pointer<Uint32>)
    >('GetExitCodeProcess');
final _stop = _WindowsJob._dll
    .lookupFunction<Int32 Function(IntPtr, Uint32), int Function(int, int)>(
      'TerminateProcess',
    );
final _lastError = _WindowsJob._dll
    .lookupFunction<Uint32 Function(), int Function()>('GetLastError');

String _quote(String a) {
  if (a.contains('"') || a.contains('\x00')) {
    throw const RecognitionFailure('process', '文件路径无效');
  }
  final trailing = a.length - a.replaceFirst(RegExp(r'\\+$'), '').length;
  return '"$a${'\\' * trailing}"';
}

Future<void> _runIsolated(
  String executable,
  List<String> args,
  Directory cwd,
  String label,
  StopToken token,
  Duration timeout,
  void Function(int)? started,
) async {
  if (sizeOf<IntPtr>() != 8) {
    throw const RecognitionFailure('process', '仅支持 Windows x64');
  }
  final job = _WindowsJob();
  final watch = Stopwatch()..start();
  final log = File('${cwd.absolute.path}/$label.log');
  final arena = Arena();
  final handles = <int>[];
  int process = 0;
  bool finished = false;
  void kill() {
    job.close();
    if (process != 0 && !finished) _stop(process, 1);
  }

  try {
    // SECURITY_ATTRIBUTES, STARTUPINFOW and PROCESS_INFORMATION on Win64.
    final sa = arena<Uint8>(24);
    sa.cast<Uint32>()[0] = 24;
    sa.cast<Uint32>()[4] = 1;
    int open(String path, int access, int disposition) {
      final file = _fileHandle(
        path.toNativeUtf16(allocator: arena),
        access,
        3,
        sa,
        disposition,
        0x80,
        0,
      );
      if (file == -1) {
        throw RecognitionFailure('process', '打开 $label 句柄失败 (${_lastError()})');
      }
      handles.add(file);
      return file;
    }

    final si = arena<Uint8>(104);
    final pi = arena<Uint8>(24);
    si.cast<Uint32>()[0] = 104;
    si.cast<Uint32>()[15] = 0x100; // STARTF_USESTDHANDLES
    si.cast<IntPtr>()[10] = open('NUL', 0x80000000, 3);
    final output = open(log.path, 0x40000000, 2);
    si.cast<IntPtr>()[11] = output;
    si.cast<IntPtr>()[12] = output;
    final command = [executable, ...args].map(_quote).join(' ');
    // No shell, create suspended and attach to a kill-on-close job before running.
    if (_spawn(
          executable.toNativeUtf16(allocator: arena),
          command.toNativeUtf16(allocator: arena),
          0,
          0,
          1,
          0x08000004,
          0,
          cwd.absolute.path.toNativeUtf16(allocator: arena),
          si,
          pi,
        ) ==
        0) {
      throw RecognitionFailure('missing', '启动 $label 失败 (${_lastError()})');
    }
    process = pi.cast<IntPtr>()[0];
    final thread = pi.cast<IntPtr>()[1];
    handles.addAll([thread, process]);
    final pid = pi.cast<Uint32>()[4];
    job.attach(pid);
    token.terminate = kill;
    token.check();
    if (_resume(thread) == 0xffffffff) {
      throw RecognitionFailure('process', '启动 $label 失败');
    }
    started?.call(pid);
    bool expired = false;
    while (true) {
      final status = _wait(process, 0);
      if (status == 0) break;
      if (status != 258) {
        throw RecognitionFailure('process', '等待 $label 进程失败');
      }
      if (watch.elapsed > timeout) {
        expired = true;
        kill();
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    final result = arena<Uint32>();
    if (_code(process, result) == 0) {
      throw RecognitionFailure('process', '读取 $label 退出码失败');
    }
    finished = true;
    job.close();
    _WindowsJob._close(output);
    handles.remove(output);
    await log.writeAsString(
      '\npid=$pid exit=${result.value} elapsedMs=${watch.elapsedMilliseconds} timeout=$expired cancelled=${token.cancelled} appContainer=true\n',
      mode: FileMode.append,
    );
    token.check();
    if (expired) {
      throw RecognitionFailure('timeout', '$label 超过 ${timeout.inSeconds} 秒');
    }
    if (result.value != 0) {
      throw RecognitionFailure('engine', '$label 执行失败（退出码 ${result.value}）');
    }
  } finally {
    token.terminate = null;
    kill();
    for (final h in handles) {
      _WindowsJob._close(h);
    }
    arena.releaseAll();
  }
}
