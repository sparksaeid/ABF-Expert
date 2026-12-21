#!/usr/bin/env python3
"""Redaction/privacy scan for ABF Expert tracked artifacts (SEC-001, SEC-003, FR-PRC-020).

Checks:
  --tree     scan tracked/untracked text files and images (PNG metadata + reviewed image manifest) and
             forbidden extensions/private paths
  --history  scan added lines in all git history for high-confidence private material (including
             machine paths) and flag historical image blobs that differ from the reviewed manifest
Report files/line/rule only; never prints matched values.

Rules: private keys, GitHub/AWS tokens, token assignments, autotrade history object ids, non-redacted
license strings, Windows drive/UNC machine paths, and tracked image manifest/metadata review. It is
a guardrail, not proof of complete redaction (pixel content is reviewed via the manifest, not OCR).
"""
import argparse
import csv
import hashlib
import io
import re
import struct
import subprocess
import sys
import zlib
from pathlib import Path

FORBIDDEN_SUFFIX = {".ex5", ".ex4", ".set", ".pem", ".key", ".p12", ".pfx"}
FORBIDDEN_PREFIXES = ("reference/private/", "evidence/")
IMAGE_SUFFIX = {".png", ".jpg", ".jpeg", ".gif", ".bmp", ".webp"}
SKIP_SUFFIX = {".ico", ".pdf", ".zip", ".exe", ".dll", ".pyc", ".pyo"}
IMAGE_MANIFEST = Path("docs/verification/evidence/redaction-image-manifest.tsv")
RULES = [
    ("private-key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("github-token", re.compile(r"\b(?:ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("aws-key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("secret-assignment", re.compile(r"(?i)\b(?:password|passwd|api[_-]?key|secret[_-]?key)\s*[:=]\s*['\"]?[A-Za-z0-9/+_-]{8,}")),
    ("autotrade-id", re.compile(r"\bautotrade\d+\b", re.I)),
    ("license-text", re.compile(r"License:\s*[A-Za-z0-9]")),
    ("machine-path", re.compile(r"(?<![A-Za-z0-9])(?:[A-Za-z]:[\\/]|\\\\[A-Za-z0-9_.-]+\\)[^\s`\"']+")),
]


def git_lines(root: Path, *args: str):
    out = subprocess.run(["git", *args], cwd=root, capture_output=True, text=True,
                         encoding="utf-8", errors="replace")
    if out.returncode != 0:
        raise RuntimeError(out.stderr.strip() or "git command failed")
    return out.stdout.splitlines()


def scan_text(name: str, text: str, findings):
    for i, line in enumerate(text.splitlines(), 1):
        for rule, rx in RULES:
            if rx.search(line):
                findings.append(f"{name}:{i}: {rule}")


def load_image_manifest(root: Path):
    path = root / IMAGE_MANIFEST
    if not path.exists():
        return {}, ["image manifest missing: " + IMAGE_MANIFEST.as_posix()]
    rows = {}
    errors = []
    with path.open(encoding="utf-8", newline="") as fh:
        for row in csv.DictReader(fh, delimiter="\t"):
            rel = (row.get("file") or "").strip()
            if not rel:
                errors.append("image manifest row without file")
                continue
            if rel in rows:
                errors.append(f"{rel}: duplicate image manifest row")
            rows[rel] = row
            for field in ("sha256", "bytes", "width_px", "height_px", "review", "notes"):
                if not (row.get(field) or "").strip():
                    errors.append(f"{rel}: image manifest missing {field}")
            if not (row.get("review") or "").startswith("reviewed-"):
                errors.append(f"{rel}: image manifest review not marked reviewed-*")
    return rows, errors


def png_text_chunks(data: bytes):
    if not data.startswith(b"\x89PNG\r\n\x1a\n"):
        return []
    pos = 8
    texts = []
    while pos + 8 <= len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        ctype = data[pos + 4:pos + 8]
        if pos + 12 + length > len(data):
            break
        payload = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if ctype == b"tEXt":
            _, _, text = payload.partition(b"\0")
            texts.append(text.decode("latin-1", errors="replace"))
        elif ctype == b"zTXt":
            _, _, rest = payload.partition(b"\0")
            if len(rest) > 1:
                try:
                    texts.append(zlib.decompress(rest[1:]).decode("latin-1", errors="replace"))
                except zlib.error:
                    pass
        elif ctype == b"iTXt":
            parts = payload.split(b"\0", 2)
            if len(parts) == 3:
                rest = parts[2]
                if len(rest) >= 2:
                    flag, _method, rest = rest[0], rest[1], rest[2:]
                    # skip language tag and translated keyword
                    for _ in range(2):
                        if b"\0" in rest:
                            _, rest = rest.split(b"\0", 1)
                    if flag == 1:
                        try:
                            rest = zlib.decompress(rest)
                        except zlib.error:
                            rest = b""
                    texts.append(rest.decode("utf-8", errors="replace"))
        elif ctype == b"IEND":
            break
    return texts


def png_dimensions(data: bytes):
    if data.startswith(b"\x89PNG\r\n\x1a\n") and len(data) >= 24:
        return struct.unpack(">II", data[16:24])
    return None


def scan_images(root: Path, findings):
    manifest, errors = load_image_manifest(root)
    findings.extend(errors)
    tracked = git_lines(root, "ls-files", "-co", "--exclude-standard")
    tracked_set = set(tracked)
    images = [rel for rel in tracked if Path(rel).suffix.lower() in IMAGE_SUFFIX]
    for rel in images:
        p = root / rel
        if not p.is_file():
            continue
        data = p.read_bytes()
        row = manifest.get(rel)
        if row is None:
            findings.append(f"{rel}: image not in redaction image manifest")
        else:
            if hashlib.sha256(data).hexdigest() != row["sha256"]:
                findings.append(f"{rel}: image manifest sha256 mismatch")
            if str(len(data)) != row["bytes"]:
                findings.append(f"{rel}: image manifest bytes mismatch")
            dims = png_dimensions(data)
            if dims and (str(dims[0]), str(dims[1])) != (row["width_px"], row["height_px"]):
                findings.append(f"{rel}: image manifest dimensions mismatch")
        for text in png_text_chunks(data):
            scan_text(rel + "#png-text", text, findings)
    for rel in sorted(set(manifest) - set(images)):
        findings.append(f"{rel}: image manifest entry not tracked")
    return len(images)


def scan_tree(root: Path):
    findings = []
    files = git_lines(root, "ls-files", "-co", "--exclude-standard")
    scanned = 0
    for rel in files:
        p = root / rel
        if not p.is_file() or "__pycache__" in p.parts:
            continue
        if rel.startswith(FORBIDDEN_PREFIXES):
            findings.append(f"{rel}: forbidden private path")
        suffix = p.suffix.lower()
        if suffix in FORBIDDEN_SUFFIX:
            findings.append(f"{rel}: forbidden extension {suffix}")
        if suffix in IMAGE_SUFFIX or suffix in SKIP_SUFFIX:
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        scanned += 1
        scan_text(rel, text, findings)
    scanned += scan_images(root, findings)
    return scanned, findings


def blob_sha256(root: Path, blob: str, cache: dict):
    if blob not in cache:
        out = subprocess.run(["git", "cat-file", "blob", blob], cwd=root, capture_output=True)
        cache[blob] = hashlib.sha256(out.stdout).hexdigest() if out.returncode == 0 else None
    return cache[blob]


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
                if rx.search(line[1:]):
                    findings.append(f"{commit}:{path}: {rule}")
    manifest, _errors = load_image_manifest(root)
    image_log = subprocess.run(
        ["git", "log", "--all", "--format=commit %H", "--raw", "--no-renames", "--",
         "*.png", "*.jpg", "*.jpeg", "*.gif", "*.bmp", "*.webp"],
        cwd=root, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if image_log.returncode != 0:
        raise RuntimeError(image_log.stderr.strip() or "git image log failed")
    current_commit = "unknown"
    cache = {}
    for line in image_log.stdout.splitlines():
        if line.startswith("commit "):
            current_commit = line.split()[1][:12]
        elif line.startswith(":") and "\t" in line:
            meta, rel = line.split("\t", 1)
            parts = meta.split()
            if len(parts) < 5:
                continue
            new_blob = parts[3]
            if set(new_blob) == {"0"}:
                continue
            row = manifest.get(rel)
            actual = blob_sha256(root, new_blob, cache)
            if row is None or actual is None or actual != row.get("sha256"):
                findings.append(f"{current_commit}:{rel}: historical-image")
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
