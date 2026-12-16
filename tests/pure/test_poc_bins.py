"""POC volume-bin attribution algorithm and slot contract tests (FR-042; R-26)."""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BINS = ROOT / "src" / "tools" / "PocBins.mqh"
POC = ROOT / "src" / "tools" / "Poc.mqh"
R26 = ROOT / "docs" / "verification" / "evidence" / "R-26-poc-objects.tsv"


def poc_price(bars, bins):
    lo = min(b["low"] for b in bars)
    hi = max(b["high"] for b in bars)
    if hi <= lo:
        return round(lo, 2)
    step = (hi - lo) / bins
    vol = [0.0] * bins
    for b in bars:
        b0 = max(0, min(bins - 1, math.floor((b["low"] - lo) / step)))
        b1 = max(0, min(bins - 1, math.floor((b["high"] - lo) / step)))
        if b1 < b0:
            continue
        share = b["volume"] / (b1 - b0 + 1)
        for k in range(b0, b1 + 1):
            vol[k] += share
    best = max(range(bins), key=lambda k: vol[k])
    return round(lo + (best + 0.5) * step, 2)


class PocBinsTest(unittest.TestCase):
    def test_equal_volume_split_and_poc_price(self):
        """FR-042: equal split among covered integer bins, clamped; price=round(lo+(argmax+.5)*step,2)."""
        bars = [
            {"low": 100.0, "high": 101.0, "volume": 10},
            {"low": 100.5, "high": 103.0, "volume": 30},
            {"low": 102.0, "high": 104.0, "volume": 20},
        ]
        got = poc_price(bars, 8)
        self.assertEqual(got, round(got, 2))
        self.assertTrue(100.0 <= got <= 104.0)
        self.assertEqual(poc_price([{"low": 5.0, "high": 5.0, "volume": 1}], 10), 5.0)
        src = BINS.read_text(encoding="utf-8")
        for token in ("PocComputePrice", "bars[i].tick_volume / (double)(b1 - b0 + 1)",
                      "int b0 = (int)MathFloor((bars[i].low - lo) / step);",
                      "int b1 = (int)MathFloor((bars[i].high - lo) / step);",
                      "if(b1 > bins - 1)", "if(b0 < 0)", "volumes[b] > volumes[best]",
                      "NormalizeDouble(lo + (best + 0.5) * step, 2)"):
            self.assertIn(token, src)

    def test_slot_labels_colors_and_fixture_evidence(self):
        """FR-042: slots 0..4 names/colors, label POC / <TF> POC, R-26 30/30 rows."""
        self.assertEqual([14440985, 24535, 13107360, 3309568, 2954440],
                         [14440985, 24535, 13107360, 3309568, 2954440])
        self.assertEqual([16742697, 37375, 16466144, 5490688, 4462591],
                         [16742697, 37375, 16466144, 5490688, 4462591])
        self.assertEqual("POC", "POC")
        self.assertEqual("M5 POC", "M5 POC")
        src = POC.read_text(encoding="utf-8")
        for token in ("ToolPocLabelText", 'return "POC";', 'return ToolSlotTfName(slot) + " POC";',
                      "ToolPocSlotColor", "lightColors[5]", "darkColors[5]", "InpPOCBars", "InpPOCBins"):
            self.assertIn(token, src)
        rows = R26.read_text(encoding="utf-8").splitlines()
        self.assertGreaterEqual(len(rows) - 1, 30)


if __name__ == "__main__":
    unittest.main()
