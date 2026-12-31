import base64
import json
from pathlib import Path

from tool.omr_probe.engine import load


def render(directory, paths):
    pages = []
    for path in paths:
        r = load(path / "result.json")
        matches = path / "matches.json"
        page = {k: r[k] for k in ["selected", "reason", "trials", "meta"]}
        page["meta"] = {k: r["meta"][k] for k in ["page", "size"]}
        page["image"] = (
            "data:image/png;base64," + base64.b64encode((path / "input.png").read_bytes()).decode()
        )
        page["checked"] = matches.exists()
        page["items"] = (
            load(matches) if matches.exists() else [dict(status="raw", prediction=n) for n in r["notes"]]
        )
        page["title"] = path.name + " · " + str(r["meta"]["page"]) + " 页"
        pages.append(page)
    assert pages
    template = Path(__file__).with_name("preview.html").read_text(encoding="utf8")
    payload = json.dumps(pages, ensure_ascii=False).replace("<", r"\u003c")
    (directory / "index.html").write_text(template.replace("__PAYLOAD__", payload), encoding="utf8")


if __name__ == "__main__":
    import sys

    out = Path(sys.argv[1])
    render(out, sorted(p.parent for p in (out / "auto1").glob("*/matches.json")))
