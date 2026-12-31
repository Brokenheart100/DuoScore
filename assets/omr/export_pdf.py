"""Append the committed annotation layer to a private PDF copy."""
import json
import os
import sys
from functools import lru_cache
from pathlib import Path

import pymupdf as pdf


def numbers(values):
    return " ".join(f"{v:.7f}" for v in values)


def curve(start, control, end):
    return [p + (q - p) * 2 / 3 for pt in (start, end)
            for p, q in zip(pt, control)] + list(end)


def strokes(parts, width):
    ops = [f"{width} w"]
    prev = None
    for points in parts:
        if not points:
            prev = None
            continue
        if len(points) == 4:
            points = curve(prev, points[:2], points[2:])
        cmd = "c" if len(points) == 6 else "m" if prev is None else "l"
        ops.append(numbers(points) + " " + cmd)
        prev = points[-2:]
    return " ".join(ops) + " S"


@lru_cache(None)
def font_digit(family, bold, digit):
    from fontTools.ttLib import TTFont
    from fontTools.pens.basePen import BasePen

    class Contours(BasePen):
        def _moveTo(self, pt):
            ops.append(numbers(pt) + " m")

        def _lineTo(self, pt):
            ops.append(numbers(pt) + " l")

        def _curveToOne(self, a, b, c):
            ops.append(numbers(a+b+c) + " c")

        def _closePath(self):
            ops.append("h")

    names = {"Segoe UI": ("segoeui", "segoeuib"), "Georgia": ("georgia", "georgiab"),
             "Consolas": ("consola", "consolab")}
    path = Path(os.environ["WINDIR"]) / "Fonts" / (names[family][int(bold)] + ".ttf")
    with TTFont(path) as font:
        glyphs = font.getGlyphSet()
        glyph = glyphs[font.getBestCmap()[ord(digit)]]
        em = font["head"].unitsPerEm
        baseline = .5 + (font["hhea"].ascent + font["hhea"].descent) / (2 * em)
        ops = ["q", numbers([.76/glyph.width, 0, 0, -1/em, .019, baseline]) + " cm"]
        glyph.draw(Contours(glyphs))
        return " ".join(ops) + " f Q"


def circle(y):
    x, r, k = .4, .106, .106 * .55228475
    return " ".join([numbers([x+r, y]), "m",
                     numbers([x+r, y+k, x+k, y+r, x, y+r]), "c",
                     numbers([x-k, y+r, x-r, y+k, x-r, y]), "c",
                     numbers([x-r, y-k, x-k, y-r, x, y-r]), "c",
                     numbers([x+k, y-r, x+r, y-k, x+r, y]), "c f"])


def draw(page, mark, paths):
    d = mark["digit"]
    rgb = numbers([(mark["color"] >> shift & 255)/255 for shift in (16, 8, 0)])
    opacity = mark["opacity"]
    state = page._set_opacity(CA=opacity, ca=opacity) if opacity < 1 else None
    size = mark["size"]
    yield "q " + numbers([size, 0, 0, size, mark["x"], mark["y"]]) + " cm"
    yield f"{rgb} RG {rgb} rg 1 J 1 j"
    if state:
        yield f"/{state} gs"
    for _ in range(abs(d["alter"])):
        yield strokes(paths["sharp" if d["alter"] > 0 else "flat"], .082)
        yield "1 0 0 1 .55 0 cm"
    digit = str(d["number"])
    if mark["font"] == "DuoScore":
        yield strokes(paths[digit], .176 if mark["bold"] else .142)
    else:
        yield font_digit(mark["font"], mark["bold"], digit)
    for i in range(abs(d["dots"])):
        yield circle(-.19 - .31*i if d["dots"] > 0 else 1.19 + .31*i)
    yield "Q"


def stream(doc, data):
    ref = doc.get_new_xref()
    doc.update_object(ref, "<<>>")
    doc.update_stream(ref, data)
    return ref


def export(source, plan, target):
    with pdf.open(source) as doc:
        if len(doc) != len(plan["pages"]):
            raise ValueError("page count")
        for page, spec in zip(doc, plan["pages"]):
            if not spec["marks"]:
                continue
            ops = ["Q", "q", numbers(spec["matrix"]) + " cm"]
            for mark in spec["marks"]:
                ops.extend(draw(page, mark, plan["paths"]))
            ops.append("Q")
            refs = [stream(doc, b"q\n"), *page.get_contents(),
                    stream(doc, ("\n"+"\n".join(ops)+"\n").encode("ascii"))]
            doc.xref_set_key(page.xref, "Contents", "[" + " ".join(f"{i} 0 R" for i in refs) + "]")
        doc.save(target, garbage=0)
    with pdf.open(target) as check:
        if len(check) != len(plan["pages"]) or check.is_repaired:
            raise ValueError("invalid output")


if __name__ == "__main__":
    export(sys.argv[1], json.loads(Path(sys.argv[2]).read_text("utf8")), sys.argv[3])
