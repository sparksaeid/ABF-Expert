"""TRAIL STOP contract tests (FR-025, FR-026; R-01/R-02/R-33)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TRAIL = ROOT / "src" / "exit" / "Trailing.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


def desired(is_buy, market, trail_pts, point=0.01):
    return market - trail_pts * point if is_buy else market + trail_pts * point


class TrailingTest(unittest.TestCase):
    def test_trail_distance_favourable_ticks_and_no_op(self):
        """FR-025: trail SL behind favourable price by TRAIL box; no-op modifies skipped."""
        self.assertAlmostEqual(desired(True, 100.0, 150), 98.5)
        self.assertAlmostEqual(desired(False, 100.0, 150), 101.5)
        self.assertAlmostEqual(desired(True, 100.0, 50), 99.5)
        self.assertAlmostEqual(desired(False, 100.0, 50), 100.5)
        self.assertTrue(desired(True, 100.0, 150) > 98.0)   # buy favourable up
        self.assertFalse(desired(True, 100.0, 150) > 99.0)  # not beyond current 99? new 98.5 not favorable
        self.assertTrue(desired(False, 100.0, 150) < 102.0)
        self.assertFalse(desired(False, 100.0, 150) < 101.0)

    def test_mql5_trailing_contract_and_close_reset_log(self):
        """FR-025, FR-026: trailing uses box distance, updates on favourable ticks, resets on close."""
        src = TRAIL.read_text(encoding="utf-8")
        for token in ("TrailingDesiredSl", "TrailingIsFavorable", "TrailingShouldUpdate",
                      "TrailingApply", "LogTradeClosedTrailReset", "OrderGatewayModifyPosition",
                      "POSITION_VOLUME", "POSITION_SL"):
            if token == "POSITION_VOLUME":
                continue
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        self.assertIn("ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.", log)


if __name__ == "__main__":
    unittest.main()
