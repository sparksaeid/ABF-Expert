#!/usr/bin/env python3
"""Compare reference/clone CaptureDump objects.csv dumps prefix-by-prefix (FR-TST-001/004).

Uses the shared objects_to_fixture converter and the fixture-parity comparator so capture
diffs and committed fixtures share one schema/tolerance path. Raw captures stay local.
"""
import argparse
import importlib.util
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PARITY = ROOT / "tests" / "parity"
sys.path.insert(0, str(PARITY))
from tolerances import compare_objects  # noqa: E402


def load_converter():
    spec = importlib.util.spec_from_file_location(
        "objects_to_fixture", Path(__file__).with_name("objects_to_fixture.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def compare_captures(expected_rows, actual_rows, prefixes, excludes=()):
    conv = load_converter()
    def pick(rows):
        out = []
        for row in rows:
            name = row.get("name", "")
            if any(name.startswith(p) for p in excludes):
                continue
            if any(name.startswith(p) for p in prefixes):
                out.append(conv.convert_row(row))
        return out
    exp = pick(expected_rows)
    act = pick(actual_rows)
    return {"expected": len(exp), "actual": len(act),
            "diffs": compare_objects(exp, act)}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--expected-csv", required=True)
    ap.add_argument("--actual-csv", required=True)
    ap.add_argument("--prefix", action="append", default=[])
    ap.add_argument("--exclude-prefix", action="append", default=[])
    ap.add_argument("--json-out")
    ap.add_argument("--max-diff-lines", type=int, default=30)
    args = ap.parse_args()
    if not args.prefix:
        ap.error("at least one --prefix is required")
    conv = load_converter()
    exp_rows = conv.load_capture(Path(args.expected_csv))
    act_rows = conv.load_capture(Path(args.actual_csv))
    result = compare_captures(exp_rows, act_rows, args.prefix, args.exclude_prefix)
    result["prefixes"] = args.prefix
    result["excludes"] = args.exclude_prefix
    if args.json_out:
        Path(args.json_out).write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(f"expected={result['expected']} actual={result['actual']} diffs={len(result['diffs'])}")
    for diff in result["diffs"][:args.max_diff_lines]:
        print(" ", diff)
    return 1 if result["diffs"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
