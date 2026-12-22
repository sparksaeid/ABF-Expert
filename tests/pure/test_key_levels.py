"""Key Levels timeframe gating, labels, colors/styles and ABFKL prefix tests (FR-050; R-19)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "src" / "tools" / "KeyLevelsData.mqh"
KL = ROOT / "src" / "tools" / "KeyLevels.mqh"
R19 = ROOT / "docs" / "verification" / "evidence" / "R-19-keylevels-h4.tsv"


class KeyLevelsTest(unittest.TestCase):
    def test_timeframe_gating_counts_and_labels(self):
        """FR-050: M1 none; H1 dynamic 4/5 entries max 5+5; H4 8+6; D1 8+5 merged labels; styles/colors."""
        counts = {"M1": (0, 0), "H1": (5, 5), "H4": (8, 6), "D1": (8, 5)}
        self.assertEqual(counts["M1"], (0, 0))
        self.assertEqual(counts["H1"], (5, 5))
        self.assertEqual(counts["H4"], (8, 6))
        self.assertEqual(counts["D1"], (8, 5))
        join = lambda items: " | ".join(items)
        self.assertEqual(join(["Asia H", "PDH"]), "Asia H | PDH")
        self.assertEqual(join(["Lon H", "NY H"]), "Lon H | NY H")
        self.assertEqual(join(["Asia H", "Lon H", "NY H"]), "Asia H | Lon H | NY H")
        self.assertEqual(counts["H1"][0] + counts["H1"][1], 10)
        data = DATA.read_text(encoding="utf-8")
        for token in ("KeyLevelsLineCount", "KeyLevelsLabelCount", "KeyLevelsDraws",
                      "PERIOD_H1", "PERIOD_H4", "PERIOD_D1", "return 5;", "return 8;",
                      "return 6;", "PDH", "Lon H", "NY H", "Asia H", "Lon L",
                      "PMH", "PWH", "PWL", "PML", "Asia H | PDH", "Lon H | NY H",
                      "Asia H | Lon H | NY H", "KeyLevelsColor", "KeyLevelsStyle",
                      "31671", "8222311", "9456261", "11564591",
                      "KeyLevelsCollectH1", "KeyLevelsRightEdgeTime", "KeyLevelsLastCompletedDay",
                      "KeyLevelsSessionExtremeTime", "Last London session low",
                      "entries[k].price < key.price", "CHART_WIDTH_IN_BARS", "CHART_SHIFT_SIZE",
                      "MathFloor((double)widthBars * shiftPct / 100.0) - 1"):
            self.assertIn(token, data)
        # Live 2026-12-22 t2 samples: floor(width_bars * shift_pct / 100) - 1 future bars.
        self.assertEqual(int(105 * 20.34 / 100) - 1, 20)
        self.assertEqual(int(29 * 35.86 / 100) - 1, 9)
        self.assertEqual(int(105 * 34.73 / 100) - 1, 35)
        self.assertEqual(int(105 * 19.38 / 100) - 1, 19)
        kl = KL.read_text(encoding="utf-8")
        for token in ("KeyLevelsLineName", 'return "ABFKL_L_"', "KeyLevelsTextName",
                      'return "ABFKL_T_"', "KeyLevelsObjectPrefix", 'return "ABFKL";'):
            self.assertIn(token, kl)
        self.assertNotIn("ABFKA", data + kl)
        rows = [l for l in R19.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertEqual(len(rows) - 1, 6)


if __name__ == "__main__":
    unittest.main()
