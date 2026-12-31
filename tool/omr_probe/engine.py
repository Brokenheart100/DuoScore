"""P0: process-level isolation and symbol extraction. No reference data in this module."""

import csv
import hashlib
import json
import os
import subprocess
import time
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from pathlib import Path
from statistics import mean

import numpy as np
import pymupdf as pdf

HERE = Path(__file__).resolve().parent
CONFIG = json.loads((HERE / "policy.json").read_text())
FAMILIES = CONFIG["families"]


def sha(b):
    return hashlib.sha256(b).hexdigest()


def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=1, ensure_ascii=False, allow_nan=False), encoding="utf-8")


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def java():
    home = Path(os.environ["AUDIVERIS_HOME"])
    jdk = Path(os.environ["JAVA_HOME"]) / "bin"
    cp = os.pathsep.join([str(Path("artifacts/classes").resolve()), str(home / "app/*")])
    return [
        str(jdk / "java.exe"),
        "-Xmx1500m",
        "-XX:ActiveProcessorCount=4",
        "--enable-native-access=ALL-UNNAMED",
        "--add-exports=java.desktop/sun.awt.image=ALL-UNNAMED",
        "-Dfile.encoding=UTF-8",
        "-cp",
        cp,
    ]


def compile_adapter(out):
    args = java()
    subprocess.run(
        [
            str(Path(args[0]).with_name("javac.exe")),
            "-cp",
            args[-1],
            "-d",
            "artifacts/classes",
            str(HERE / "Extract.java"),
        ],
        check=True,
    )
    version = subprocess.check_output(args + ["Audiveris", "-version"], stderr=subprocess.STDOUT).decode(
        "utf-8", "replace"
    )
    glyphs = subprocess.check_output(args + ["Extract"]).decode("utf-8", "replace")
    engine = sha((Path(os.environ["AUDIVERIS_HOME"]) / "app/audiveris.jar").read_bytes())
    info = dict(
        version=version,
        jar=engine,
        primus=glyphs,
        adapter=sha((HERE / "Extract.java").read_bytes()),
        policy=CONFIG,
        selector=sha(Path(__file__).read_bytes()),
        policyHash=sha(json.dumps(CONFIG, sort_keys=True).encode()),
    )
    save(out / "environment.json", info)
    return sha(json.dumps(info | {"primus": glyphs[glyphs.find("NOTEHEAD_BLACK") :]}).encode())


def hints(page):
    matches = Counter()
    for span in page.get_texttrace():
        name = span["font"].split("+")[-1].casefold()
        for family in FAMILIES:
            if name in {family.lower(), family.lower() + "-regular"}:
                matches[family] += sum(
                    code in (0xE0A2, 0xE0A3, 0xE0A4, 0xF0AF, 0xF0B0, 0xF0B1)
                    for code, *_ in span["chars"]
                )
    return {k: v for k, v in matches.items() if v}


def prepare(source, number, dst, scale):
    with pdf.open(source) as doc:
        page = doc[number - 1]
        try:
            evidence = hints(page)
        except (ValueError, RuntimeError):
            evidence = {}
        pix = page.get_pixmap(matrix=pdf.Matrix(scale, scale), colorspace=pdf.csGRAY, alpha=False)
        bitmap = pix.tobytes("png")
        # Only short-circuit known empty / text-only pages. Absence of font names is not absence of music.
        ink = np.frombuffer(pix.samples, np.uint8).reshape(pix.height, pix.width) < 180
        blank = not ink.any() or (
            not evidence
            and not page.get_images()
            and not page.get_drawings()
            and len(page.get_text()) < 100
            and ink.sum() < ink.size * 0.006
            and not page.get_xobjects()
        )
        meta = dict(
            source=str(source.resolve()),
            sha256=sha(source.read_bytes()),
            page=number,
            size=list(page.rect)[2:],
            crop=list(page.cropbox),
            rotation=page.rotation,
            scale=scale,
            pixels=[pix.width, pix.height],
            origin=[pix.x, pix.y],
            image=sha(bitmap),
            fonts=evidence,
            blank=bool(blank),
        )
    dst.mkdir(parents=True, exist_ok=True)
    (dst / "input.png").write_bytes(bitmap)
    save(dst / "page.json", meta)
    return meta


