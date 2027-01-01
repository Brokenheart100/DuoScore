"""Exercise the PDF path extractor without storing a personal score."""
import json
import math
import subprocess
import sys
from pathlib import Path

import pymupdf as pdf


def test_outline_groups_ignore_size_but_require_the_same_contour(tmp_path):
    source = tmp_path / 'contours.pdf'
    with pdf.open() as doc:
        page = doc.new_page(width=260, height=120)
        # Same outer dimensions for the last two shapes, different outlines.
        for x, scale, lobes in [(40, 1, 3), (120, .75, 3), (200, .75, 7)]:
            points = []
            for i in range(96):
                a = i * math.tau / 96
                r = scale * (1 + .25 * math.cos(lobes * a))
                points.append((x + 9 * r * math.cos(a), 60 + 20 * r * math.sin(a)))
            page.draw_polyline(points, color=None, fill=(0, 0, 0), closePath=True)
        doc.save(source)

    script = Path(__file__).resolve().parents[1] / 'assets/omr/prepare_page.py'
    subprocess.run([sys.executable, '-I', script, source, '1', '288'],
                   check=True, cwd=tmp_path)
    result = json.loads((tmp_path / 'page.json').read_text(encoding='utf8'))
    assert result['clefs'] == []
    (group,) = result['outlineGroups']
    assert len(group) == 2
    assert group[0][0] < 40 and 100 < group[1][0] < 120
    assert abs(group[1][3] / group[0][3] - .75) < .01
