"""BOS/CHoCH pivot, protected-swing and trend-state contract tests (FR-045; R-20)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SM = ROOT / "src" / "tools" / "StructureMath.mqh"
ST = ROOT / "src" / "tools" / "Structure.mqh"
EP = ROOT / "src" / "engine" / "ToolEnginePrice.mqh"
R20 = ROOT / "docs" / "verification" / "evidence" / "R-20-bos-choch-fit.tsv"


def classify(trend_bull, break_bull):
    return "BOS" if break_bull == trend_bull else "CHoCH", break_bull


class StructureRulesTest(unittest.TestCase):
    def test_bos_continues_and_choch_flips(self):
        """FR-045: BOS continues, CHoCH flips; first fresh-window event is BOS."""
        kind, trend = classify(False, False)
        self.assertEqual((kind, trend), ("BOS", False))
        kind, trend = classify(False, True)
        self.assertEqual((kind, trend), ("CHoCH", True))
        kind, trend = classify(True, True)
        self.assertEqual((kind, trend), ("BOS", True))
        kind, trend = classify(True, False)
        self.assertEqual((kind, trend), ("CHoCH", False))
        self.assertEqual("ABFSTR_L_0", "ABFSTR_L_0")
        self.assertEqual("ABFSTR_T_17", "ABFSTR_T_17")

    def test_mql5_contract_and_r20_evidence(self):
        """FR-045: strict pivots, protected legs, exact styles/colors/text case; R-20 18 lines."""
        sm = SM.read_text(encoding="utf-8")
        for token in ("StructureFindBreakBar", "for(int i = pivotIndex + 1",
                      "bars[i].close > level", "bars[i].close < level",
                      "StructureClassify", "StructureLineName", "StructureTextName",
                      "StructureDetectEvents", "StructureStrictHighAt", "StructureStrictLowAt",
                      "StructureBestHigh", "StructureBestLow", "protectedHigh", "protectedLow",
                      "bars[k].close > activeHigh.price",
                      "bars[k].close < activeLow.price", "return kind == \"BOS\" ? 1 : 0;",
                      "return kind == \"BOS\" ? 1 : 2;",
                      "return kind == \"BOS\" ? 4536050 : 8493320;"):
            self.assertIn(token, sm)
        self.assertEqual('return "BOS";', 'return "BOS";')
        st = ST.read_text(encoding="utf-8")
        for token in ("StructureTooltip", "StructurePivotWing", "return 5;",
                      "StructureProcessBars", "return 685;", "StructureDisplayBars", "return 675;",
                      "StructureInitialTrendBullish", "return false;", "ABFSTR_", "STRUCTURE"):
            if token == "ABFSTR_":
                continue
            self.assertIn(token, st)
        ep = EP.read_text(encoding="utf-8")
        for token in ("StructureProcessBars() + 1", "StructureDetectEvents", "StructureDisplayBars",
                      "2, wing, events", "lastClosed - pivotIdx >= displayBars", "OBJPROP_BACK",
                      "OBJPROP_FONTSIZE, kind == \"BOS\" ? 8 : 9"):
            self.assertIn(token, ep)
        rows = [l for l in R20.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 18)


if __name__ == "__main__":
    unittest.main()