def read_notes(tsv, meta):
    with tsv.open(encoding="utf8") as f:
        effective, _ = next(f).strip().split("\t")
        rows = list(csv.DictReader(f, delimiter="\t"))
    for n in rows:
        for k in ["staff", "system", "voice", "chord", "octave", "alter", "spacing", "stem", "rhythm"]:
            n[k] = int(n[k]) if n[k] else None
        for k in ["grade", "line"]:
            n[k] = float(n[k]) if n[k] else None
        x, y, w, h = [int(n.pop(k)) for k in ("x", "y", "w", "h")]
        n["raw"] = [x, y, w, h]
        s = meta["scale"]
        x += meta["origin"][0]
        y += meta["origin"][1]
        n.update(
            x=(x + w / 2) / s, y=(y + h / 2) / s, box=[x / s, y / s, w / s, h / s], page=meta["page"]
        )
        n["pitch"] = None
        if n["step"] and n["octave"] is not None and n["alter"] is not None:
            n["pitch"] = (
                n["step"] + ("#" * max(n["alter"], 0)) + ("b" * max(-n["alter"], 0)) + str(n["octave"])
            )
        n["unknown"] = [k for k in ["staff", "chord", "measure", "pitch", "voice"] if n[k] in (None, "")]
    return effective, rows


def score(rows, cfg):
    if not rows:
        return 0, {}, False
    linked = [r for r in rows if "WHOLE" not in r["shape"]]
    grades = [r["grade"] for r in rows if r["grade"] is not None]
    grid = [max(0, 1 - abs(r["line"] - round(r["line"])) * 2) for r in rows if r["line"] is not None]
    rhythm = [r["rhythm"] for r in rows if r["rhythm"] is not None]
    count = len(rows)
    quality = {
        "grade": mean(grades) if grades else None,
        "grid": mean(grid) if grid else None,
        "link": mean(int(bool(r["chord"] and r["stem"])) for r in linked) if linked else None,
        "rhythm": mean(rhythm) if rhythm else None,
    }
    glyphs = [r["glyph"] for r in rows if r["glyph"]]
    quality.update(
        duplicate=(len(glyphs) - len(set(glyphs))) / count,
        orphan=sum(r["pitch"] is None or not r["staff"] for r in rows) / count,
        gap=1 - len(rhythm) / count,
    )
    weights = {k: v for k, v in cfg["weights"].items() if quality[k] is not None}
    base = sum(v * quality[k] for k, v in weights.items()) / sum(weights.values()) if weights else 0
    value = base - sum(v * quality[k] for k, v in cfg["penalties"].items())
    return (
        round(value, 8),
        quality,
        len(weights) == 4 and count >= 8 and min(len(grades), len(grid), len(rhythm)) >= count * 0.95,
    )


