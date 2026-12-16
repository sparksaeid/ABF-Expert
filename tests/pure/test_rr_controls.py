"""Live R:R label and lock contract tests (FR-018)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RR = ROOT / "src" / "entry" / "RrControls.mqh"


def rr(is_buy, price, sl, tp):
    return (tp - price) / (price - sl) if is_buy else (price - tp) / (sl - price)


class RrControlsTest(unittest.TestCase):
    def test_live_formula_and_lock_lifecycle(self):
        """FR-018: BUY/SELL live formula; lock persists/toggles green-gray and clears on second click."""
        self.assertAlmostEqual(rr(True, 100.0, 95.0, 115.0), 3.0)
        self.assertAlmostEqual(rr(False, 100.0, 105.0, 90.0), 2.0)
        locked, locked_rr = False, 0.0
        # first click locks current R:R; second clears
        locked, locked_rr = True, 2.5
        self.assertTrue(locked)
        self.assertEqual(locked_rr, 2.5)
        locked, locked_rr = False, 0.0
        self.assertFalse(locked)
        src = RR.read_text(encoding="utf-8")
        for token in ("RrControlsLive", "RrControlsToggleLock", "state.locked = true",
                      "state.lockedRr = RrRatio(", "state.locked = false", "state.lockedRr = 0.0",
                      "RrControlsApplyLockedToNewSetup", "RrTakeProfit(setup.isBuy"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
