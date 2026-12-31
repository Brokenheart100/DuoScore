"""Generate original sight-reading exercises, plus an independent drawing ledger."""

import hashlib
import io
import json
import os
import random
import sys
import zipfile
from pathlib import Path

import cv2
import numpy as np
import pymupdf as pdf
from fontTools.pens.boundsPen import BoundsPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._c_m_a_p import CmapSubtable

ROOT = Path("test/fixtures/p0")
FONTS = ("Bravura", "Leland", "Primus")
S = 6


def SHA(data):
    return hashlib.sha256(data).hexdigest()


def resources():
    metrics, fonts = {}, {}
    with zipfile.ZipFile(Path(os.environ["AUDIVERIS_HOME"]) / "app/audiveris.jar") as jar:
        for name in FONTS:
            raw = jar.read("res/" + name + (".ttf" if name == "Primus" else ".otf"))
            tt = TTFont(io.BytesIO(raw))
            codes = [0xE0A4, 0xE0A3, 0xE0A2]
            if name == "Primus":
                # Windows symbol encoding. Expose the original outlines to MuPDF as Unicode.
                table = CmapSubtable.newSubtable(4)
                table.platformID, table.platEncID, table.language = 3, 1, 0
                original = next(t for t in tt["cmap"].tables if t.platformID == 3).cmap
                table.cmap = dict(zip(codes, [original[c] for c in (61617, 61616, 61615)], strict=False))
                tt["cmap"].tables.append(table)
                stream = io.BytesIO()
                tt.save(stream)
                fonts[name] = stream.getvalue()
            else:
                fonts[name] = raw
            gs = tt.getGlyphSet()
            metrics[name] = {"source": SHA(raw), "heads": {}}
            for duration, code in zip((1, 2, 4), codes, strict=False):
                glyph = tt.getBestCmap()[code]
                pen = BoundsPen(gs)
                gs[glyph].draw(pen)
                metrics[name]["heads"][duration] = (glyph, code, pen.bounds)
    return fonts, metrics