def run_engine(folder, face, meta, cfg):
    out = folder / face
    out.mkdir(parents=True, exist_ok=False)
    img = out / "sheet.png"
    img.write_bytes((folder / "input.png").read_bytes())
    command = java() + [
        "Audiveris",
        "-batch",
        "-transcribe",
        "-export",
        "-run",
        "Extract",
        "-constant",
        "org.audiveris.omr.ui.symbol.MusicFont.defaultMusicFamily=" + face,
        "-output",
        str(out.resolve()),
        "--",
        str(img.resolve()),
    ]
    save(out / "command.json", command)
    start = time.perf_counter()
    result = {"request": face, "effective": None, "notes": [], "error": None}
    try:
        with (out / "engine.log").open("wb") as log:
            subprocess.run(
                command, stdout=log, stderr=subprocess.STDOUT, timeout=cfg["timeout"], check=True
            )
        family, notes = read_notes(out / "sheet.png.tsv", meta)
        result["effective"] = family
        if family != face:
            raise ValueError("font mismatch")
        with zipfile.ZipFile(out / "sheet.omr") as z:
            root = ET.fromstring(z.read("sheet#1/sheet#1.xml"))
        boxes = {
            h.get("id"): [int(h.find("bounds").get(k)) for k in ("x", "y", "w", "h")]
            for h in root.iter("head")
            if h.find("bounds") is not None
        }
        result["omrHeads"] = len(boxes)
        result["omrAgreements"] = sum(boxes.get(n["id"]) == n["raw"] for n in notes)
        if not notes:
            raise ValueError("no noteheads")
        result["notes"] = notes
    except (
        OSError,
        ValueError,
        subprocess.SubprocessError,
        zipfile.BadZipFile,
        ET.ParseError,
        KeyError,
        StopIteration,
    ) as err:
        result["error"] = str(err) or type(err).__name__
    result["seconds"] = round(time.perf_counter() - start, 3)
    save(out / "raw.json", result)
    return result


def choose(meta, runner, mode="auto", override=None, cfg=CONFIG, stop=lambda: False):
    mode = override or mode
    if mode not in ["auto", *FAMILIES]:
        raise ValueError(mode)
    decision = dict(
        mode=mode, selected=None, status="failed", reason="no-valid-template", trials=[], notes=[]
    )
    if meta["blank"]:
        return decision | dict(status="blank", reason="no-music")
    hint = next(iter(meta["fonts"])) if len(meta["fonts"]) == 1 else None
    order = sorted(FAMILIES, key=lambda f: f != hint) if mode == "auto" else [mode]
    usable = []
    for face in order:
        if stop():
            return decision | dict(status="cancelled", reason="cancelled")
        t = runner(face)
        if stop():
            return decision | dict(status="cancelled", reason="cancelled")
        val, details, enough = score(t["notes"], cfg)
        t = t | dict(score=val, parts=details, enough=enough)
        decision["trials"].append({k: v for k, v in t.items() if k != "notes"})
        if t["error"] or t["effective"] != face or val < cfg["minimum"]:
            continue
        usable.append(t)
        if (
            hint == face
            and val >= cfg["early"]
            and enough
            and not details["duplicate"]
            and not details["orphan"]
        ):
            break
    if not usable:
        return decision
    usable.sort(key=lambda t: -t["score"])
    top = usable[0]
    reasons = []
    if len(usable) > 1 and top["score"] - usable[1]["score"] <= cfg["tie"]:
        reasons.append("tie")
    if len(usable) != len(decision["trials"]):
        reasons.append("partial")
    if top["score"] < cfg["early"] or not top["enough"]:
        reasons.append("weak")
    source = "manual" if mode != "auto" else "font-hint" if len(decision["trials"]) == 1 else "ranked"
    return decision | dict(
        selected=top["effective"],
        status="review" if reasons else "ok",
        reason="+".join([source, *reasons]),
        notes=top["notes"],
    )


def recognize(
    source, number, dst, mode, identity, override=None, cache=None, cfg=CONFIG, stop=lambda: False
):
    start = time.perf_counter()
    meta = prepare(source, number, dst, cfg["scale"])
    key = sha(json.dumps([meta["sha256"], number, meta["image"], identity, cfg["scale"]]).encode())

    def runner(face):
        path = cache / key / (face + ".json") if cache else None
        if path and path.exists():
            return load(path) | dict(hit=True)
        t = run_engine(dst, face, meta, cfg)
        if path and not t["error"] and not stop():
            save(path, t)
        return t | dict(hit=False)

    result = choose(meta, runner, mode, override, cfg, stop)
    result.update(
        meta=meta,
        identity=identity,
        policy=sha(json.dumps(cfg, sort_keys=True).encode()),
        seconds=round(time.perf_counter() - start, 3),
    )
    save(dst / "result.json", result)
    return result
