"""Run against an arbitrary local PDF. Never modify the source or previous reports."""

import argparse
from pathlib import Path

import pymupdf

from tool.overlay_probe.render import render

from .engine import FAMILIES, compile_adapter, recognize


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("--output", type=Path, required=True, help="new output directory")
    parser.add_argument("--mode", choices=["auto", *FAMILIES], default="auto")
    parser.add_argument("--page", action="append", type=int, help="one-based, repeatable")
    parser.add_argument("--override", action="append", default=[], help="PAGE=Primus or PAGE=auto")
    parser.add_argument("--cache", type=Path)
    opts = parser.parse_args()
    with pymupdf.open(opts.pdf) as d:
        if d.needs_pass or not d.is_pdf:
            parser.error("Expected a readable unencrypted PDF")
        nums = sorted(set(opts.page or range(1, len(d) + 1)))
        if not nums or min(nums) < 1 or max(nums) > len(d):
            parser.error("Invalid page number")
    overrides = {}
    for item in opts.override:
        number, _, font = item.partition("=")
        if not number.isdecimal() or int(number) not in nums or font not in [*FAMILIES, "auto"]:
            parser.error("Expected selected PAGE=auto|Bravura|Leland|Primus")
        overrides[int(number)] = font
    opts.output.mkdir(parents=True, exist_ok=False)
    identity = compile_adapter(opts.output)
    paths = []
    failed = False
    for num in nums:
        dst = opts.output / f"page-{num:03d}"
        result = recognize(opts.pdf, num, dst, opts.mode, identity, overrides.get(num), opts.cache)
        paths.append(dst)
        print(num, result["selected"], result["status"], len(result["notes"]), flush=True)
        failed |= result["status"] == "failed"
    render(opts.output, paths)
    print(opts.output / "index.html")
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
