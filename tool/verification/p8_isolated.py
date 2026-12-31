"""Stage independent Windows application containers with no network capabilities."""
from pathlib import Path
import sys
import shutil
import threading
import time
import psutil
import csv
import isolated_windows as windows


def stage(folder, kind):
    if kind in ('scroll','migrate','smoke'):
        folder.mkdir(parents=True)
        (folder/'tmp').mkdir()
        shutil.copytree(folder.parent/'engine/python',folder/'python')
    else:
        windows.prepare(folder,kind)
    if kind=='smoke':
        from zipfile import ZipFile
        from p7_release import digest
        import json
        bundle=folder.parent/'DuoScore-P8-Windows-x64.zip'
        expected=json.loads((folder.parent/'package.json').read_text())
        assert digest(bundle)==expected['sha256']
        with ZipFile(bundle) as z:
            z.extractall(folder/'app')
        for file, sha in expected['files'].items():
            assert digest(folder/'app'/file)==sha
        shutil.copy2('artifacts/verification/P7/H/H.duoscore', folder/'H.duoscore')
        shutil.copy2(Path(__file__).with_name('p8_ui_probe.py'),folder/'probe.py')
        (folder/'task.txt').write_text(kind)
        return
    if kind=='queueMissing':
        # Alter only this dedicated copy of the engine.
        from zipfile import ZipFile
        jar=folder/'omr/app/audiveris.jar'
        with ZipFile(jar) as src, ZipFile(jar.with_suffix('.tmp'),'w') as dst:
            for f in src.infolist():
                if f.filename != 'res/Primus.ttf':
                    dst.writestr(f,src.read(f))
        jar.with_suffix('.tmp').replace(jar)
    if kind=='abc':
        import fontTools
        shutil.copytree(Path(fontTools.__file__).parent,folder/'python/Lib/site-packages/fontTools')
    if kind in ('window','scroll','migrate'):
        (folder/'task.txt').write_text(kind)
        app=folder/'app'
        shutil.copytree(folder.parent/'qa-reader',app)
        shutil.copy2('test/fixtures/p8/G.pdf',app/'G.pdf')
        if kind in ('window','migrate'):
            shutil.copy2('artifacts/verification/P7/H/H.duoscore',app/'H.duoscore')
        else:
            shutil.copy2(folder.parent/'G.duoscore',app/'G.duoscore')
        if kind=='migrate':
            from p8_migrations import prepare
            prepare(app)
        shutil.copy2(Path(__file__).with_name('p8_ui_probe.py'),folder/'probe.py')
        return
    (folder/'task.txt').write_text(kind)
    (folder/'p8.flag').touch()
    shutil.copy2(Path(__file__).with_name("offline_probe.py"),folder/"probe.py")


def monitor(root,stop):
    while not stop.wait(.25) and not (root/'isolate.pid').exists():
        pass
    if stop.is_set():
        return
    parent=psutil.Process(int((root/'isolate.pid').read_text()))
    observed={}
    closed=False
    with (root/'private.csv').open('w',newline='') as out:
        csvout=csv.writer(out)
        csvout.writerow(['time','pid','name','privateBytes'])
        while not stop.is_set():
            try:
                children=parent.children(recursive=True)
            except psutil.NoSuchProcess:
                break
            for child in children:
                try:
                    csvout.writerow([time.time(),child.pid,child.name(),child.memory_info().private])
                    observed[child.pid]=child
                    if (not closed and (root/'task.txt').read_text()=='smoke'
                        and child.name()=='duoscore.exe' and time.time()-child.create_time()>10):
                        import ctypes
                        from ctypes import wintypes as wt
                        user=ctypes.WinDLL('user32')
                        @ctypes.WINFUNCTYPE(wt.BOOL,wt.HWND,wt.LPARAM)
                        def close_window(hwnd, data):
                            nonlocal closed
                            owner=wt.DWORD()
                            user.GetWindowThreadProcessId(hwnd,ctypes.byref(owner))
                            if owner.value==child.pid and user.IsWindowVisible(hwnd):
                                closed=bool(user.PostMessageW(hwnd,0x10,0,0))
                                if closed:
                                    return False
                            return True
                        user.EnumWindows(close_window,0)
                except (psutil.NoSuchProcess,psutil.AccessDenied):
                    pass
            out.flush()
            stop.wait(.25)
    time.sleep(.5)
    (root/'remaining.txt').write_text(str([pid for pid,proc in observed.items() if proc.is_running()]))


if __name__ == "__main__":
    kind=sys.argv[1]
    if kind not in ("cold","queue","long","window","scroll","migrate","abc","queueMissing","smoke"):
        raise ValueError(kind)
    folder=Path(sys.argv[2]).resolve()/{"window":"engine","scroll":"performance"}.get(kind,kind)
    stage(folder,kind)
    if kind=="long":
        for f in ["G.pdf","G.json"]:
            shutil.copy2(Path("test/fixtures/p8")/f,folder/f)
    stop=threading.Event()
    thread=threading.Thread(target=monitor,args=(folder,stop))
    thread.start()
    try:
        sys.exit(windows.run(folder))
    finally:
        stop.set()
        thread.join()
