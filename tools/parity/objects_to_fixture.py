#!/usr/bin/env python3
"""Convert an MT5 capture objects.csv dump into a fixture JSON object list (FR-TST-001).

The same converter MUST be used for reference (golden) and clone captures so both sides
share one schema: names/types/prices/colors/styles/fonts/texts/tooltips/anchor/geometry.
Raw captures stay outside Git; only sanitized derived fixtures may be committed. No pair is
claimed complete until both .expected.json and .actual.json exist and the diff harness passes.
"""
import argparse
import csv
import json
from pathlib import Path


def unescape_cap(value: str) -> str:
    """Reverse CaptureDump.CapCsvEsc backslash escaping for text/tooltip fields."""
    out = value.replace("\\\\", "\\")
    out = out.replace("\\n", "\n")
    return out


def _int(value: str) -> int:
    try:
        return int(float(value or "0"))
    except ValueError:
        return 0


def _float(value: str) -> float:
    try:
        return float(value or "0")
    except ValueError:
        return 0.0


def convert_row(row: dict) -> dict:
    font = (row.get("font") or "").strip()
    fontsize = _int(row.get("fontsize", "0"))
    return {
        "name": row.get("name", ""),
        "type": _int(row.get("type", "0")),
        "anchor": _int(row.get("anchor", "0")),
        "time1": (row.get("time1") or "").strip(),
        "price1": _float(row.get("price1", "0")),
        "time2": (row.get("time2") or "").strip(),
        "price2": _float(row.get("price2", "0")),
        "color": _int(row.get("color", "0")),
        "bgcolor": _int(row.get("bgcolor", "0")),
        "style": _int(row.get("style", "0")),
        "width": _int(row.get("width", "0")),
        "font": f"{font}/{fontsize}" if font else "",
        "text": unescape_cap(row.get("text", "")),
        "tooltip": unescape_cap(row.get("tooltip", "")),
        "xdistance": _int(row.get("xdistance", "0")),
        "ydistance": _int(row.get("ydistance", "0")),
        "xsize": _int(row.get("xsize", "0")),
        "ysize": _int(row.get("ysize", "0")),
    }


def load_capture(path: Path) -> list:
    with path.open(encoding="utf-8-sig", errors="replace", newline="") as fh:
        return list(csv.DictReader(fh))


def select_objects(rows, prefixes, names, exclude_prefixes):
    if not prefixes and not names:
        raise ValueError("at least one --prefix or --name filter is required")
    selected = []
    for row in rows:
        name = row.get("name", "")
        if any(name.startswith(prefix) for prefix in exclude_prefixes):
            continue
        if name in names or any(name.startswith(prefix) for prefix in prefixes):
            selected.append(convert_row(row))
    return selected


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--csv", required=True, help="CaptureDump objects.csv path")
    ap.add_argument("--output", required=True, help="fixture JSON output path")
    ap.add_argument("--prefix", action="append", default=[], help="include object name prefix")
    ap.add_argument("--name", action="append", default=[], help="include exact object name")
    ap.add_argument("--exclude-prefix", action="append", default=[],
                    help="exclude object name prefix")
    args = ap.parse_args()
    rows = load_capture(Path(args.csv))
    objects = select_objects(rows, args.prefix, args.name, args.exclude_prefix)
    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(objects, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {len(objects)} object(s) to {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
