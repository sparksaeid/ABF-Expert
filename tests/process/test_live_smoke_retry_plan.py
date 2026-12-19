"""Live-smoke retry plan safety guard (FR-TST-003, FR-PRC-019)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PLAN = ROOT / "docs" / "verification" / "live-smoke-retry-plan.md"


class LiveSmokeRetryPlanTest(unittest.TestCase):
    def test_plan_keeps_safety_allowlist_sequence_and_nonclaims(self):
        text = PLAN.read_text(encoding="utf-8")
        for needle in (
            "plan only; not evidence", "FR-TST-003 remains incomplete", "no `v1.0.0` tag",
            "owner blanket authorization 2026-12-19", "FR-PRC-019", "XAUUSD_l", "0.04", "990011",
            "magic-0", "pause automation", "positions_total=0", "orders_total=0",
            "SCREENSHOT OFF", "0.04*25% -> 0.01", "0.03*75% -> 0.02", "Below-minimum 25% skip",
            "ABF Expert: 1 position(s) skipped", "Partial 100%", "ABF_Journal",
            "not executed", "not parity evidence", "reference expert cannot be isolated",
        ):
            self.assertIn(needle, text)
        self.assertNotIn("result: pass", text.lower())


if __name__ == "__main__":
    unittest.main()
