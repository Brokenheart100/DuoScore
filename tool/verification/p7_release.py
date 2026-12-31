"""Check a completed P7 verification directory and package the release build."""
import hashlib
import json
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

release = Path("build/windows/x64/runner/Release")
original = Path("test/fixtures/p1/混合 旋转.pdf")


def digest(path):
    with path.open("rb") as data:
        return hashlib.file_digest(data, "sha256").hexdigest()


def check_project(path):
    with ZipFile(path) as package:
        assert package.testzip() is None
        header = json.loads(package.read("manifest.json"))
        members = header["files"]
        assert set(package.namelist()) == {*members, "manifest.json"}
        assert members["source/original.pdf"] == header["sha256"]
        for name, expected in members.items():
            data = package.read(name)
            assert hashlib.sha256(data).hexdigest() == expected
            if name.endswith(".json"):
                assert b"workspace_id" not in data
                assert b":\\\\" not in data
                assert b"page_masks" not in data
        return {"pages": header["pages"], "revision": header["revision"],
                "source": header["sha256"], "members": len(members) + 1}


def main():
    run = Path(sys.argv[1])
    target = run.parent / "DuoScore-P7-Windows-x64.zip"
    files = {f.relative_to(release).as_posix(): f for f in release.rglob("*") if f.is_file()}
    scripts = "data/flutter_assets/assets/omr/"
    required = {"duoscore.exe", "sqlite3.dll", "flutter_windows.dll",
                "file_selector_windows_plugin.dll", "pdfium.dll", "data/app.so",
                scripts + "DuoExtract.java", scripts + "prepare_page.py",
                scripts + "export_pdf.py"}
    assert required <= files.keys(), required - files.keys()
    for name in files:
        assert not name.lower().endswith((".pdf", ".sqlite", ".db", ".duoscore",
                                         ".log", ".pyc", ".bak", ".pdb"))
    for script in ("DuoExtract.java", "prepare_page.py", "export_pdf.py"):
        assert digest(files[scripts + script]) == digest(Path("assets/omr") / script)
    assert digest(run / "schema_v7.json") == digest(Path("drift_schemas/schema_v7.json"))
    geometry = json.loads((run / "geometry.json").read_text())
    assert geometry["originalSha256"] == digest(original)
    archives = sorted(run.glob("**/*.duoscore"))
    assert archives
    summaries = {p.relative_to(run).as_posix(): check_project(p) for p in archives}
    assert summaries["H/H.duoscore"]["source"] == digest(Path("test/fixtures/p0/mixed-book.pdf"))
    with ZipFile(target, "w", compression=ZIP_DEFLATED) as bundle:
        for name, path in sorted(files.items()):
            bundle.write(path, name)
    with ZipFile(target) as bundle:
        assert bundle.testzip() is None
        assert set(bundle.namelist()) == set(files)
        for name, path in files.items():
            assert hashlib.sha256(bundle.read(name)).hexdigest() == digest(path)
    evidence = [original, run/"D.pdf", run/"partial.pdf", run/"printed.pdf", target,
                run/"schema_v7.json", *archives]
    evidence.extend(sorted((run/"ABC").glob("*.pdf")))
    output = {"suite":run.name, "sha256":{str(p):digest(p) for p in evidence},
              "release":{n:digest(p) for n,p in files.items()}, "projects":summaries}
    (run.parent / "hashes.json").write_text(
        json.dumps(output, ensure_ascii=False, indent=2), encoding="utf8")
    print(len(files), "release files,", len(archives), "projects, SHA-256", digest(target))


if __name__ == "__main__":
    main()
