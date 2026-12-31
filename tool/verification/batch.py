"""Offline experiment runner. Do not read labels here."""

import argparse
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path

from tool.omr_probe.engine import FAMILIES, compile_adapter, recognize, save


def work(job):
    origin, page, mode, target, identity = job
    r = recognize(origin, page, target, mode, identity)
    return (
        str(target),
        r["status"],
        r["selected"],
        len(r["notes"]),
        r["seconds"],
        [(t["request"], t["score"], t["error"]) for t in r["trials"]],
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("destination", type=Path)
    parser.add_argument("--workers", type=int, default=3)
    parser.add_argument("--dev", action="store_true")
    args = parser.parse_args()
    out = args.destination
    out.mkdir(parents=True, exist_ok=False)
    identity = compile_adapter(out)
    inputs = Path("test/fixtures/p0")
    jobs = []

    def add(key, mode="auto", page=1, run="auto1"):
        jobs.append(
            (
                inputs / (key + ".pdf"),
                page,
                mode,
                out / run / (key if page == 1 else key + "_" + str(page)),
                identity,
            )
        )

    if args.dev:
        for i in range(5):
            add(f"dev{i}")
    else:
        h = sorted(f.stem for f in inputs.glob("H*.pdf"))
        for key in h:
            for face in FAMILIES:
                add(key, face, run=face)
        for key in ["A1-1", "A1-2", "A2-1", "A2-2", "B-1", "B-2", "B-3", "C-1", "C-2"]:
            add(key)
        for repeat in (1, 2, 3):
            for key in h:
                add(key, run="auto" + str(repeat))
        for page in (1, 2, 3):
            add("mixed-book", page=page)
        for key in ["mixed-page", "text-only", "empty"]:
            add(key)
        add("empty", page=2)
    save(out / "jobs.json", [[str(x) for x in j] for j in jobs])
    with ProcessPoolExecutor(args.workers) as pool:
        futures = [pool.submit(work, job) for job in jobs]
        for f in as_completed(futures):
            print(*f.result(), flush=True)


if __name__ == "__main__":
    main()
