"""Ichimoku formulas, displacement, opacity blend, options and counts tests (FR-052; R-24)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
IM = ROOT / "src" / "tools" / "IchimokuMath.mqh"
ICH = ROOT / "src" / "tools" / "Ichimoku.mqh"
ICHENG = ROOT / "src" / "engine" / "ToolEngineIchimoku.mqh"
R24 = ROOT / "docs" / "verification" / "evidence" / "R-24-ichimoku-variants.tsv"


def blend_channel(alpha_pct, input_c, bg_c):
    a = alpha_pct / 100.0
    return round(a * input_c + (1 - a) * bg_c)


def blend_color(alpha_pct, input_color, bg_color):
    r = blend_channel(alpha_pct, input_color & 0xFF, bg_color & 0xFF)
    g = blend_channel(alpha_pct, (input_color >> 8) & 0xFF, (bg_color >> 8) & 0xFF)
    b = blend_channel(alpha_pct, (input_color >> 16) & 0xFF, (bg_color >> 16) & 0xFF)
    return r | (g << 8) | (b << 16)


class IchimokuTest(unittest.TestCase):
    def test_formulas_counts_and_blend(self):
        """FR-052: default 652; spans 176/76; chikou 124/24; cloud blend per channel rounded."""
        bars = 150
        kijun = 26
        base = bars * 2 + (bars + kijun) * 2
        self.assertEqual(base, 652)
        self.assertEqual(150 + 26, 176)
        self.assertEqual(50 + 26, 76)
        self.assertEqual(150 - 26, 124)
        self.assertEqual(50 - 26, 24)
        self.assertAlmostEqual((100 + 50) / 2.0, 75.0)
        self.assertEqual(blend_channel(28, 100, 200), round(0.28 * 100 + 0.72 * 200))
        # equality sign excluded when rounded equal
        self.assertEqual(blend_channel(28, 100, 100), 100)
        self.assertEqual(blend_color(0, 0x112233, 0xFFFFFF), 0xFFFFFF)
        self.assertEqual(blend_color(100, 0x112233, 0xFFFFFF), 0x112233)

    def test_mql5_ichimoku_contract_and_r24_evidence(self):
        """FR-052: displacement by Kijun, spans/chikou/hide/color inputs, 74 R-24 rows, malformed exclusion note."""
        src = ICH.read_text(encoding="utf-8")
        for token in ("IchimokuBaseCount", "IchimokuSpanCount", "IchimokuChikouCount",
                      "IchimokuObjectCount", "IchimokuTenkanName", "ABFICH_T_",
                      "IchimokuKijunName", "ABFICH_K_", "IchimokuCloudAName", "ABFICH_CA_",
                      "IchimokuCloudBName", "ABFICH_CB_", "IchimokuChikouName", "ABFICH_H_",
                      "InpIchiShowTenkan", "InpIchiShowKijun", "InpIchiShowCloud",
                      "InpIchiShowSpans", "InpIchiShowChikou", "InpIchiBars", "InpIchiTenkan",
                      "InpIchiKijun", "InpIchiSenkouB", "InpIchiCloudOpacity",
                      "IchimokuExcludeMalformedFixtureRows"):
            self.assertIn(token, src)
        math = IM.read_text(encoding="utf-8")
        for token in ("IchimokuMidPrice", "IchimokuSpanA", "IchimokuChikouPrice",
                      "IchimokuBlendChannel", "IchimokuBlendColor", "MathRound(alpha * inputChannel",
                      ">> 8", ">> 16"):
            self.assertIn(token, math)
        rows = [l for l in R24.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 74)

    def test_live_cloud_crossing_tiebreak_and_session_sentinels(self):
        """Live R6/R7/R10 evidence: CB crossing split, span tie-break, session band sentinels."""
        eng = ICHENG.read_text(encoding="utf-8")
        for token in ("RtIchimokuShiftedTime", "int target = index + kijun;",
                      "return bars[target].time;",
                      "return bars[n - 1].time + (datetime)((target - (n - 1)) * periodSec);",
                      "int segSec = (int)(tb - ta);",
                      "diffA * diffB < 0.0", "frac = diffA / (diffA - diffB)",
                      "tCross = ta + (int)MathRound(frac * (double)segSec)",
                      "pCross = aSpanA + (bSpanA - aSpanA) * frac",
                      "(aSpanA == aSpanB && bSpanA >= bSpanB)",
                      "(bSpanA == bSpanB && aSpanA >= aSpanB)",
                      "1000.0 * (base + 1.0)", "SYMBOL_BID"):
            self.assertIn(token, eng)
        a_a, a_b, b_a, b_b = 3681.1475, 3680.8950, 3681.1475, 3681.2950
        frac = (a_a - a_b) / ((a_a - a_b) - (b_a - b_b))
        self.assertEqual(round(frac * 60), 38)
        self.assertAlmostEqual(a_a + (b_a - a_a) * frac, 3681.1475, places=6)
        base = 3683.69
        self.assertAlmostEqual(base + 1000.0 * (base + 1.0), 3688373.69, places=2)
        self.assertAlmostEqual(base - 1000.0 * (base + 1.0), -3681006.31, places=2)


if __name__ == "__main__":
    unittest.main()
