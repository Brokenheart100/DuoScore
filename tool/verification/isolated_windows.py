"""Run the offline regression in a new capability-free Windows AppContainer."""
import ctypes as c
import ctypes.wintypes as w
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import uuid

P = c.c_void_p
kernel = c.WinDLL("kernel32", use_last_error=True)
userenv = c.WinDLL("userenv", use_last_error=True)
security = c.WinDLL("advapi32", use_last_error=True)


class Startup(c.Structure):
    _fields_ = [("cb", w.DWORD), ("reserved", P), ("desktop", P), ("title", P),
                ("fields", w.DWORD*8), ("show", w.WORD), ("size", w.WORD),
                ("buf", P), ("stdin", P), ("stdout", P), ("stderr", P), ("attrs", P)]


class Info(c.Structure):
    _fields_ = [("process", P), ("thread", P), ("pid", w.DWORD), ("tid", w.DWORD)]


class Caps(c.Structure):
    _fields_ = [("sid", P), ("capabilities", P), ("count", w.DWORD), ("reserved", w.DWORD)]


def check(ok):
    if not ok:
        raise c.WinError(c.get_last_error())


def launch(root, sid, port):
    info = Info()
    si = Startup()
    si.cb = c.sizeof(si)
    assert si.cb == 112 and c.sizeof(P) == 8
    size = c.c_size_t()
    kernel.InitializeProcThreadAttributeList(None, 1, 0, c.byref(size))
    buf = c.create_string_buffer(size.value)
    check(kernel.InitializeProcThreadAttributeList(buf, 1, 0, c.byref(size)))
    try:
        si.attrs = c.addressof(buf)
        caps = Caps(sid, None, 0, 0)
        check(kernel.UpdateProcThreadAttribute(buf, 0, 0x20009, c.byref(caps), c.sizeof(caps), None, None))
        py = str(root/"python/python.exe")
        cmd = c.create_unicode_buffer(subprocess.list2cmdline([py, "-I", "probe.py", str(port)]))
        check(kernel.CreateProcessW(py, cmd, None, None, False, 0x08080000,
                                    None, str(root), c.byref(si), c.byref(info)))
        kernel.CloseHandle(P(info.thread))
        try:
            token = P()
            check(security.OpenProcessToken(P(info.process), 8, c.byref(token)))
            try:
                value, used = w.DWORD(), w.DWORD()
                check(security.GetTokenInformation(token, 29, c.byref(value), 4, c.byref(used)))
                if value.value != 1:
                    raise RuntimeError("AppContainer missing")
                print("AppContainer verified, 0 capabilities, pid", info.pid, flush=True)
            finally:
                kernel.CloseHandle(token)
            while kernel.WaitForSingleObject(P(info.process), 1000) == 258:
                pass
            code = w.DWORD()
            check(kernel.GetExitCodeProcess(P(info.process), c.byref(code)))
            return code.value
        finally:
            kernel.CloseHandle(P(info.process))
    finally:
        kernel.DeleteProcThreadAttributeList(buf)


def run(root):
    name = "DuoScore.Regression." + uuid.uuid4().hex
    sid = P()
    hr = userenv.CreateAppContainerProfile(name, name, name, None, 0, c.byref(sid))
    if hr != 0:
        raise OSError(hex(hr & 0xffffffff))
    try:
        label = w.LPWSTR()
        check(security.ConvertSidToStringSidW(sid, c.byref(label)))
        principal = "*" + label.value
        kernel.LocalFree(label)
        subprocess.run(["icacls", str(root), "/grant", principal + ":(OI)(CI)M"], check=True)
        try:
            with socket.socket() as listener:
                listener.bind(("127.0.0.1", 0))
                listener.listen()
                port = listener.getsockname()[1]
                with socket.create_connection(("127.0.0.1",port), timeout=3):
                    listener.accept()[0].close()
                print("Host TCP positive control OK", port, flush=True)
                # Keep the JDK real-path walk inside the sandbox, without
                # granting permissions on any parent of the working tree.
                drive=next(ch+":" for ch in "YXWVUTSRQP" if not (kernel.GetLogicalDrives() & (1 << (ord(ch)-65))))
                subprocess.run(["subst.exe",drive,str(root)],check=True)
                try:
                    print("Temporary sandbox drive",drive,flush=True)
                    return launch(Path(drive+chr(92)),sid,port)
                finally:
                    if Path(drive+chr(92)).samefile(root):
                        subprocess.run(["subst.exe",drive,"/d"],check=True)
        finally:
            subprocess.run(["icacls", str(root), "/remove:g", principal], check=True)
    finally:
        security.FreeSid(sid)
        hr = userenv.DeleteAppContainerProfile(name)
        if hr != 0:
            print("Profile cleanup failed", name, hex(hr & 0xffffffff), flush=True)


