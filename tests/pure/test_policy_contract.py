"""Source-policy guard contract tests (NFR-002, SEC-002, SEC-004).

Verifies the clean tree passes and planted forbidden DLL import, unauthorized URL/WebRequest
and magic-zero order paths fail. Runs the real CLI against temporary src trees.
"""
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts" / "check_source_policy.py"
ALLOWED_URL = "https://nfs.faireconomy.media/ff_calendar_thisweek.json"


def run_policy(root):
    return subprocess.run(
        [sys.executable, str(SCRIPT), "--root", str(root)],
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )


class SourcePolicyTest(unittest.TestCase):
    def test_clean_repo_source_passes(self):
        """NFR-002, SEC-002, SEC-004: clean src tree has no policy findings."""
        proc = run_policy(ROOT)
        self.assertEqual(proc.returncode, 0, proc.stderr)

    def test_planted_dll_import_fails(self):
        """NFR-002: a planted #import/.dll load must fail the guard."""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "bad.mqh"
            p.parent.mkdir(parents=True)
            p.write_text('#import "user32.dll"\n', encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("dll-import", proc.stderr)

    def test_planted_unauthorized_url_and_webrequest_fail(self):
        """SEC-002: only the FR-054 URL and FfNews WebRequest location are allowed."""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "other.mqh"
            p.parent.mkdir(parents=True)
            p.write_text('string u = "https://evil.example/x";\n', encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("unauthorized-url", proc.stderr)
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "panel" / "Label.mqh"
            p.parent.mkdir(parents=True)
            p.write_text('string tag = "https://t.me/abf_expert";\n', encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "other.mqh"
            p.parent.mkdir(parents=True)
            p.write_text(f'void f() {{ WebRequest(0, "{ALLOWED_URL}", "", 0, "", 0); }}\n', encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("unauthorized-webrequest", proc.stderr)

    def test_allowlisted_ffnews_webrequest_passes(self):
        """SEC-002: allowlisted URL + WebRequest in src/news/FfNews.mqh is accepted."""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "news" / "FfNews.mqh"
            p.parent.mkdir(parents=True)
            p.write_text(
                f'const string NewsUrl = "{ALLOWED_URL}";\n'
                'void f() { WebRequest(0, NewsUrl, "", 0, "", 0); }\n',
                encoding="utf-8",
            )
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 0, proc.stderr)

    def test_planted_magic_zero_order_path_fails(self):
        """SEC-004: literal magic=0 in an order path must fail the guard."""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "entry" / "OrderGateway.mqh"
            p.parent.mkdir(parents=True)
            p.write_text('void f() { OrderSend(sym, OP_BUY, 0.01, ask, 3, 0, 0, "x", magic=0); }\n', encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("magic-zero", proc.stderr)

    def test_direct_trade_api_only_allowed_in_order_gateway(self):
        """SEC-004: order/position mutation APIs outside the central gateway are rejected."""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "exit" / "bad.mqh"
            p.parent.mkdir(parents=True)
            p.write_text("void f() { PositionClose(ticket, 0.01); }\n", encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("direct-trade-api", proc.stderr)
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "src" / "entry" / "OrderGateway.mqh"
            p.parent.mkdir(parents=True)
            p.write_text("void f(long magic) { OrderSend(sym, OP_BUY, 0.01, ask, 3, 0, 0, \"x\", magic); }\n",
                         encoding="utf-8")
            proc = run_policy(tmp)
        self.assertEqual(proc.returncode, 0, proc.stderr)


if __name__ == "__main__":
    unittest.main()
