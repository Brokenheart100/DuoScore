"""Grade the stored output after conversion, without giving the engine the answers."""
import json
import sys
from pathlib import Path
from collections import Counter

from tool.verification.metrics import match
from tool.verification.geometry import audit


def read(path):
    return json.loads(path.read_text(encoding="utf8"))


def expected(pitch, g=False):
    # Independent fixed tables for these natural-note fixtures.
    step, octave = pitch[0], int(pitch[1:])
    if g:
        return dict(number="GABCDEF".index(step)+1,
                    alter=-1 if step == "F" else 0,
                    dots=octave-4-int(step in "CDEF"))
    return dict(number="CDEFGAB".index(step)+1, alter=0, dots=octave-4)


def grade(root):
    summary = {}
    reference = {}
    for name in ["A1-1", "A2-1", "B-1", "B-2", "B-3"]:
        reference[name] = audit(name)
        folder = root/name
        data = read(folder/"result.json")
        answers = read(Path("test/fixtures/p0")/(name+".json"))
        assert data["meta"]["sha256"] == answers["sha256"]
        music = read(folder/"music.json")
        assert len(music) == len(data["notes"])
        counts = Counter(reference=len(answers["notes"]), detected=len(music))
        rows = []
        for item in match(answers["notes"], data["notes"]):
            head = item["prediction"]
            ref = item["reference"]
            out = music[head["uid"]] if head else None
            counts[item["status"]] += 1
            errors = []
            if item["status"] != "correct":
                errors.append("recognition")
            if head and ref:
                p = ref["pitch"]
                if out["pitch"] != p:
                    counts["context"] += 1
                    errors.append("context")
                else:
                    counts["confirmed"] += 1
                    if out["digit"] != expected(p) or out["G4"] != expected(p, True):
                        errors.append("conversion")
                        counts["conversion"] += 1
                    else:
                        counts["converted"] += 1
            rows.append(dict(errors=errors, source=head and head["id"],
                             raw=head and head["pitch"], actual=out,
                             expected=ref and dict(id=ref["id"], pitch=ref["pitch"],
                               digit=expected(ref["pitch"]), G4=expected(ref["pitch"], True))))
        (folder/"audit.json").write_text(json.dumps(rows, indent=2), encoding="utf8")
        summary[name] = dict(counts, context=counts["context"], conversion=counts["conversion"])
        print(name, summary[name])
    (root/"truth-audit.json").write_text(json.dumps(reference, indent=2), encoding="utf8")
    (root/"summary.json").write_text(json.dumps(summary, indent=2), encoding="utf8")
    assert all(row["converted"] == row["reference"] for row in summary.values())


if __name__ == "__main__":
    grade(Path(sys.argv[1]))
