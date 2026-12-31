"""Build 50 A4 pages exclusively from the project's synthetic P0 sheets."""
import hashlib
import json
from pathlib import Path

import pymupdf as pdf


def build(folder):
    samples = ['A1-1', 'A2-1', 'H1-1', 'H2-1', 'B-1', 'A1-2', 'A2-2',
               'H3-2', 'H1-2', 'H2-2', 'H3-1', 'B-2']
    folder.mkdir(parents=True, exist_ok=True)
    doc = pdf.open()
    rows = []
    for i in range(50):
        sample = {12: 'C-1', 36: 'C-2'}.get(i, samples[i % len(samples)])
        page = doc.new_page(width=595.276, height=841.89)
        path = Path("test/fixtures/p0") / f"{sample}.pdf"
        with pdf.open(path) as src:
            page.show_pdf_page(page.rect, src, 0)
        rows.append({"number": i + 1, "source": sample, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    target = folder/"G.pdf"
    doc.save(target, garbage=4, deflate=True, no_new_id=True)
    doc.close()
    with pdf.open(target) as book:
        assert len(book) == 50
        for page, row in zip(book, rows):
            row["size"] = [page.rect.width, page.rect.height]
            row["render"] = hashlib.sha256(page.get_pixmap().samples).hexdigest()
    assert len({r["render"] for r in rows}) >= 10
    (folder/"G.json").write_text(json.dumps({"pages":rows,"sha256":hashlib.sha256(target.read_bytes()).hexdigest()},indent=2))


if __name__ == "__main__":
    build(Path("test/fixtures/p8"))
