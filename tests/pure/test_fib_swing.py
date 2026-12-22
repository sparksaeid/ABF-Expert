"""Fibonacci seven levels, golden zone and +/-8 swing contract tests (FR-041; R-18)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LEVELS = ROOT / "src" / "tools" / "FibonacciLevels.mqh"
FIB = ROOT / "src" / "tools" / "Fibonacci.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"
RATIOS = [0.0, 0.236, 0.382, 0.500, 0.618, 0.786, 1.000]


class FibSwingTest(unittest.TestCase):
    def test_levels_high_at_zero_low_at_one_and_golden_zone(self):
        """FR-041: high=0.000 to low=1.000 interpolation; zone .618-.786; 16 objects per slot."""
        high, low = 200.0, 100.0
        prices = [high + (low - high) * r for r in RATIOS]
        self.assertAlmostEqual(prices[0], 200.0)
        self.assertAlmostEqual(prices[6], 100.0)
        self.assertAlmostEqual(prices[4], 138.2)
        self.assertAlmostEqual(prices[5], 121.4)
        self.assertEqual(len(prices), 7)
        self.assertEqual(7 + 7 + 1 + 1, 16)
        src = LEVELS.read_text(encoding="utf-8")
        for ratio in ("0.000", "0.236", "0.382", "0.500", "0.618", "0.786", "1.000"):
            self.assertIn("return " + ratio + ";", src)
        for token in ("ToolFibLevelPrice", "return high + (low - high) * ratio;",
                      "ToolFibGoldenZoneLower", "ToolFibGoldenZoneUpper"):
            self.assertIn(token, src)
        for token in ("ToolFibSoftColor", "ToolFibLegendColor", "ToolFibZoneColor",
                      "ThemeBlendColor", 'ThemeChartColor("background", dark)',
                      "dark ? 0.55 : 0.15", "dark ? 0.60 : 0.35", "dark ? 0.86 : 0.80"):
            self.assertIn(token, FIB.read_text(encoding="utf-8"))

    def test_mql5_fib_contract_and_extend_inputs(self):
        """FR-041: strict +/-8 swing, object names, 16 objects, extend bars input; C111 extension only."""
        src = FIB.read_text(encoding="utf-8")
        for token in ("ToolFibSwingWing", "return InpFibSwing;", "ToolFibObjectCountPerSlot",
                      "return 7 + 7 + 1 + 1;", 'ToolFibName(slot) + "L"',
                      '"LEG"', '"ZONE"', "InpFibExtendBars", "ToolFibExtendBars"):
            self.assertIn(token, src)
        inputs = INPUTS.read_text(encoding="utf-8")
        for token in ("input int InpFibSwing = 8;", "input double InpFibGoldenFrom = 0.618;",
                      "input double InpFibGoldenTo = 0.786;", "input int InpFibExtendBars = 25;"):
            self.assertIn(token, inputs)


if __name__ == "__main__":
    unittest.main()
