"""M1 matching and M7 comparison. Only this stage can see both predictions and labels."""

import csv
import math
from collections import Counter
from pathlib import Path

import numpy as np
from scipy.optimize import linear_sum_assignment

from tool.omr_probe.engine import FAMILIES, load, save


def match(actual, predicted):
    # One dummy per reference. The unmatched penalty dominates the total feasible distance.
    n, m = len(actual), len(predicted)
    cost = np.full((n, m + n), n + 1.0, dtype=float)
    for i, a in enumerate(actual):
        for j, p in enumerate(predicted):
            distance = math.hypot(p["x"] - a["x"], p["y"] - a["y"])
            cost[i, j] = distance if a["staff"] == p["staff"] and distance <= 0.5 * a["s"] else np.inf
    if n:
        cost[:, m:] = (n + 1) * max(a["s"] for a in actual)
    hits = {}
    for i, j in zip(*linear_sum_assignment(cost), strict=False):
        if j < m:
            hits[int(i)] = int(j)
    details = []
    for i, a in enumerate(actual):
        p = predicted[hits[i]] if i in hits else None
        err = float(cost[i, hits[i]] / a["s"]) if p else None
        status = ("correct" if a["pitch"] == p["pitch"] else "pitch") if p else "miss"
        details.append(dict(status=status, error=err, reference=a, prediction=p))
    used = set(hits.values())
    for j, p in enumerate(predicted):
        if j not in used:
            details.append(dict(status="extra", error=None, reference=None, prediction=p))
    return details


def ratio(a, b):
    return a / b if b else None


def summarize(rows):
    counts = Counter(d["status"] for d in rows)
    errors = sorted(d["error"] for d in rows if d["error"] is not None)
    hits = len(errors)
    n = hits + counts["miss"]
    m = hits + counts["extra"]
    correct = counts["correct"]

    def q(frac):
        return errors[math.ceil(hits * frac) - 1] if hits else None

    return dict(
        truth=n,
        pred=m,
        match=hits,
        correct=correct,
        miss=counts["miss"],
        extra=counts["extra"],
        wrong=counts["pitch"],
        recall=ratio(hits, n),
        precision=ratio(hits, m),
        pitch=ratio(correct, hits),
        e2e=ratio(correct, n),
        p50=q(0.5),
        p95=q(0.95),
        maximum=q(1),
        over=sum(int(e >= 0.25) for e in errors),
    )


def flatten(items):
    return [d for item in items for d in item]


def measure(out, run, key):
    path = out / run / key
    ref = load(Path("test/fixtures/p0") / (key + ".json"))
    actual = load(path / "result.json")
    assert ref["sha256"] == actual["meta"]["sha256"]
    detail = match(ref["notes"], actual["notes"])
    metrics = summarize(detail)
    metrics.update(
        sample=key,
        group=ref["group"],
        mode=run,
        choice=actual["selected"],
        status=actual["status"],
        reason=actual["reason"],
        seconds=actual["seconds"],
        calls=sum(not r["hit"] for r in actual["trials"]),
    )
    save(path / "matches.json", detail)
    save(path / "metrics.json", metrics)
    return metrics, detail


def evaluate(out):
    audit = load(out / "truth-audit.json")
    data = {}
    pages = []
    for key in audit:
        for mode in FAMILIES + ["auto1", "auto2", "auto3"] if key.startswith("H") else ["auto1"]:
            metrics, details = measure(out, mode, key)
            data[key, mode] = (metrics, details)
            pages.append(metrics)
    with (out / "pages.csv").open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=pages[0].keys())
        writer.writeheader()
        writer.writerows(pages)
    errors = []
    groups = {}
    for group in ["A1", "A2", "B", "C"]:
        rows = []
        for p in pages:
            if p["group"] != group:
                continue
            for d in data[p["sample"], "auto1"][1]:
                rows.append(d)
                if d["status"] != "correct" or d["error"] >= 0.25:
                    errors.append({"sample": p["sample"], **d})
        s = summarize(rows)
        tags = {}
        for tag in {d["reference"]["tag"] for d in rows if d["reference"]}:
            tags[tag] = dict(
                Counter(d["status"] for d in rows if d["reference"] and d["reference"]["tag"] == tag)
            )
        s["tags"] = tags
        s["pass"] = (
            s["recall"] >= 0.98
            and (s["precision"] or 0) >= 0.98
            and (s["pitch"] or 0) >= 0.98
            and s["p95"] < 0.25
            if group.startswith("A")
            else s["recall"] >= 0.90 and (s["pitch"] or 0) >= 0.90
        )
        groups[group] = s
    save(out / "errors.json", errors)
    comparisons = {}
    for group in ["H1", "H2", "H3", "Hscan", "originals"]:
        keys = [
            p["sample"]
            for p in pages
            if p["mode"] == "auto1"
            and (p["group"] == group or (group == "originals" and p["group"] in ("H1", "H2", "H3")))
        ]
        best = {
            k: max(FAMILIES, key=lambda m: (data[k, m][0]["e2e"], data[k, m][0]["precision"] or 0))
            for k in keys
        }

        def agg(m, best=best, keys=keys):
            return summarize(flatten(data[k, m or best[k]][1] for k in keys))

        scores = {m: agg(m) for m in FAMILIES + ["auto1"]}
        auto = scores["auto1"]
        br = scores["Bravura"]
        oracle = agg(None)
        secs = {m: sum(data[k, m][0]["seconds"] for k in keys) for m in scores}
        gap = (oracle["correct"] - auto["correct"]) / auto["truth"]
        precisionLoss = (
            br["precision"] - auto["precision"]
            if None not in (br["precision"], auto["precision"])
            else None
        )
        comparisons[group] = dict(
            best=best,
            oracle=oracle,
            scores=scores,
            seconds=secs,
            ratio=secs["auto1"] / secs["Bravura"],
            gap=gap,
            delta=auto["e2e"] - br["e2e"],
            precisionLoss=precisionLoss,
            review=sum(data[k, "auto1"][0]["status"] == "review" for k in keys),
            selected={k: data[k, "auto1"][0]["choice"] for k in keys},
            passed=auto["correct"] >= br["correct"]
            if group == "originals"
            else gap <= 0.02 and precisionLoss is not None and precisionLoss <= 0.01,
        )
    fixed = 0
    repeat = {}
    for k in audit:
        if not k.startswith("H"):
            continue
        for m in FAMILIES:
            trial = load(out / m / k / "result.json")
            assert (
                trial["selected"] == m
                and trial["trials"][0]["effective"] == m
                and len(trial["trials"]) == 1
            )
            assert not trial["trials"][0]["hit"]
            fixed += 1
        series = []
        for m in ["auto1", "auto2", "auto3"]:
            rec = load(out / m / k / "result.json")
            series.append([rec[f] for f in ("selected", "status", "reason")])
            assert not any(t["hit"] for t in rec["trials"])
            names = [t["request"] for t in rec["trials"]]
            assert len(names) == len(set(names)) and 0 < len(names) <= 3
            if "scan" in k:
                assert len(names) == 3
        repeat[k] = series
    stable = all(ss[0] == ss[1] == ss[2] for ss in repeat.values())
    report = dict(groups=groups, comparisons=comparisons, fixed=fixed, repeat=repeat, stable=stable)
    save(out / "metrics.json", report)
    print("M1", groups)
    for k, v in comparisons.items():
        print(k, v["selected"], v["gap"], v["delta"], v["precisionLoss"], v["passed"])
    print("M7", fixed, stable)


if __name__ == "__main__":
    import sys

    evaluate(Path(sys.argv[1]))
