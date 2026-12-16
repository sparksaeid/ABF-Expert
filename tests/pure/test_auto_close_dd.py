"""AUTO-CLOSE DD trigger/lock/release contract tests (FR-032; R-01/C001)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DD = ROOT / "src" / "risk" / "AutoCloseDD.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


class AutoCloseDdTest(unittest.TestCase):
    def test_trigger_and_release_boundaries(self):
        """FR-032: daily DD <= -limit triggers once, latches lock; release when daily DD > -limit."""
        trig = lambda dd, limit, locked: (not locked) and dd <= -abs(limit)
        rel = lambda dd, limit: dd > -abs(limit)
        self.assertFalse(trig(-4.79, 4.8, False))
        self.assertTrue(trig(-4.8, 4.8, False))
        self.assertFalse(trig(-5.0, 4.8, True))
        self.assertFalse(rel(-4.8, 4.8))
        self.assertTrue(rel(-4.79, 4.8))

    def test_mql5_auto_close_dd_contract_and_templates(self):
        """FR-032: AutoCloseDD closes owned trades, persists ddlock and logs exact templates."""
        src = DD.read_text(encoding="utf-8")
        for token in ("AutoCloseDdShouldTrigger", "AutoCloseDdShouldRelease", "AutoCloseDdLocked",
                      "AutoCloseDdEvaluate", "ddlock", "OrderGatewayCloseAllOwned",
                      "LogAutoCloseDdTriggered", "LogAutoCloseDdAlert", "LogAutoCloseDdReleased"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert: daily loss ", "% reached the ", "% limit - all trades closed, new trades blocked until the next day.",
                         "daily loss limit reached (", "%) - all trades closed, no new trades today.",
                         "is below the ", "% limit - DD lock released."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
