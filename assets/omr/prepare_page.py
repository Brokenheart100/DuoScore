"""Read one PDF page. No engine, choice, persistence or reference data."""
import collections
import hashlib
import json
import sys
import zlib
from pathlib import Path

import pymupdf as pdf


def outline_groups(page):
    # Untyped groups only. A real clef on the same page must label the
    # group before it can affect a staff. Ignore thin strokes and text.
    if page.rotation:
        return []
    groups = []
    for path in page.get_cdrawings():
        if path['type'] not in ('f', 'fs') or path.get('fill_opacity', 1) <= 0:
            continue
        rect = pdf.Rect(path['rect'])
        w, h = rect.width, rect.height
        items = path['items']
        if not (3 <= w <= 48 and 6 <= h <= 100 and .24 <= w/h <= .87
                and 18 <= len(items) <= 600 and page.rect.contains(rect)):
            continue
        # Normalize line and Bezier samples to the same grid. Dilation by
        # one cell tolerates quantisation and different path subdivisions.
        points = set()
        for kind, *args in items:
            if kind not in ('l', 'c'):
                continue
            for x, y in (args[0], args[-1], tuple(
                    (a + 3*b + 3*c + d)/8 if kind == 'c' else (a+d)/2
                    for a, b, c, d in zip(args[0], args[1], args[-2], args[-1]))):
                points.add((round((x-rect.x0)*40/w), round((y-rect.y0)*80/h)))
        if len(points) < 32:
            continue
        near = {(x+i, y+j) for x, y in points for i in (-1, 0, 1) for j in (-1, 0, 1)}
        box = [rect.x0, rect.y0, w, h]
        for ratio, ref, mask, boxes in groups:
            if (abs(w/h/ratio - 1) < .08 and len(points & mask) >= .9*len(points)
                    and len(ref & near) >= .9*len(ref)):
                boxes.append(box)
                break
        else:
            # Bound comparisons on pages with complex background artwork.
            if len(groups) < 128:
                groups.append((w/h, points, near, [box]))
    return [boxes for _, _, _, boxes in groups if len(boxes) > 1]


source, number, dpi = sys.argv[1:]
scale = int(dpi) / 72
with pdf.open(source) as book:
    page = book[int(number)-1]
    families = ("Bravura", "Leland", "Primus")
    hints = collections.Counter()
    clefs = []
    try:
        for span in page.get_texttrace():
            name = span["font"].split("+")[-1].casefold()
            # SMuFL clef positions also occur in subset/renamed fonts and
            # separate symbol runs. Keep template voting independent.
            if (span.get("opacity", 1) > 0 and span.get("type") != 3
                    and span.get("dir") == (1.0, 0.0) and not page.rotation):
                for code, glyph, origin, _ in span["chars"]:
                    if code in (0xE050, 0xE062, 0x1D11E, 0x1D122) and glyph > 0:
                        clefs.append(["G" if code in (0xE050, 0x1D11E) else "F", *origin])
            for face in families:
                if name in (face.lower(), face.lower()+"-regular"):
                    count = sum(c[0] in (0xE0A2,0xE0A3,0xE0A4,0xF0AF,0xF0B0,0xF0B1)
                                for c in span["chars"])
                    if count and span.get("opacity",1)>0 and span.get("type")!=3:
                        hints[face]+=count
    except (RuntimeError,ValueError):
        hints.clear()
        clefs.clear()
    try:
        outlines = outline_groups(page)
    except (RuntimeError, ValueError, KeyError, TypeError):
        outlines = []
    if page.rect.width * page.rect.height * scale**2 > 50000000:
        raise ValueError("Page too large. Reduce DPI.")
    pix = page.get_pixmap(matrix=pdf.Matrix(scale,scale), colorspace=pdf.csGRAY, alpha=False)
    pixels = pix.samples
    ink = pixels.translate(bytes(int(i<180) for i in range(256))).count(1)
    blank = not ink or (not hints and not page.get_images() and not page.get_drawings()
        and len(page.get_text()) < 100 and ink < len(pixels)*0.006 and not page.get_xobjects())
    # Preserve faint strokes and text independently of Audiveris classification.
    foreground = pixels.translate(bytes(int(i < 240) for i in range(256)))
    Path("ink.bin").write_bytes(zlib.compress(foreground, 3))
    png = pix.tobytes("png")
    Path("input.png").write_bytes(png)
    Path("page.json").write_text(json.dumps(dict(page=int(number),size=list(page.rect)[2:],
        crop=list(page.cropbox),rotation=page.rotation,scale=scale,pixels=[pix.width,pix.height],
        origin=[pix.x,pix.y],image=hashlib.sha256(png).hexdigest(),fonts=hints,
        clefs=clefs,outlineGroups=outlines,blank=blank,renderer=pdf.VersionBind)), encoding="utf-8")
