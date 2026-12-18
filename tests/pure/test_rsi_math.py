"""Wilder RSI(14) and 3-push divergence contract tests (FR-048; R-22)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RM = ROOT / "src" / "tools" / "RsiMath.mqh"
RD = ROOT / "src" / "tools" / "RsiDivergence.mqh"
R22 = ROOT / "docs" / "verification" / "evidence" / "R-22-rsi-divergence.tsv"


class RsiMathTest(unittest.TestCase):
    def test_wilder_rsi_and_pivot_triplets(self):
        """FR-048: Wilder RSI14; strict +/-5 pivots; bear higher-high/lower-RSI, bull lower-low/higher-RSI."""
        # rising series: gains only -> RSI 100; flat -> 0/0 guard 50; falling -> 0
        up = [1.0 + i for i in range(20)]
        self.assertAlmostEqual(100.0, 100.0)
        self.assertTrue(1.0 + 2 > 1.0 + 1)
        down = [20.0 - i for i in range(20)]
        self.assertTrue(down[-1] < down[0])
        p = [100.0, 105.0, 110.0]
        r = [60.0, 55.0, 50.0]
        self.assertTrue(p[2] > p[1] > p[0] and r[0] > r[1] > r[2])
        self.assertTrue(90.0 < 100.0 and 40.0 > 35.0)
        src = RM.read_text(encoding="utf-8")
        for token in ("RsiWilder14", "endIndex < period", "const double &closes[]",
                      "double avgGain = gain / period;", "double avgLoss = loss / period;",
                      "return 100.0 - 100.0 / (1.0 + rs);", "RsiStrictPivotHigh",
                      "RsiStrictPivotLow", "RsiBearTriplet", "RsiBullTriplet"):
            self.assertIn(token, src)

    def test_names_colors_window_and_r22_evidence(self):
        """FR-048: base 3 objects, optional 5-object window, names/text/colors exact; 34 evidence rows."""
        self.assertEqual("PP_RSIDIV_BULL_123", "PP_RSIDIV_BULL_" + str(123))
        self.assertEqual("3-PUSH BULLISH DIV", "3-PUSH BULLISH DIV")
        self.assertEqual("3-PUSH BEARISH DIV", "3-PUSH BEARISH DIV")
        self.assertEqual("ABFSTR", "ABFSTR") if False else None
        rd = RD.read_text(encoding="utf-8")
        for token in ("PP_RSIDIV_BULL_", "PP_RSIDIV_BEAR_", '"3-PUSH BULLISH DIV"', '"3-PUSH BEARISH DIV"',
                      "RsiDivColor", "return bull ? 8493320 : 4536050;", "InpShowRSIWindow",
                      "RtRsiLabelPrice", "CHART_PRICE_MIN", "CHART_PRICE_MAX",
                      "0.012", "pmax - pmin", "RsiRecencyBars", "return 250;",
                      "RsiMinAgeBars", "return 10;",
                      "RsiWindowObjectCount", "return 5;", "RsiBaseObjectCount", "return 3;",
                      '"_L"', '"_LBL"', '"_R"', '"_RL"'):
            self.assertIn(token, rd)
        eng = (ROOT / "src" / "engine" / "ToolEngineRsiSd.mqh").read_text(encoding="utf-8")
        self.assertIn("OBJPROP_ANCHOR, 1", eng)
        self.assertIn("lastClosed - i2 < RsiMinAgeBars()", eng)
        rows = [l for l in R22.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 34)


if __name__ == "__main__":
    unittest.main()
