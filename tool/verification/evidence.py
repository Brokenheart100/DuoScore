"""Check the P0 run folder and prepare a reference-only worksheet without engine predictions."""

import argparse
import base64
import json
from pathlib import Path

from tool.omr_probe.engine import FAMILIES, load, save, sha
from tool.verification.geometry import FIX


def records(out):
    for key, entry in load(out / "truth-audit.json").items():
        label = FIX / (key + ".json")
        if sha(label.read_bytes()) != entry["ledger"]:
            raise ValueError("Reference changed: " + key)
        notes = load(label)["notes"]
        for n in notes:
            n["chord"] = f"{n['group']}-{n['x']}" if n["tag"] == "chord" else ""
        yield dict(key=key, sha256=entry["sha256"], notes=notes)


def worksheet(out, review):
    samples = list(records(out))
    if review:
        data = load(review)
        assert data["sources"] == [[p["key"], p["sha256"]] for p in samples]
        differences = []
        missing = []
        for p in samples:
            for n in p["notes"]:
                k = f"{p['key']}/{n['id']}"
                entries = data["progress"].get(k, [])
                if len(entries) != 2:
                    missing.append(k)
                elif any(
                    e.get(f) != n[f] for e in entries for f in ("staff", "pitch", "s", "x", "y", "chord")
                ) or any(e.get("comment") for e in entries):
                    differences.append(k)
        save(out / "review-status.json", dict(missing=missing, differences=differences))
        if missing or differences:
            raise ValueError("Review incomplete or changes need adjudication")
        return
    for p in samples:
        image = (out / "auto1" / p["key"] / "input.png").read_bytes()
        p["image"] = "data:image/png;base64," + base64.b64encode(image).decode()
    html = Path(__file__).with_name("review.html").read_text(encoding="utf8")
    (out / "review.html").write_text(html.replace("__PAYLOAD__", json.dumps(samples)), encoding="utf8")


def checks(out):
    env = load(out / "environment.json")
    jobs = load(out / "jobs.json")
    marks = {}
    for _, _, _, target, ident in jobs:
        base = out / Path(target).parent.name / Path(target).name
        r = load(base / "result.json")
        assert r["policy"] == env["policyHash"] and r["identity"] == ident
        assert 0 <= len(r["trials"]) <= 3
        assert r["status"] in {"blank", "ok", "review"}
        for t in r["trials"]:
            assert t["request"] == t["effective"] and not t["error"]
            assert t["omrHeads"] == t["omrAgreements"]

    def primary(key):
        return load(out / "auto1" / key / "result.json")

    for j in range(1, 4):
        name = "mixed-book" + ("_" + str(j) if j > 1 else "")
        mix = primary(name)
        original = primary(f"H{j}-1")
        assert mix["selected"] == original["selected"] and len(mix["trials"]) == 1
        assert original["meta"]["image"] == primary(f"H{j}-scan")["meta"]["image"]
        marks[name] = mix["selected"]
    for name in ("mixed-page", "text-only", "outline"):
        x = primary(name) if name != "outline" else load(out / "outline/page-001/result.json")
        assert [t["request"] for t in x["trials"]] == FAMILIES
        marks[name] = [t["request"] for t in x["trials"]]
    for k in ("empty", "empty_2"):
        x = primary(k)
        assert x["status"] == "blank" and not x["trials"]
        marks[k] = x["status"]
    raw = [load(p) for p in out.glob("*/*/*/raw.json")]
    assert all(not x["error"] and x["omrAgreements"] == len(x["notes"]) for x in raw)
    assert len(raw) == sum(
        len(load(p)["trials"]) for p in out.glob("*/*/result.json") if "warm" not in p.parts
    )
    metrics = load(out / "metrics.json")
    hot = load(out / "warm/checks.json")
    assert len(hot) == 18 and all(r["calls"] == 0 for r in hot)
    assert all(
        load(out / "auto1" / k / "result.json")["meta"]["sha256"] == v["sha256"]
        for k, v in load(out / "truth-audit.json").items()
    )
    checks = dict(
        jobs=len(jobs),
        engineRuns=len(raw),
        omrHeads=sum(r["omrHeads"] for r in raw),
        edge=marks,
        stable=metrics["stable"],
        m7Numeric=all(v["passed"] for v in metrics["comparisons"].values()),
        m1Numeric=all(v["pass"] for v in metrics["groups"].values()),
    )
    review = load(out / "review-status.json") if (out / "review-status.json").exists() else None
    save(
        out / "checks.json",
        checks
        | {
            "manualReference": "pending"
            if review is None or review["missing"] or review["differences"]
            else "reviewed"
        },
    )
    print(checks)
    assert all(checks.values()) and metrics["fixed"] == 27


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("out", type=Path)
    ap.add_argument("--review", type=Path)
    args = ap.parse_args()
    worksheet(args.out, args.review)
    checks(args.out)
