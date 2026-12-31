"""Independent readers, 300 dpi registration and virtual print checks."""
import hashlib
import json
import sys
from pathlib import Path

import cv2
import numpy as np
import pymupdf
import pypdfium2 as pdfium
from PIL import Image

base = Path(sys.argv[1])
original = Path("test/fixtures/p1/混合 旋转.pdf")
scale = 300 / 72
printed = len(sys.argv) > 2
report = {}


def load(path, engine):
    if engine == "MuPDF":
        with pymupdf.open(path) as doc:
            for page in doc:
                pix = page.get_pixmap(dpi=300)
                yield (tuple(page.mediabox), tuple(page.cropbox), page.rotation,
                       page.get_text(), len(page.get_images())), np.frombuffer(
                       pix.samples, np.uint8).reshape(pix.height, pix.width, 3)
    else:
        with pdfium.PdfDocument(path) as doc:
            for page in doc:
                image = np.array(page.render(scale=scale).to_pil().convert("RGB"))
                yield (page.get_mediabox(), page.get_cropbox(), page.get_rotation(),
                       page.get_textpage().get_text_range(), page.get_size()), image


def measure(image, n, paper):
    h, w = image.shape[:2]
    wide = n % 2 == 0
    width, height = (800, 600) if wide else (600, 800)
    dx, dy = ((w/scale-width)/2, (h/scale-height)/2) if paper else (0, 0)
    red = cv2.inRange(image, (175, 0, 0), (255, 90, 130))
    blue = cv2.inRange(image, (0, 0, 130), (110, 140, 255))
    def components(mask):
        return [(x/scale, y/scale, a/scale, b/scale) for x, y, a, b, area
                in cv2.connectedComponentsWithStats(mask)[2][1:] if area > 20]
    digits = components(red)
    # The original scan has long blue frame edges. Keep all glyph-sized components.
    chord = [box for box in components(blue) if box[2] < 40]
    assert len(digits) == 5 and len(chord) == 6, (n, digits, chord)
    markers = [(24, 24), (width-24, 24), (width-24, height-24),
               (24, height-24), (width/2, height/2)]
    centers = [(x+a/2-dx, y+b/2-dy) for x, y, a, b in digits]
    errors = [min(np.hypot(x-u, y-v) for x, y in centers) for u, v in markers]
    assert max(errors) <= (2 if paper else .5), (centers, errors)
    assert all(abs(x+a/2-dx-width/2-60)<12 and abs(y+b/2-dy-height/2)<34
               for x,y,a,b in chord)
    assert sum(a<4 and b<4 for x,y,a,b in chord)==3
    assert sum(b>7 for x,y,a,b in chord)==3
    assert all(8<a<12 and 12<b<16 for x,y,a,b in digits)
    return dict(page=n, errorsPt=errors, digits=7, chord=2, dots=3, flats=1)


for engine in ["MuPDF", "PDFium"]:
    result=[]
    if printed:
        for n, (_, page) in enumerate(load(base/"printed.pdf",engine),1):
            result.append(measure(page,n,True))
    else:
        for n, ((a, src), (b, page), (c, partial)) in enumerate(zip(
                load(original,engine),load(base/"D.pdf",engine),
                load(base/"partial.pdf",engine),strict=True),1):
            assert a==b==c and (a[3] or n==4), (engine,n,a,b,c)
            if engine=="MuPDF":
                assert a[4]==(1 if n==4 else 0)
                Image.fromarray(page).save(base/f"print-{n}.png")
            expected = src if n==4 else page
            assert np.array_equal(expected,partial), (n,"partial")
            change = np.any(page!=src,axis=2)
            for x,y in [(24,24),(src.shape[1]/scale-24,24),(24,src.shape[0]/scale-24),
                        (src.shape[1]/scale-24,src.shape[0]/scale-24),
                        (src.shape[1]/scale/2,src.shape[0]/scale/2),
                        (src.shape[1]/scale/2+60,src.shape[0]/scale/2)]:
                change[max(0,int((y-35)*scale)):int((y+35)*scale),
                       max(0,int((x-18)*scale)):int((x+18)*scale)]=False
            assert not change.any(), (n,"unexpected marks")
            result.append(measure(page,n,False))
    assert len(result)==4
    report[engine]=result
    print(engine,"pages",len(result),"max pt",max(max(r["errorsPt"]) for r in result))
if not printed:
    report["originalSha256"]=hashlib.sha256(original.read_bytes()).hexdigest()
(base/("print.json" if printed else "geometry.json")).write_text(json.dumps(report,indent=2))
