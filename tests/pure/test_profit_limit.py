"""PROFIT LIMIT latch/alert/release contract tests (FR-030; C108/R-01)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PL = ROOT / "src" / "risk" / "ProfitLimit.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


class ProfitLimitTest(unittest.TestCase):
    def test_trigger_release_and_latch_rules(self):
        """FR-030: trigger once at/above limit, latch LOCKED, release below limit, blocked message while locked."""
        trigger = lambda daily, limit, locked: (not locked) and daily >= limit
        release = lambda daily, limit: daily < limit
        self.assertTrue(trigger(1.0, 0.5, False))
        self.assertTrue(trigger(0.5, 0.5, False))
        self.assertFalse(trigger(1.0, 0.5, True))   # already locked -> no re-trigger latch
        self.assertTrue(release(0.49, 0.5))
        self.assertFalse(release(0.5, 0.5))
        src = PL.read_text(encoding="utf-8")
        self.assertIn("return !locked && dailyProfitPct >= limitPct;", src)
        self.assertIn("return dailyProfitPct < limitPct;", src)

    def test_mql5_templates_and_state_contract(self):
        """FR-030: exact trigger/Alert/blocked/release templates and lock persistence key exist."""
        src = PL.read_text(encoding="utf-8")
        for token in ("ProfitLimitShouldTrigger", "ProfitLimitShouldRelease", "ProfitLimitLocked",
                      "ProfitLimitEvaluate", "plock", "OrderGatewayCloseAllOwned", "LogProfitLimitTriggered",
                      "LogProfitLimitAlert", "LogProfitLimitReleased"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("daily profit %...".replace("%...", ""),
                         "reached the ", "% limit - all trades closed, new trades blocked until the next day.",
                         "daily profit limit reached (", "%) - all trades closed, no new trades today.",
                         "the daily profit limit (PROFIT LIMIT ",
                         "new trades are blocked until the next trading day.",
                         "profit lock released."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
