"""PROFIT TRAIL profit-threshold gate contract tests (FR-026; R-33/C134/C150/C151)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TRAIL = ROOT / "src" / "exit" / "Trailing.mqh"


def should_update(trail_on, ptrail_on, profit_pts, box_pts, cur_sl, new_sl, is_buy=True):
    if not trail_on and not ptrail_on:
        return False
    if not trail_on and ptrail_on and profit_pts < box_pts:
        return False
    return new_sl > cur_sl if is_buy else new_sl < cur_sl


class ProfitTrailTest(unittest.TestCase):
    def test_gate_matrix(self):
        """FR-026: PTRAIL alone blocks below box, moves after box; both ON immediate; OFF no move."""
        self.assertFalse(should_update(False, True, 90, 300, 99.0, 99.5))  # C134 profit90<box300
        self.assertTrue(should_update(False, True, 1, 1, 99.0, 99.5))      # C150/C151
        self.assertTrue(should_update(True, False, -10, 300, 99.0, 99.5))  # immediate at loss
        self.assertTrue(should_update(True, True, 0, 300, 99.0, 99.5))     # both ON immediate
        self.assertFalse(should_update(False, False, 500, 1, 99.0, 99.5))

    def test_mql5_profit_trail_contract(self):
        """FR-026: both-ON/TRAIL-only/PTRAIL-only branches exist in TrailingShouldUpdate."""
        src = TRAIL.read_text(encoding="utf-8")
        for token in ("TrailingShouldUpdate", "if(!trailOn && !ptrailOn)",
                      "if(!trailOn && ptrailOn && floatingProfitPoints < ptrailBoxPoints)",
                      "return TrailingIsFavorable"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
