import pytest

from tool.omr_probe.engine import choose, hints
from tool.verification.geometry import check_pdf
from tool.verification.metrics import match, summarize


def fake(face, grade=1):
    notes = [
        dict(
            shape="NOTEHEAD_BLACK",
            stem=1,
            chord=10,
            grade=grade,
            line=1,
            staff=1,
            pitch="D4",
            glyph=str(i),
            rhythm=1,
        )
        for i in range(12)
    ]
    return dict(notes=notes, effective=face, request=face, error=None)


SINGLE = dict(blank=False, fonts={"Leland": 4})
NONE = dict(blank=False, fonts={})


def test_prefix_and_text():
    class Page:
        def get_texttrace(self):
            return [
                {"font": "AAXYZQ+PriMus", "chars": [(0xF0B1, 23)]},
                {"font": "Bravura", "chars": [(0xE050, 23)]},
                {"font": "Arial", "chars": [(0xE0A4, 23)]},
            ]

    assert hints(Page()) == {"Primus": 1}


def test_early():
    d = choose(SINGLE, fake)
    assert d["selected"] == "Leland" and len(d["trials"]) == 1


def test_low_quality_first():
    d = choose(SINGLE, lambda f: fake(f, dict(Leland=0.55, Bravura=0.8, Primus=1)[f]))
    assert [t["effective"] for t in d["trials"]] == ["Leland", "Bravura", "Primus"]
    assert d["selected"] == "Primus"


@pytest.mark.parametrize("delta", [0, 0.002])
def test_tie(delta):
    d = choose(NONE, lambda f: fake(f, 1 - delta if f == "Bravura" else 1))
    assert d["status"] == "review" and "tie" in d["reason"]
    assert d["selected"] == ("Bravura" if delta == 0 else "Leland")


def test_missing():
    result = choose(NONE, lambda f: fake(f) | dict(error="engine" if f == "Primus" else None))
    assert result["status"] == "review" and "partial" in result["reason"]


def test_failed_and_previous_intact():
    current = choose(SINGLE, fake)
    new = choose(SINGLE, lambda f: fake(f) | dict(error="engine"))
    assert new["selected"] is None and new["status"] == "failed" and not new["notes"]
    assert current["selected"] == "Leland" and len(current["notes"]) == 12


def test_manual_failure():
    d = choose(NONE, lambda f: fake("Leland"), "auto", "Bravura")
    assert d["status"] == "failed" and len(d["trials"]) == 1


def test_blank():
    d = choose(NONE | dict(blank=True), lambda f: pytest.fail())
    assert d["status"] == "blank" and not d["selected"]


def test_cancel():
    calls = []

    def start(f):
        calls.append(f)
        return fake(f)

    d = choose(NONE, start, stop=lambda: bool(calls))
    assert calls == ["Bravura"] and d["status"] == "cancelled" and not d["notes"]


def test_weak_rejected():
    d = choose(NONE, lambda f: fake(f, 0))
    assert not d["notes"] and d["status"] == "failed"


def test_no_pitch_biased_matching():
    a = dict(staff=1, x=0, y=0, pitch="C4", s=8)
    d = match(
        [a, a | dict(x=4, pitch="F4")], [a | dict(x=2, pitch="F4"), a | dict(x=6), a | dict(staff=2)]
    )
    assert [i["status"] for i in d] == ["pitch", "pitch", "extra"]
    assert summarize(d)["over"] == 2


def test_global_assignment():
    a = dict(staff=1, x=0, y=0, pitch="C4", s=8)
    d = match([a, a | dict(x=4)], [a | dict(x=1), a | dict(x=-4)])
    assert summarize(d)["match"] == 2 and d[0]["prediction"]["x"] == -4


def test_failed_page_keeps_denominator():
    s = summarize(match([dict(staff=1, x=1, y=1, s=4)], []))
    assert s["recall"] == 0 and s["precision"] is None and s["miss"] == 1


def test_crop(tmp_path):
    check_pdf(tmp_path)


def test_trace_duplicate_and_incomplete():
    one = fake("Leland")
    one["notes"][0]["glyph"] = one["notes"][1]["glyph"]
    d = choose(SINGLE, lambda f: one if f == "Leland" else fake(f))
    assert len(d["trials"]) == 3 and d["selected"] != "Leland"


def test_whole_notes_do_not_require_stems():
    rows = [n | dict(shape="WHOLE_NOTE", stem=0) for n in fake("Leland")["notes"]]
    result = choose(NONE, lambda f: fake(f) | dict(notes=rows))
    assert result["trials"][0]["parts"]["link"] is None


def test_unreliable_clue():
    d = choose(NONE | dict(fonts={"Bravura": 1, "Primus": 12}), fake)
    assert len(d["trials"]) == 3
