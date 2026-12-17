#!/usr/bin/env python3
"""Fixture-parity diff harness (FR-TST-001, FR-TST-004; primary acceptance tool).

Compares clone object dumps to frozen golden fixtures as sanitized JSON:
  tests/fixtures/parity/<feature>/<case>.expected.json
  tests/fixtures/parity/<feature>/<case>.actual.json
Each file is a JSON list of objects or {"objects": [...]}. Optional
<case>.tolerances.json overrides DEFAULT_TOLERANCES.

Usage:
  python tests/parity/run_fixture_diff.py --self-test
  python tests/parity/run_fixture_diff.py --feature 003
  python tests/parity/run_fixture_diff.py --all
No fixture pairs yet is reported honestly as 0 pairs (exit 0), never a fake pass.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tolerances import DEFAULT_TOLERANCES, compare_objects  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


def load_objects(path):
    data = json.loads(path.read_text(encoding="utf-8"))
    return data["objects"] if isinstance(data, dict) else data


def run_pair(pair_prefix: Path):
    exp_path = pair_prefix.with_name(pair_prefix.name + ".expected.json")
    act_path = pair_prefix.with_name(pair_prefix.name + ".actual.json")
    tol_path = pair_prefix.with_name(pair_prefix.name + ".tolerances.json")
    tol = dict(DEFAULT_TOLERANCES)
    if tol_path.exists():
        tol.update(json.loads(tol_path.read_text(encoding="utf-8")))
    diffs = compare_objects(load_objects(exp_path), load_objects(act_path), tol)
    return exp_path.parent.name + "/" + pair_prefix.name, diffs


def run_feature(feature: str, root: Path):
    base = root / "tests" / "fixtures" / "parity" / feature
    if not base.is_dir():
        print(f"feature {feature}: 0 fixture pairs (none committed yet)")
        return 0, 0
    prefixes = sorted(p for p in base.glob("*.expected.json"))
    if not prefixes:
        print(f"feature {feature}: 0 fixture pairs (none committed yet)")
        return 0, 0
    total_diffs = 0
    for exp in prefixes:
        case = exp.name[:-len(".expected.json")]
        if not (base / f"{case}.actual.json").exists():
            print(f"FAIL {feature}/{case}: missing {case}.actual.json", file=sys.stderr)
            total_diffs += 1
            continue
        name, diffs = run_pair(base / case)
        if diffs:
            total_diffs += len(diffs)
            for d in diffs:
                print(f"FAIL {name}: {d}", file=sys.stderr)
        else:
            print(f"PASS {name}")
    return len(prefixes), total_diffs


def self_test():
    base = {"name": "PPUI_BG", "type": "20", "time1": "2026.12.10 00:00", "time2": "2026.12.10 00:00",
            "price1": 100.00, "price2": 101.00, "color": 16777215, "style": 0, "width": 1,
            "font": "Arial/9", "text": "License:" + " 10 d 1 h remaining"}
    exp = [base]
    checks = [
        ("identical", exp, [dict(base)], True, None),
        ("price within 1 tick", exp, [dict(base, price1=100.01)], True, None),
        ("price beyond 1 tick", exp, [dict(base, price1=100.02)], False, "price1"),
        ("name exact", exp, [dict(base, name="PPUI_X")], False, "count expected"),
        ("type exact", exp, [dict(base, type="21")], False, "type"),
        ("time bar-exact", exp, [dict(base, time1="2026.12.10 00:01")], False, "time1"),
        ("style exact", exp, [dict(base, style=2)], False, "style"),
        ("countdown masked", [dict(base, text="Account closes in  209:35")],
         [dict(base, text="Account closes in  73:20")], True, None),
        ("candle timer masked", [dict(base, text="Candle 00:49")],
         [dict(base, text="Candle 00:44")], True, None),
        ("text exact otherwise", exp, [dict(base, text="Hello")], False, "text"),
    ]
    for label, expected, actual, should_pass, needle in checks:
        diffs = compare_objects(expected, actual)
        if should_pass:
            assert not diffs, f"self-test {label}: unexpected diffs {diffs}"
        else:
            assert any(needle in d for d in diffs), f"self-test {label}: missing {needle!r} in {diffs}"
    print("fixture-parity self-test OK")
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=str(ROOT))
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--self-test", action="store_true")
    mode.add_argument("--feature")
    mode.add_argument("--all", action="store_true")
    args = ap.parse_args()
    root = Path(args.root).resolve()
    if args.self_test:
        return self_test()
    if args.feature:
        pairs, diffs = run_feature(args.feature, root)
        print(f"feature {args.feature}: {pairs} pair(s), {diffs} diff(s)")
        return 1 if diffs else 0
    parity_dir = root / "tests" / "fixtures" / "parity"
    features = sorted(p.name for p in parity_dir.iterdir() if p.is_dir()) if parity_dir.is_dir() else []
    if not features:
        print("fixture parity: 0 fixture pairs (none committed yet)")
        return 0
    total_pairs = total_diffs = 0
    for feature in features:
        pairs, diffs = run_feature(feature, root)
        total_pairs += pairs
        total_diffs += diffs
    print(f"fixture parity: {total_pairs} pair(s), {total_diffs} diff(s)")
    return 1 if total_diffs else 0


if __name__ == "__main__":
    sys.exit(main())
