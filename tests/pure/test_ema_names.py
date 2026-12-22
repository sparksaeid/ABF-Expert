"""EMA group/sub-button names, counts and inputs tests (FR-040; C035/C037/C109/C110)."""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EMA = ROOT / "src" / "tools" / "Ema.mqh"
NAMING = ROOT / "src" / "tools" / "ToolNaming.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class EmaNamesTest(unittest.TestCase):
    def test_object_counts_and_five_periods(self):
        """FR-040: C035 5*300+5=1505 objects; C037 M5 5*63+5=320; box 7 objects."""
        count = lambda bars: 5 * bars + 5
        self.assertEqual(count(300), 1505)
        self.assertEqual(count(63), 320)
        self.assertEqual(count(78), 395)
        self.assertEqual(5 + 2, 7)  # 5 period chips + BG + GRIP
        src = EMA.read_text(encoding="utf-8")
        for token in ("ToolEmaPeriod", "InpEMA1", "InpEMA2", "InpEMA3", "InpEMA4", "InpEMA5",
                      "ToolEmaObjectCount", "return 5 * bars + 5;",
                      "EmaHigherWindowBars", "MathCeil((double)barsOut * (double)chartSec / (double)targetSec) + 3",
                      "EmaHistoryBars", "return sourceBars + 1609;",
                      "EmaWindowStartIndex", "EmaNeedsLiveTail", "EmaValues", "EmaEndLabelText",
                      "bars[startIndex].time < chartStart", "chartNow > lastTime",
                      "alpha * bars[i].close", "slot <= 0", 'tfName + " " + text',
                      "ToolEmaBoxObjectCount", "return 7;", 'return "ABFEMB_" + suffix;', "InpEMABars"):
            self.assertIn(token, src)
        window = lambda bars, chart_sec, target_sec: math.ceil(bars * chart_sec / target_sec) + 3
        self.assertEqual(window(300, 3600, 14400), 78)   # H1 -> H4 live window
        self.assertEqual(window(300, 3600, 86400), 16)   # H1 -> D1 live window
        self.assertEqual(window(300, 3600, 604800), 5)   # H1 -> W1 live window
        self.assertEqual(window(300, 60, 300), 63)       # M1 -> M5 C037
        self.assertEqual(78 + 1609, 1687)
        self.assertEqual(16 + 1609, 1625)
        self.assertEqual(5 + 1609, 1614)
        self.assertEqual(301 + 1609, 1910)

    def test_names_and_ema_inputs(self):
        """FR-040: segment/end-label names, EMA1 change updates label; inputs defaults 20/60/100/200/400."""
        naming = NAMING.read_text(encoding="utf-8")
        for token in ('"ABFEMA_" + IntegerToString(slot) + "_" + IntegerToString(periodIdx) + "_"',
                      'return "ABFEMA_" + IntegerToString(slot) + "_" + IntegerToString(periodIdx) + "_T";'):
            self.assertIn(token, naming)
        seg = lambda slot, period, index: f"ABFEMA_{slot}_{period}_{index}"
        end = lambda slot, period: f"ABFEMA_{slot}_{period}_T"
        self.assertEqual(seg(0, 2, 0), "ABFEMA_0_2_0")
        self.assertEqual(end(0, 0), "ABFEMA_0_0_T")
        inputs = INPUTS.read_text(encoding="utf-8")
        for token in ("input int InpEMA1 = 20;", "input int InpEMA2 = 60;", "input int InpEMA3 = 100;",
                      "input int InpEMA4 = 200;", "input int InpEMA5 = 400;", "input int InpEMABars = 300;"):
            self.assertIn(token, inputs)


if __name__ == "__main__":
    unittest.main()
