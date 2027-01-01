"""Check offline P2 transcripts after all child processes exit."""
from collections import Counter
import json
from pathlib import Path
import re
import sqlite3
import sys
import zipfile

from tool.verification.p2_report import check


def require(condition, message):
    if not condition:
        raise ValueError(message)


def archive(path):
    try:
        with zipfile.ZipFile(path) as z:
            return bool(z.namelist()) and z.testzip() is None
    except (zipfile.BadZipFile, FileNotFoundError):
        return False


def check_outputs(folder, *, require_container=True):
    stats = Counter()
    for path in folder.glob("*/*/result.json"):
        data = json.loads(path.read_text(encoding="utf8"))
        stats["pageModes"] += 1
        for trial in data["trials"]:
            directory = path.parent / trial["request"]
            logs = (directory/"engine.log").read_text(encoding="utf8", errors="replace")
            suffix = " appContainer=true" if require_container else ""
            require(re.search(r"exit=0 .*cancelled=false" + suffix, logs), directory)
            lines = (directory/"sheet.png.tsv").read_text(encoding="utf8").splitlines()
            require(lines[0] == trial["effective"] + "\t1", directory)
            lines = [line for line in lines if not line.startswith("CLEF\t")]
            require(len(lines)-3 == trial["count"], directory)
            require(lines[-1] == f"END\t{len(lines)-3}", directory)
            ids = {line.split("\t")[0] for line in lines[2:-1]}
            require(len(ids) == trial["count"], directory)
            stats["tsv"] += 1
            stats["headsAllTrials"] += len(ids)
            if data["selected"] == trial["effective"]:
                require(ids == {n["id"] for n in data["notes"]}, directory)
                stats["selected"] += 1
            for ext in ("omr", "mxl"):
                stats[ext+"Valid"] += int(archive(directory/("sheet."+ext)))
    require(stats["tsv"] == 97 and stats["selected"] == 69, stats)
    return dict(stats)


def check_queue(queue):
    log = (queue.parent/"probe.log").read_text(encoding="utf8")
    require("Offline queue passed." in log, log[-500:])
    require("loopback 10035" in log or "loopback 10013" in log or "loopback 10060" in log, "TCP control missing")
    cancel = re.search(r"Cancelled pid=(\d+) in (\d+) ms", log)
    require(cancel and int(cancel[2]) < 5000, "Cancellation failed")
    db = sqlite3.connect((queue/"workspace.sqlite").as_uri()+"?mode=ro",uri=True)
    try:
        require(db.execute("pragma integrity_check").fetchall() == [("ok",)], "Integrity failure")
        require(not db.execute("pragma foreign_key_check").fetchall(), "Foreign key failure")
        pages = db.execute("""
            SELECT p.number, r.selected, r.reason, COUNT(n.element)
            FROM page_publications p JOIN recognition_pages r
            ON p.workspace_id=r.workspace_id AND p.active=r.job AND p.number=r.number
            JOIN notes n ON n.workspace_id=p.workspace_id AND n.job=p.active AND n.number=p.number
            GROUP BY p.number, r.selected, r.reason ORDER BY p.number
        """).fetchall()
        require(pages == [(i, face, "font-hint", 102) for i, face in enumerate(
            ("Bravura","Leland","Primus"),1)], pages)
        cancelled = db.execute("""
            SELECT COUNT(*) FROM notes n JOIN recognition_pages r USING(workspace_id,job,number)
            WHERE r.state='cancelled'
        """).fetchone()[0]
        require(cancelled == 0, "Late rows")
        return dict(pages=pages, cancelMs=int(cancel[2]), cancelledRows=cancelled)
    finally:
        db.close()


def main(cold, queue):
    probe = (cold.parent/"probe.log").read_text(encoding="utf8")
    require(re.search(r"loopback (10013|10035|10060)", probe), "Missing network control")
    check(cold)
    result = dict(matrix=check_outputs(cold),queue=check_queue(queue))
    print(result)
    (cold/"isolated-checks.json").write_text(json.dumps(result,indent=2),encoding="utf8")


if __name__ == "__main__":
    main(*(Path(p).resolve() for p in sys.argv[1:]))
