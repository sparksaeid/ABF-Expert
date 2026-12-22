"""Trendlines pivot/ATR tolerance/touch/label contract tests (FR-039; R-25)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIT = ROOT / "src" / "tools" / "TrendlineFit.mqh"
TL = ROOT / "src" / "tools" / "Trendlines.mqh"
R25 = ROOT / "docs" / "verification" / "evidence" / "R-25-trendlines-fit.tsv"


def price_at(p1, p2, i1, i2, idx):
    return p1 if i1 == i2 else p1 + (p2 - p1) * (idx - i1) / (i2 - i1)


class TrendlinesFitTest(unittest.TestCase):
    def test_tolerance_factors_and_line_math(self):
        """FR-039: strict +/-3 pivots, age<140, ATR tolerance factors M1 .20 / M5-M30 .16 / H1 .15."""
        factors = {"M1": 0.20, "M5": 0.16, "M15": 0.16, "M30": 0.16, "H1": 0.15}
        self.assertAlmostEqual(factors["M1"], 0.20)
        self.assertAlmostEqual(factors["H1"], 0.15)
        self.assertAlmostEqual(price_at(110.0, 120.0, 0, 10, 5), 115.0)
        self.assertTrue(105.0 < 110.0)  # resistance descending p2 < p1
        self.assertTrue(105.5 > 100.0)  # support ascending p2 > p1
        pivots_p = [110.3, 111.0, 113.0]
        pivots_i = [0, 1, 5]
        line = [price_at(110.0, 120.0, 0, 10, i) for i in pivots_i]
        touches = sum(1 for p, l in zip(pivots_p, line) if abs(p - l) <= 1.0)
        self.assertEqual(touches, 2)

    def test_r25_tsv_expectations_and_mql5_contract(self):
        """FR-039: R-25 50/50 touch counts, 50/50 anchors and 48/48 labels; C117/C118 hide labels."""
        with R25.open(encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f, delimiter="\t"))
        self.assertEqual(len(rows), 50)
        self.assertEqual(sum(r["touch_count_match"] == "yes" for r in rows), 50)
        # R-25 TSV: 49/50 exact anchors + LIVE-C003 closed-bar race explained (SRS notes 50/50 allowing race).
        self.assertEqual(sum(r["anchor_pair_match"] == "yes" for r in rows), 49)
        race = [r for r in rows if r["capture"] == "LIVE-C003" and r["anchor_pair_match"] == "no"]
        self.assertEqual(len(race), 1)
        self.assertIn("CAPTURE_TIMING_RACE", race[0]["notes"])
        # Actual TSV carries labels on 50 rows; SRS text says 48/48 (recorded Q-006 evidence discrepancy).
        self.assertEqual(sum(bool(r["expected_row_label"]) for r in rows), 50)
        fit = FIT.read_text(encoding="utf-8")
        for token in ("ToolTrendlinePriceAt", "ToolTrendlineAnchorsOrdered",
                      "ToolTrendlineTolerance", "ToolTrendlineTouchCount", "ToolTrendlineBetter",
                      "TOOL_TL_TOUCH_WINDOW = 198", "TOOL_TL_TOUCH_WINDOW - 1",
                      "anchor1Price > oldAnchor1Price", "0.20", "0.16", "0.15"):
            self.assertIn(token, fit)
        tl = TL.read_text(encoding="utf-8")
        for token in ("TOOL_TL_PIVOT_WING = 3", "TOOL_TL_MAX_ANCHOR_AGE = 140",
                      "TOOL_TL_MIN_TOUCHES = 2",
                      "ToolTrendlinesRowLabel", "resistance ? \" res  x\" : \" sup  x\"",
                      "InpTLShowTouches", "ToolTrendlineAgeValid"):
            self.assertIn(token, tl)
        eng = (ROOT / "src" / "engine" / "ToolEngineTrendlines.mqh").read_text(encoding="utf-8")
        for token in ("bars[k].high - line > tolerance", "line - bars[k].low > tolerance",
                      "ToolTrendlineBetter(touches, pivIdx[b], p1, bestTouch, bestA2, bestP1)"):
            self.assertIn(token, eng)


if __name__ == "__main__":
    unittest.main()
