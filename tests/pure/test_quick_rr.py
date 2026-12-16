"""Quick-RR 1..5 buttons contract tests (FR-018; C134/C135/R-11)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RR = ROOT / "src" / "entry" / "RrControls.mqh"


def tp_for(is_buy, price, sl, n):
    return price + n * (price - sl) if is_buy else price - n * (sl - price)


class QuickRrTest(unittest.TestCase):
    def test_quick_rr_distances_and_lock_retarget(self):
        """FR-018: n=1..5 gives TP distances 184/326/468/610/752 points at SL=100, spread=42."""
        entry, sl, price = 3700.0, 3699.0, 3700.42
        expected = [184, 326, 468, 610, 752]
        for n, pts in enumerate(expected, 1):
            tp = tp_for(True, price, sl, n)
            self.assertEqual(round((tp - entry) / 0.01), pts)
            self.assertAlmostEqual((tp - price) / (price - sl), float(n))
        # locked quick-RR retargets locked value
        locked_rr = 5.0
        src = RR.read_text(encoding="utf-8")
        for token in ("RrControlsQuickRr", "setup.tp = RrTakeProfit(setup.isBuy, livePrice, setup.sl, n);",
                      "if(state.locked)\n      state.lockedRr = n;"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
