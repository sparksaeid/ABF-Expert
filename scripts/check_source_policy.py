#!/usr/bin/env python3
"""Static source-policy guard for ABF Expert MQL5 product source (NFR-002, SEC-002, SEC-004).

Rules enforced for .mq5/.mqh files under src/:
  dll-import            no #import / DllImport / LoadLibrary / GetProcAddress (no DLL imports)
  unauthorized-url      only the FR-054 allowlisted URL or observed UI label URL (Telegram tag) may appear
  unauthorized-webrequest  WebRequest calls only in src/news/FfNews.mqh, with the allowlisted URL present
  magic-zero            no literal magic=0/foreign-magic assignment in order/trade paths
  direct-trade-api      order/position mutation APIs only in src/entry/OrderGateway.mqh (own magic filter gate)

Line comments starting with // are skipped for rule matching.
shortcut: line-comment-only stripping (no block-comment parser); upgrade when src/ uses /* */ or multi-line directives.
Report only file/line/rule; never matched values. Exit 0 clean, 1 findings.
"""
import argparse
import re
import sys
from pathlib import Path

ALLOWED_URL = "https://nfs.faireconomy.media/ff_calendar_thisweek.json"
# Observed panel label/tooltip text (FR-001, Appendix B: ABF_TELEGRAM_TAG), not a network call.
ALLOWED_UI_URLS = {"https://t.me/abf_expert", "https://nfs.faireconomy.media"}
ALLOWED_WEBREQUEST_FILE = "src/news/FfNews.mqh"
ALLOWED_TRADE_GATEWAY = "src/entry/OrderGateway.mqh"
FORBIDDEN_IMPORT = re.compile(r"(?i)(^\s*#import\b|\b(?:DllImport|LoadLibrary|GetProcAddress)\b)")
URL_RE = re.compile(r"https?://[^\s\"'<>)]+")
WEBREQUEST_RE = re.compile(r"\bWebRequest\s*\(")
MAGIC_ZERO_RE = re.compile(r"(?i)\bmagic\w*\s*[:=]\s*0\b")
TRADE_API_RE = re.compile(
    r"\b(?:OrderSendAsync|OrderSend|OrderOpen|OrderClose|OrderModify|OrderDelete"
    r"|PositionOpen|PositionClosePartial|PositionClose|PositionModify)\s*\("
)


def scan_text(rel: str, text: str):
    findings = []
    rel_norm = rel.replace("\\", "/")
    has_allowed_url = ALLOWED_URL in text
    for line_no, line in enumerate(text.splitlines(), 1):
        code = line.strip()
        if not code or code.startswith("//"):
            continue
        if FORBIDDEN_IMPORT.search(code):
            findings.append((rel_norm, line_no, "dll-import"))
        for url in URL_RE.findall(code):
            if url != ALLOWED_URL and url not in ALLOWED_UI_URLS:
                findings.append((rel_norm, line_no, "unauthorized-url"))
        if WEBREQUEST_RE.search(code):
            if rel_norm != ALLOWED_WEBREQUEST_FILE:
                findings.append((rel_norm, line_no, "unauthorized-webrequest"))
            elif not has_allowed_url:
                findings.append((rel_norm, line_no, "webrequest-missing-allowlisted-url"))
        if MAGIC_ZERO_RE.search(code):
            findings.append((rel_norm, line_no, "magic-zero"))
        if TRADE_API_RE.search(code) and rel_norm != ALLOWED_TRADE_GATEWAY:
            findings.append((rel_norm, line_no, "direct-trade-api"))
    return findings


def scan_tree(root: Path):
    src = root / "src"
    findings = []
    scanned = 0
    if not src.is_dir():
        return scanned, findings
    for path in sorted(src.rglob("*")):
        if not path.is_file() or path.suffix.lower() not in {".mq5", ".mqh"}:
            continue
        scanned += 1
        rel = path.relative_to(root).as_posix()
        findings.extend(scan_text(rel, path.read_text(encoding="utf-8", errors="replace")))
    return scanned, findings


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=".")
    args = ap.parse_args()
    root = Path(args.root).resolve()
    scanned, findings = scan_tree(root)
    for rel, line, rule in findings:
        print(f"FAIL: {rel}:{line}: {rule}", file=sys.stderr)
    if findings:
        return 1
    print(f"source policy OK ({scanned} MQL5 file(s) scanned)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