def prepare(root, task):
    if root.exists():
        raise FileExistsError(root)
    root.mkdir(parents=True)
    py = Path(sys.executable).parent
    dst = root/"python"
    dst.mkdir()
    for name in ["python.exe", "python3.dll", f"python3{sys.version_info.minor}.dll"]:
        shutil.copy2(py/name, dst/name)
    for f in py.glob("vcruntime*.dll"):
        shutil.copy2(f, dst/f.name)
    shutil.copytree(py/"DLLs", dst/"DLLs")
    shutil.copytree(py/"Lib",dst/"Lib",ignore=shutil.ignore_patterns("site-packages","__pycache__","test","idlelib","ensurepip"))
    for f in (py/"Lib/site-packages").glob("pymupdf*"):
        if f.name == "pymupdf" or f.name.startswith("pymupdf-"):
            shutil.copytree(f,dst/"Lib/site-packages"/f.name)
    (root/"tmp").mkdir()
    shutil.copytree(Path(os.environ["AUDIVERIS_HOME"])/"app",root/"omr/app")
    shutil.copytree(Path(os.environ["JAVA_HOME"]),root/"jdk")
    shutil.copytree("assets/omr",root/"assets/omr")
    (root/"test/fixtures/p0").mkdir(parents=True)
    for page in Path("test/fixtures/p0").glob("*.pdf"):
        shutil.copy2(page,root/"test/fixtures/p0"/page.name)
    if task in ("window","scroll"):
        return
    sdk=Path(shutil.which("flutter")).parent/"cache/dart-sdk"
    shutil.copy2(sdk/"bin/dartvm.exe",root/"dartvm.exe")
    if task.startswith(("queue","long","abc")):
        shutil.copy2(".dart_tool/lib/sqlite3.dll",root/"sqlite3.dll")
        mapping={"format-version":[1,0,0],"native-assets":{"windows_x64":{
            "package:sqlite3/src/ffi/libsqlite3.g.dart":["relative","sqlite3.dll"]}}}
        (root/"native_assets.yaml").write_text(json.dumps(mapping))
        if task.startswith(("long","abc")):
            shutil.copy2(sdk/"bin/dartaotruntime.exe",root/"runner.exe")
            subprocess.run([sdk/"bin/dartaotruntime.exe",sdk/"bin/snapshots/gen_kernel_aot.dart.snapshot",
                "--aot","--tfa","--platform",sdk/"lib/_internal/vm_platform_product.dill",
                "-Ddart.vm.product=true","--packages",".dart_tool/package_config.json",
                "--native-assets",root/"native_assets.yaml","--link-platform","-o",root/"long.dill",
                "tool/verification/p7_roundtrip.dart" if task=="abc" else "tool/verification/p8_long.dart"],check=True)
            subprocess.run([sdk/"bin/utils/gen_snapshot.exe","--snapshot_kind=app-aot-elf",
                            "--elf="+str(root/"long.so"),root/"long.dill"],check=True)
            return
        subprocess.run([sdk/"bin/dartaotruntime.exe", sdk/"bin/snapshots/gen_kernel_aot.dart.snapshot",
            "--platform", sdk/"lib/_internal/vm_platform_strong.dill","--packages",".dart_tool/package_config.json",
            "--native-assets",root/"native_assets.yaml","--link-platform","-o",root/"queue.dill",
            "tool/verification/p2_offline.dart"],check=True)
    else:
        subprocess.run([sdk/"bin/dart.exe","compile","kernel","tool/verification/p2_cold.dart",
                        "-o",root/"cold.dill"],check=True)


if __name__=="__main__":
    import re
    task=sys.argv[1]
    if not re.fullmatch(r'(cold|queue)[0-9]+',task):
        raise ValueError("Use cold or queue with a numeric run id")
    root=Path('artifacts/verification/P2').resolve()/('sandbox-'+task)
    prepare(root, task)
    (root/"task.txt").write_text(task)
    shutil.copy2(Path(__file__).with_name("offline_probe.py"),root/"probe.py")
    sys.exit(run(root))
