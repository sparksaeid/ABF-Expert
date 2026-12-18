#!/usr/bin/env python3
"""Validate specs/state.json and release-status consistency.

Checks: required keys and enums; source SHA-256 (if present); and FR-PRC-017 agreement
across specs/state.json, README.md, BOARD.md, CHANGELOG.md and git tag. When released,
VERSION, CHANGELOG and the git tag must agree; when not released, no tag/VERSION claim for
the target release may exist and CHANGELOG uses [Unreleased]. Usage: check_state.py
[--root DIR] [--state PATH]
"""
import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

REQUIRED = ["phase", "current_feature", "phase_status", "release", "release_status",
            "deployment_status", "next_action", "repository", "branch"]
RELEASE = {"unreleased", "candidate", "released"}
DEPLOY = {"not_deployed", "deployed", "rolled_back"}
SEMVER = re.compile(r"^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$")
STATUS_RE = re.compile(
    r"(?im)^\s*(?:[-*]\s*)?(?:\*\*)?Release status:(?:\*\*)?\s*`?([A-Za-z]+)`?"
)


def git_tags(root: Path):
    try:
        out = subprocess.run(["git", "tag", "--list"], cwd=root, capture_output=True, text=True, check=True)
        return set(out.stdout.split())
    except Exception:
        return None


def check_status_artifacts(root: Path, rel: str, status: str, errors: list):
    """Enforce FR-PRC-017 agreement across README, BOARD and CHANGELOG."""
    readme = root / "README.md"
    board = root / "BOARD.md"
    changelog = root / "CHANGELOG.md"
    for path, name in ((readme, "README.md"), (board, "BOARD.md"), (changelog, "CHANGELOG.md")):
        if not path.exists():
            errors.append(f"{name} missing (FR-PRC-017 release-status consistency)")
    for path, name in ((readme, "README.md"), (board, "BOARD.md")):
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        found = [m.group(1).lower() for m in STATUS_RE.finditer(text)]
        if found != [status]:
            errors.append(f"{name} Release status {found or 'missing'} != state '{status}'")
    if changelog.exists():
        text = changelog.read_text(encoding="utf-8", errors="replace")
        has_unreleased = re.search(r"(?m)^##\s*\[Unreleased\]", text) is not None
        has_target = re.search(rf"(?m)^##\s*\[{re.escape(rel)}\]", text) is not None
        if status == "released":
            if not has_target:
                errors.append(f"CHANGELOG has no section for {rel}")
        else:
            if not has_unreleased:
                errors.append("CHANGELOG has no [Unreleased] section while not released")
            if has_target:
                errors.append(f"CHANGELOG has [{rel}] section while release_status is '{status}'")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", default=".")
    ap.add_argument("--state", default="specs/state.json")
    a = ap.parse_args()
    root = Path(a.root).resolve()
    sp = root / a.state
    errors = []
    if not sp.exists():
        print(f"FAIL: {a.state} not found", file=sys.stderr)
        return 2
    try:
        st = json.loads(sp.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        print(f"FAIL: invalid JSON: {e}", file=sys.stderr)
        return 1
    for k in REQUIRED:
        if k not in st:
            errors.append(f"missing key '{k}'")
    rel = st.get("release", "")
    if not SEMVER.match(str(rel)):
        errors.append(f"release '{rel}' is not SemVer")
    if st.get("release_status") not in RELEASE:
        errors.append(f"release_status must be one of {sorted(RELEASE)}")
    if st.get("deployment_status") not in DEPLOY:
        errors.append(f"deployment_status must be one of {sorted(DEPLOY)}")
    if st.get("deployment_status") == "deployed" and st.get("release_status") != "released":
        errors.append("deployed requires release_status 'released'")
    if not str(st.get("next_action", "")).strip():
        errors.append("next_action is empty")
    src = st.get("source") or {}
    if src.get("path") and src.get("sha256"):
        p = root / src["path"]
        if not p.exists():
            errors.append(f"source file {src['path']} missing")
        elif hashlib.sha256(p.read_bytes()).hexdigest() != src["sha256"]:
            errors.append("source SHA-256 does not match (source changed without a recorded revision)")
    tags = git_tags(root)
    status = st.get("release_status")
    check_status_artifacts(root, str(rel), str(status), errors)
    v = root / "VERSION"
    if status == "released":
        if not v.exists():
            errors.append(f"VERSION file missing for a released state ({rel})")
        elif v.read_text(encoding="utf-8").strip() != rel:
            errors.append(f"VERSION file != state release {rel}")
        if tags is not None and f"v{rel}" not in tags:
            errors.append(f"git tag v{rel} missing for a released state")
    else:
        if v.exists() and v.read_text(encoding="utf-8").strip() == rel:
            errors.append(f"VERSION file claims {rel} while release_status is '{status}'")
        if tags is not None and f"v{rel}" in tags:
            errors.append(f"git tag v{rel} exists but release_status is '{status}'")
    for e in errors:
        print(f"FAIL: {e}", file=sys.stderr)
    if errors:
        return 1
    print("state OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
