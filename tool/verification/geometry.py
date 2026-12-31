"""Independent reference checks: PDF operators and a second rasterizer (PDFium)."""

import math
from collections import defaultdict
from pathlib import Path

import cv2
import numpy as np
import pymupdf as fitz
import pypdfium2 as pdfium

from tool.omr_probe.engine import load, prepare, save, sha

FIX = Path("test/fixtures/p0")


def check_pdf(out):
    out.mkdir(exist_ok=True, parents=True)
    src = out / "D-original.pdf"
    dest = out / "D-marked.pdf"
    points = [(15.25, 16.5), (514.75, 16.5), (15.25, 711.5), (514.75, 711.5), (265, 364)]
    with fitz.open() as doc:
        p = doc.new_page(width=612, height=828)
        p.set_cropbox(fitz.Rect(38, 43, 568, 771))
        p.insert_text((30, 62), "DuoScore - calibration | vector PDF", fontsize=16)
        for x, y in points:
            p.draw_circle((x, y), 5, width=0.5)
        doc.save(src)
    before = sha(src.read_bytes())
    meta = prepare(src, 1, out, 4)
    with fitz.open(src) as doc:
        page = doc[0]
        xy = []
        for x, y in points:
            v = [x, y]
            pixels = [q * meta["scale"] - a for q, a in zip(v, meta["origin"], strict=False)]
            reverse = [(q + a) / meta["scale"] for q, a in zip(pixels, meta["origin"], strict=False)]
            point = fitz.Point(*reverse)
            pdf_point = point * ~page.transformation_matrix
            projected = pdf_point * page.transformation_matrix
            xy.append(
                dict(point=v, pixels=pixels, pdf=list(pdf_point), roundtrip=math.dist(v, projected))
            )
            page.draw_circle(projected, 2, color=None, fill=(1, 0, 0), overlay=True)
        doc.save(dest)
    check = pdfium.PdfDocument(dest)
    page = check[0]
    text_page = page.get_textpage()
    text = text_page.get_text_bounded()
    scale = 300 / 72
    raw = page.render(scale=scale)
    img = raw.to_numpy()
    mask = (img[:, :, 2] > 190) & (img[:, :, 1] < 50) & (img[:, :, 0] < 50)
    for row in xy:
        x, y = row["point"]
        left, top = round(x * scale) - 13, round(y * scale) - 13
        ys, xs = np.nonzero(mask[top : top + 26, left : left + 26])
        assert len(xs) > 100
        actual = [float((xs.mean() + left + 0.5) / scale), float((ys.mean() + top + 0.5) / scale)]
        row.update(actual=actual, error=math.dist(row["point"], actual))
    report = dict(
        original=before,
        unchanged=sha(src.read_bytes()) == before,
        crop=meta["crop"],
        reader="PDFium",
        text=text,
        points=xy,
        hasText="DuoScore - calibration" in text,
    )
    save(out / "geometry.json", report)
    assert (
        report["hasText"]
        and report["unchanged"]
        and all(r["roundtrip"] <= 0.1 and r["error"] <= 0.5 for r in xy)
    )
    return report


def audit(key):
    label = load(FIX / (key + ".json"))
    doc = fitz.open(FIX / (key + ".pdf"))
    assert sha((FIX / (key + ".pdf")).read_bytes()) == label["sha256"]
    # Pass 1: independent page operators. Reconstruct the staff, clef and natural note at each origin.
    scan = key.startswith("C-") or key.endswith("-scan")
    base = "C-base" + str(int(key[-1]) - 1) if key.startswith("C-") else key.replace("-scan", "-1")
    original = fitz.open(FIX / (base + ".pdf")) if scan else doc
    p = original[0]
    lines = sorted(
        d["rect"].y0 for d in p.get_drawings() if d["rect"].width > 500 and d["rect"].height == 0
    )
    staves = lines[2::5]
    assert len(lines) == len(staves) * 5
    clefs = defaultdict(list)
    glyphs = []
    for span in p.get_texttrace():
        for code, _idx, (x, y), _bbox in span["chars"]:
            if code in (0xE050, 0xE062):
                sid = min(range(len(staves)), key=lambda k: abs(staves[k] - y))
                clefs[sid].append((x, code))
            elif code in (0xE0A2, 0xE0A3, 0xE0A4):
                glyphs.append((x, y, span["font"], code))
    assert len(glyphs) == len(label["notes"])
    angle = {"C-1": 0.48, "C-2": -0.62}.get(key, 0)
    rot = cv2.getRotationMatrix2D((300, 400), angle, 1)
    # Pass 2: independently rasterize, then inspect the foreground near each expected notehead.
    check = pdfium.PdfDocument(FIX / (key + ".pdf"))
    bitmap = check[0].render(scale=4, grayscale=True)
    img = bitmap.to_numpy().reshape(3200, 2400)
    counts = []
    for (x, y, name, _code), n in zip(glyphs, label["notes"], strict=True):
        sid = min(range(len(staves)), key=lambda k: abs(staves[k] - y))
        active = max(c for c in clefs[sid] if c[0] < x)[1]
        step = round((staves[sid] - y) / 3)
        # Middle lines are B4 and D3.
        pitch = [4, 6] if active == 0xE050 else [3, 1]
        offset = pitch[1] + step
        expected = "CDEFGAB"[offset % 7] + str(pitch[0] + offset // 7)
        assert (sid + 1, expected, name.casefold()) == (n["staff"], n["pitch"], n["font"].casefold()), (
            key,
            n,
            expected,
        )
        u, v = rot @ [x, y, 1]
        assert 2 < n["x"] - u < 5.5 and abs(n["y"] - v) < 0.1
        xx, yy = round(n["x"] * 4), round(n["y"] * 4)
        counts.append(int((img[yy - 12 : yy + 12, xx - 12 : xx + 12] < 160).sum()))
    assert min(counts) > 145, (key, min(counts))
    return {
        "sha256": label["sha256"],
        "heads": len(glyphs),
        "minInk": min(counts),
        "staves": len(staves),
        "fonts": sorted({r[2] for r in glyphs}),
        "ledger": sha((FIX / (key + ".json")).read_bytes()),
    }


def verify(out):
    keys = sorted(p.stem for p in FIX.glob("*.pdf") if p.stem[0] in "ABCH" and "base" not in p.stem)
    records = {k: audit(k) for k in keys}
    assert len(records) == 18
    save(out / "truth-audit.json", records)
    print("PDF operators and raster", len(records), sum(r["heads"] for r in records.values()))
    print(check_pdf(out / "D"))


if __name__ == "__main__":
    import sys

    verify(Path(sys.argv[1]))
