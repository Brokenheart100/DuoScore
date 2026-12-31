"""M7 hot paths. Warm only from each page's first auto run, never from the controls."""

import json
import sys
from pathlib import Path

from tool.omr_probe.engine import CONFIG, load, recognize, save, sha


def verify(out):
    cache = out / "warm" / "cache"
    record = []
    for page in sorted((out / "auto1").glob("H*/result.json")):
        cold = load(page)
        meta = cold["meta"]
        k = sha(
            json.dumps(
                [meta["sha256"], meta["page"], meta["image"], cold["identity"], meta["scale"]]
            ).encode()
        )
        for t in cold["trials"]:
            raw = load(page.parent / t["request"] / "raw.json")
            save(cache / k / (t["request"] + ".json"), raw)

        def hot(name, mode="auto", override=None, cfg=CONFIG, *, page=page, meta=meta, cold=cold):
            dest = out / "warm" / name / page.parent.name
            result = recognize(
                Path(meta["source"]), 1, dest, mode, cold["identity"], override, cache, cfg
            )
            calls = sum(not t["hit"] for t in result["trials"])
            record.append(
                dict(
                    sample=page.parent.name,
                    phase=name,
                    choice=result["selected"],
                    calls=calls,
                    reason=result["reason"],
                    seconds=result["seconds"],
                )
            )
            assert not calls and result["status"] != "failed"
            return result

        same = hot("repeat")
        assert same["notes"] == cold["notes"] and same["reason"] == cold["reason"]
        if not page.parent.name.endswith("-scan"):
            continue
        manual = hot("manual", "Bravura", "Primus")
        assert len(manual["trials"]) == 1 and manual["selected"] == "Primus"
        undo = hot("reset", "Primus", "auto")
        assert undo["selected"] == cold["selected"] and len(undo["trials"]) == 3
        different = hot("threshold", cfg=CONFIG | {"tie": 1.0, "early": 1.0})
        assert different["policy"] != cold["policy"] and "weak" in different["reason"]
    assert len(record) == 18
    save(out / "warm" / "checks.json", record)
    print(len(record), "warm passes", sum(r["calls"] for r in record), "engine calls")


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
