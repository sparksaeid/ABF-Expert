#!/usr/bin/env python3
"""Redaction/privacy scan for ABF Expert tracked artifacts (SEC-001, SEC-003, FR-PRC-020).

Checks:
  --tree     scan working tree files (tracked + untracked, minus .gitignore) and forbidden paths
  --history  scan added lines in all git history for high-confidence private material
Report files/line/rule only; never prints matched values.

High-confidence rules: private keys, GitHub/AWS tokens, token assignments, autotrade
history object ids, non-redacted license strings, Windows user/machine paths, forbidden
binary/private extensions. It is a guardrail, not proof of complete redaction.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

FORBIDDEN_SUFFIX = {".ex5", ".ex4", ".set", ".pem", ".key", ".p12", ".pfx"}
FORBIDDEN_PREFIXES = ("reference/private/", "evidence/")
SKIP_SUFFIX = {".png", ".jpg", ".jpeg", ".gif", ".ico", ".pdf", ".zip", ".exe", ".dll", ".pyc", ".pyo"}
RULES = [
    ("private-key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("github-token", re.compile(r"\b(?:ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("aws-key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("secret-assignment", re.compile(r"(?i)\b(?:password|passwd|api[_-]?key|secret[_-]?key)\s*[:=]\s*['\"]?[A-Za-z0-9/+_-]{8,}")),
    ("autotrade-id", re.compile(r"\bautotrade\d+\b", re.I)),
    ("license-text", re.compile(r"License:\s*[A-Za-z0-9]")),
    ("machine-path", re.compile(r"(?<![A-Za-z0-9])[A-Za-z]:\\[^\s`\"']+")),
]


def git_lines(root: Path, *args: str):
    out = subprocess.run(["git", *args], cwd=root, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if out.returncode != 0:
        raise RuntimeError(out.stderr.strip() or "git command failed")
    return out.stdout.splitlines()


def scan_text(name: str, text: str, findings):
    for i, line in enumerate(text.splitlines(), 1):
        for rule, rx in RULES:
            if rx.search(line):
                findings.append(f"{name}:{i}: {rule}")


def scan_tree(root: Path):
    findings = []
    files = git_lines(root, "ls-files", "-co", "--exclude-standard")
    scanned = 0
    for rel in files:
        p = root / rel
        if not p.is_file() or "__pycache__" in p.parts:
            continue
        low = rel.lower()
        if rel.startswith(FORBIDDEN_PREFIXES):
            findings.append(f"{rel}: forbidden private path")
        suffix = p.suffix.lower()
        if suffix in FORBIDDEN_SUFFIX:
            findings.append(f"{rel}: forbidden extension {suffix}")
        if suffix in SKIP_SUFFIX:
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        scanned += 1
        scan_text(rel, text, findings)
    return scanned, findings


def scan_history(root: Path):
    findings = []
    log = subprocess.run(["git", "log", "-p", "--all", "--unified=0", "--format=commit %H"], cwd=root,
                         capture_output=True, text=True, encoding="utf-8", errors="replace")
    if log.returncode != 0:
        raise RuntimeError(log.stderr.strip() or "git log failed")
    commit = "unknown"
    path = "unknown"
    added = 0
    for line in log.stdout.splitlines():
        if line.startswith("commit "):
            commit = line.split()[1][:12]
        elif line.startswith("+++ b/"):
            path = line[6:]
        elif line.startswith("+") and not line.startswith("+++"):
            added += 1
            for rule, rx in RULES:
                if rule == "machine-path":
                    continue
                if rx.search(line[1:]):
                    findings.append(f"{commit}:{path}: {rule}")
    return added, findings


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=".")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--tree", action="store_true")
    mode.add_argument("--history", action="store_true")
    a = ap.parse_args()
    root = Path(a.root).resolve()
    try:
        if a.tree:
            scanned, findings = scan_tree(root)
            label = f"tree files scanned: {scanned}"
        else:
            added, findings = scan_history(root)
            label = f"history added lines scanned: {added}"
    except Exception as e:
        print(f"FAIL: {e}", file=sys.stderr)
        return 2
    for f in findings:
        print(f"FAIL: {f}", file=sys.stderr)
    if findings:
        return 1
    print(f"redaction {label}: clean")
    return 0


if __name__ == "__main__":
    sys.exit(main())
