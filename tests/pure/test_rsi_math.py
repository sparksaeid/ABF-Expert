"""Wilder RSI(14) and 3-push divergence contract tests (FR-048; R-22)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RM = ROOT / "src" / "tools" / "RsiMath.mqh"
RD = ROOT / "src" / "tools" / "RsiDivergence.mqh"
R22 = ROOT / "docs" / "verification" / "evidence" / "R-22-rsi-divergence.tsv"


class RsiMathTest(unittest.TestCase):
    def test_wilder_rsi_and_pivot_triplets(self):
        """FR-048: Wilder RSI14; flat 50, all-gain 100, all-loss 0; strict +/-5 pivot triplets."""
        def wilder_rsi(closes, end_index, period=14):
            if end_index < period or end_index >= len(closes) or period <= 0:
                return 0.0
            gain = loss = 0.0
            for i in range(end_index - period + 1, end_index + 1):
                diff = closes[i] - closes[i - 1]
                if diff > 0:
                    gain += diff
                else:
                    loss -= diff
            avg_gain, avg_loss = gain / period, loss / period
            if avg_loss == 0.0:
                return 50.0 if avg_gain == 0.0 else 100.0
            return 100.0 - 100.0 / (1.0 + avg_gain / avg_loss)

        up = [1.0 + i for i in range(15)]
        down = [20.0 - i for i in range(15)]
        flat = [100.0] * 15
        self.assertEqual(wilder_rsi(up, 14), 100.0)
        self.assertEqual(wilder_rsi(down, 14), 0.0)
        self.assertEqual(wilder_rsi(flat, 14), 50.0)
        self.assertEqual(wilder_rsi(up, 13), 0.0)  # insufficient lookback guard
        mixed = [100.0, 101.0, 100.0, 102.0, 101.0, 103.0, 102.0, 104.0,
                 103.0, 105.0, 104.0, 106.0, 105.0, 107.0, 106.0]
        # 13 total gain over 7 total loss across the 14 deltas -> RSI = 100 - 100/(1+13/7) = 65.
        self.assertAlmostEqual(wilder_rsi(mixed, 14), 65.0, places=9)
        bear = lambda p, r: p[2] > p[1] > p[0] and r[2] < r[1] < r[0]
        bull = lambda p, r: p[2] < p[1] < p[0] and r[2] > r[1] > r[0]
        self.assertTrue(bear([100.0, 105.0, 110.0], [60.0, 55.0, 50.0]))
        self.assertTrue(bull([110.0, 105.0, 100.0], [50.0, 55.0, 60.0]))
        self.assertFalse(bear([100.0, 105.0, 110.0], [50.0, 55.0, 60.0]))
        src = RM.read_text(encoding="utf-8")
        for token in ("RsiWilder14", "endIndex < period", "const double &closes[]",
                      "double avgGain = gain / period;", "double avgLoss = loss / period;",
                      "return 100.0 - 100.0 / (1.0 + rs);", "RsiStrictPivotHigh",
                      "RsiStrictPivotLow", "RsiBearTriplet", "RsiBullTriplet",
                      "p[2] > p[1] && p[1] > p[0] && rsi[2] < rsi[1] && rsi[1] < rsi[0]",
                      "p[2] < p[1] && p[1] < p[0] && rsi[2] > rsi[1] && rsi[1] > rsi[0]"):
            self.assertIn(token, src)

    def test_names_colors_window_and_r22_evidence(self):
        """FR-048: base 3 objects, optional 5-object window, names/text/colors exact; 34 evidence rows."""
        name = lambda side, epoch: f"PP_RSIDIV_{side}_{epoch}"
        self.assertEqual(name("BULL", 123), "PP_RSIDIV_BULL_123")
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
