#!/usr/bin/env python3
"""Sync/check the Spec Kit constitution mirror from the canonical docs/constitution.md."""
import argparse
import sys
from pathlib import Path

CANONICAL = Path("docs/constitution.md")
MIRROR = Path(".specify/memory/constitution.md")
HEADER = (
    "<!-- GENERATED MIRROR of docs/constitution.md — do not edit directly.\n"
    "     Edit docs/constitution.md and run: python scripts/sync_constitution.py --write -->\n\n"
)


def norm(text: str) -> str:
    return text.replace("\r\n", "\n").replace("\r", "\n")


def expected(root: Path) -> bytes:
    text = norm((root / CANONICAL).read_text(encoding="utf-8"))
    return (HEADER + text).encode("utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--check", action="store_true")
    ap.add_argument("--root", default=".")
    a = ap.parse_args()
    root = Path(a.root).resolve()
    if not (root / CANONICAL).exists():
        print(f"FAIL: canonical constitution missing: {CANONICAL}", file=sys.stderr)
        return 2
    want = expected(root)
    mirror = root / MIRROR
    if a.write:
        mirror.parent.mkdir(parents=True, exist_ok=True)
        mirror.write_bytes(want)
        print(f"wrote {MIRROR}")
        return 0
    if not mirror.exists():
        print(f"FAIL: mirror missing: {MIRROR} (run --write)", file=sys.stderr)
        return 1
    if norm(mirror.read_text(encoding="utf-8")).encode("utf-8") != want:
        print("FAIL: constitution mirror is stale (run scripts/sync_constitution.py --write)", file=sys.stderr)
        return 1
    print("constitution mirror OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