def exercise(seed, face, kind):
    rng = random.Random(seed)
    doc = pdf.open()
    p = doc.new_page(width=600, height=800)
    notes = []
    dual = kind in ("piano", "dense")
    dense = kind == "dense"
    rows = 4 if dual else 7

    def symbol(x, y, code, f="Bravura", size=4 * S):
        p.insert_font(fontname=f, fontbuffer=fonts[f])
        p.insert_text((x, y), chr(code), fontsize=size, fontname=f)

    def line(x, y, u, v, w=0.62):
        p.draw_line((x, y), (u, v), width=w)

    def clef(y, upper, x=40, small=False):
        symbol(
            x, y + (3 if upper else 1) * S, 0xE050 if upper else 0xE062, size=S * (3.2 if small else 4)
        )

    def head(x, y, step, duration, staff, upper, group, tag):
        f = face if face != "mixed" else FONTS[len(notes) % 3]
        glyph, code, bounds = metrics[f]["heads"][duration]
        left, _, right, _ = bounds
        half = (right - left) * 2 * S / 1000
        cy = y + (4 - step / 2) * S
        if step in (-2, 10):
            line(x - 6, cy, x + 6, cy, 0.85)
        symbol(x - (left + right) * 2 * S / 1000, cy, code, f)
        val = (30 if upper else 18) + step  # C0=0; bottom lines E4 and G2
        notes.append(
            dict(
                id=len(notes) + 1,
                staff=staff,
                x=x,
                y=cy,
                s=S,
                pitch="CDEFGAB"[val % 7] + str(val // 7),
                font=f,
                glyph=glyph,
                group=group,
                tag=tag,
                step=step,
                clef="G" if upper else "F",
            )
        )
        return x, cy, half - 0.35

    def stem(h, down, length=21):
        x, y, k = h
        u = x - k if down else x + k
        end = y + (length if down else -length)
        line(u, y, u, end, 0.78)
        return (u, end)

    for r in range(rows):
        top = 65 + r * (185 if dual else 107)
        low = top + (85 if dual else 0)
        for y in [top, low] if dual else [top]:
            for j in range(5):
                line(36, y + S * j, 567, y + S * j)
            clef(y, y == top)
            if not r:
                symbol(61, y + 2 * S, 0xE08A)
        if dual:
            symbol(24, low + 4 * S, 0xE000, size=low + 4 * S - top)
        line(36, top, 36, low + 4 * S)
        for bar in range(4):
            end = 81 + (bar + 1) * 121.5
            line(end, top, end, low + 4 * S, 0.85)
            for part in range(2 if dual else 1):
                staff = 1 + r * (2 if dual else 1) + part
                y = top if part == 0 else low
                upper = not part
                x0 = end - 121.5
                group = f"{r}-{bar}-{part}"
                # One shared beam crossing the two staves.
                if dense and bar == 1 and r == 0 and not part:
                    ends = []
                    for j in range(8):
                        below = j >= 4
                        h = head(
                            x0 + 11 + 14 * j,
                            low if below else top,
                            (6 + j % 3) if below else (j % 3),
                            1,
                            staff + int(below),
                            not below,
                            group,
                            "cross",
                        )
                        ends.append(stem(h, not below, abs(top + 54 - h[1])))
                    line(*ends[0], *ends[-1], 3)
                    continue
                if dense and bar == 1 and r == 0 and part:
                    continue
                if dense and part and bar in (2, 3):
                    upper = bar == 2
                    clef(y, upper, x0 + 3, True)
                    x0 += 15
                if dense and not part and bar == 0:
                    for j in range(8):
                        step = rng.randint(0, 5)
                        h = head(x0 + 11 + 14 * j, y, step, 1, staff, upper, group, "beam")
                        v = stem(h, False, h[1] - y + 10)
                        if j % 4 == 0:
                            start = v
                        if j % 4 == 3:
                            line(*start, *v, 3)
                    symbol(x0 + 3, y + 45, 0xE52C)
                    p.draw_bezier(
                        (x0 + 10, y - 17),
                        (x0 + 25, y - 29),
                        (x0 + 90, y - 29),
                        (x0 + 108, y - 17),
                        width=0.8,
                    )
                    continue
                if dense and not part and bar == 2:
                    for j in range(4):
                        stem(
                            head(
                                x0 + 12 + j * 26, y, rng.randint(6, 9), 1, staff, upper, group, "voices"
                            ),
                            False,
                        )
                    for j in range(2):
                        stem(
                            head(
                                x0 + 12 + j * 52, y, rng.randint(0, 2), 2, staff, upper, group, "voices"
                            ),
                            True,
                        )
                    continue
                durs = (
                    [1, 1, 2]
                    if kind == "font" and bar == 2
                    else [4]
                    if kind == "font" and bar == 3 and r == 0
                    else [1, 1, 1, 1]
                )
                for j, d in enumerate(durs):
                    x = x0 + 12 + sum(durs[:j]) * 25
                    chord = dual and (bar == 3 and (dense or j == 2))
                    a = rng.randint(0, 4 if chord else 8)
                    tag = "chord" if chord else "clef" if dense and part and bar >= 2 else "single"
                    h = head(x, y, a, d, staff, upper, group, tag)
                    if chord:
                        head(x, y, a + 2, d, staff, upper, group, tag)
                        if dense:
                            head(x, y, a + 4, d, staff, upper, group, tag)
                    if d != 4:
                        stem(h, False if chord else a >= 4, 36 if chord else 21)
    return doc, notes


def scan(doc, notes, angle):
    img = doc[0].get_pixmap(matrix=pdf.Matrix(4, 4), colorspace=pdf.csGRAY)
    a = np.frombuffer(img.samples, np.uint8).reshape(img.height, img.width)
    if angle:
        mat = cv2.getRotationMatrix2D((1200, 1600), angle, 1)
        a = cv2.warpAffine(a, mat, (2400, 3200), borderValue=255)
        a = cv2.GaussianBlur(a, (3, 3), 0.7)
        for n in notes:
            x, y = mat @ [n["x"] * 4, n["y"] * 4, 1]
            n.update(x=x / 4, y=y / 4)
    out = pdf.open()
    out.new_page(width=600, height=800).insert_image(
        (0, 0, 600, 800), stream=cv2.imencode(".png", a)[1].tobytes()
    )
    return out


def write(name, doc, notes, seed, category):
    data = doc.tobytes(garbage=4, deflate=True, no_new_id=True)
    (ROOT / (name + ".pdf")).write_bytes(data)
    label = dict(sample=name, seed=seed, group=category, sha256=SHA(data), notes=notes)
    (ROOT / (name + ".json")).write_text(json.dumps(label, indent=1))
    print(name, len(notes))


if __name__ == "__main__":
    ROOT.mkdir(parents=True, exist_ok=True)
    fonts, metrics = resources()
    (ROOT / "glyphs.json").write_text(json.dumps(metrics, indent=2))
    if "dev" in sys.argv:
        for j, f in enumerate(FONTS):
            write(f"dev{j}", *exercise(70 + j, f, "font"), 70 + j, "dev")
        write("dev3", *exercise(73, "Bravura", "dense"), 73, "dev")
        write("dev4", *exercise(74, "Bravura", "single"), 74, "dev")
    else:
        for group, num, kind in [
            ("A1", 2, "single"),
            ("A2", 2, "piano"),
            ("B", 3, "dense"),
            ("C", 2, "single"),
        ]:
            for i in range(num):
                seed = {"A1": 100, "A2": 200, "B": 300, "C": 400}[group] + i
                doc, ns = exercise(seed, FONTS[i % 2], kind)
                if group == "C":
                    write(f"C-base{i}", doc, ns, seed, "reference")
                    doc = scan(doc, ns, [0.48, -0.62][i])
                write(f"{group}-{i + 1}", doc, ns, seed, group)
        multi = pdf.open()
        for j, f in enumerate(FONTS, 1):
            for i in (1, 2):
                seed = 500 + j * 10 + i
                doc, ns = exercise(seed, f, "font")
                write(f"H{j}-{i}", doc, ns, seed, f"H{j}")
                if i == 1:
                    multi.insert_pdf(doc)
                    write(f"H{j}-scan", scan(doc, ns, 0), ns, seed, "Hscan")
        write("mixed-book", multi, [], 0, "edge")
        write("mixed-page", *exercise(601, "mixed", "font"), 601, "edge")
        doc, ns = exercise(602, "Bravura", "single")
        page = scan(doc, ns, 0)
        page[0].insert_text((34, 32), "Exercise")
        write("text-only", page, ns, 602, "edge")
        doc = pdf.open()
        doc.new_page(width=600, height=800).insert_text((50, 70), "DuoScore")
        doc.new_page(width=600, height=800)
        write("empty", doc, [], 0, "edge")
        with pdf.open(ROOT / "H1-2.pdf") as score:
            svg = score[0].get_svg_image(text_as_path=True)
            with pdf.open("svg", svg.encode()) as vector:
                (ROOT / "outline.pdf").write_bytes(vector.convert_to_pdf())
