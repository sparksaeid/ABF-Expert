"""FVG M1 3-bar detection, bounds, fill state and object-name tests (FR-044; R-27)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FVG = ROOT / "src" / "tools" / "Fvg.mqh"


class Bar:
    def __init__(self, t, high, low, close, volume=10):
        self.time, self.high, self.low, self.close, self.volume = t, high, low, close, volume


def detect(bars, i, last):
    if i < 2:
        return None
    a, c = i - 2, i
    if bars[c].low > bars[a].high:
        return {"bull": True, "top": bars[c].low, "bottom": bars[a].high,
                "time1": bars[a].time, "time2": bars[last].time + 1200, "c": c}
    if bars[c].high < bars[a].low:
        return {"bull": False, "top": bars[a].low, "bottom": bars[c].high,
                "time1": bars[a].time, "time2": bars[last].time + 1200, "c": c}
    return None


def state(fill, price, top, bottom):
    if fill >= 1.0:
        return -1
    if fill <= 0.0:
        return 0
    if bottom <= price <= top:
        return 2
    return 1


class FvgRulesTest(unittest.TestCase):
    def test_bull_bear_detection_bounds_and_state_cutoffs(self):
        """FR-044: bull low[c]>high[a], bear high[c]<low[a]; bounds/times; Fresh/Tested/Partially/removed."""
        bull = [Bar(0, 10, 9, 9.5), Bar(60, 10.5, 9.8, 10.2), Bar(120, 12, 11, 11.5)]
        z = detect(bull, 2, 2)
        self.assertTrue(z["bull"])
        self.assertAlmostEqual(z["top"], 11.0)
        self.assertAlmostEqual(z["bottom"], 10.0)
        self.assertEqual(z["time1"], 0)
        self.assertEqual(z["time2"], 120 + 1200)
        bear = [Bar(0, 11, 10, 10.5), Bar(60, 10.2, 9.5, 9.8), Bar(120, 9.2, 8.5, 9.0)]
        z2 = detect(bear, 2, 2)
        self.assertFalse(z2["bull"])
        self.assertAlmostEqual(z2["top"], 10.0)
        self.assertAlmostEqual(z2["bottom"], 9.2)
        self.assertEqual(state(0.0, 102.0, 105.0, 100.0), 0)
        self.assertEqual(state(0.5, 99.0, 105.0, 100.0), 1)
        self.assertEqual(state(0.5, 102.0, 105.0, 100.0), 2)
        self.assertEqual(state(0.87, 99.0, 105.0, 100.0), 1)
        self.assertEqual(state(0.87, 102.0, 105.0, 100.0), 2)
        self.assertEqual(state(1.0, 102.0, 105.0, 100.0), -1)
        none = [Bar(0, 10, 9, 9.5), Bar(60, 11, 9.5, 10), Bar(120, 11.5, 9.6, 10.2)]
        self.assertIsNone(detect(none, 2, 2))
        src = FVG.read_text(encoding="utf-8")
        for token in ("FvgDetectAt", "bars[c].low > bars[a].high", "bars[c].high < bars[a].low",
                      "zone.top = bars[c].low;", "zone.bottom = bars[a].high;",
                      "zone.time1 = bars[a].time;", "bars[lastIndex].time + 20 * PeriodSeconds(PERIOD_CURRENT)",
                      "FvgFillRatio", "FvgStateAtPrice", "price >= bottom && price <= top",
                      'FVGQS_MT5_R_', 'FVGQS_MT5_S_', 'FVGQS_MT5_DASH'):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
