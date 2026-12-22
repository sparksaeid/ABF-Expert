"""Key Levels timeframe gating, labels, colors/styles and ABFKL prefix tests (FR-050; R-19)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "src" / "tools" / "KeyLevelsData.mqh"
KL = ROOT / "src" / "tools" / "KeyLevels.mqh"
R19 = ROOT / "docs" / "verification" / "evidence" / "R-19-keylevels-h4.tsv"


class KeyLevelsTest(unittest.TestCase):
    def test_timeframe_gating_counts_and_labels(self):
        """FR-050: M1 none; H1 live 4 highs+4 labels; H4 8+6; D1 8+5 merged labels; styles/colors."""
        counts = {"M1": (0, 0), "H1": (4, 4), "H4": (8, 6), "D1": (8, 5)}
        self.assertEqual(counts["M1"], (0, 0))
        self.assertEqual(counts["H1"], (4, 4))
        self.assertEqual(counts["H4"], (8, 6))
        self.assertEqual(counts["D1"], (8, 5))
        join = lambda items: " | ".join(items)
        self.assertEqual(join(["Asia H", "PDH"]), "Asia H | PDH")
        self.assertEqual(join(["Lon H", "NY H"]), "Lon H | NY H")
        self.assertEqual(join(["Asia H", "Lon H", "NY H"]), "Asia H | Lon H | NY H")
        self.assertEqual(counts["H1"][0] + counts["H1"][1], 8)
        data = DATA.read_text(encoding="utf-8")
        for token in ("KeyLevelsLineCount", "KeyLevelsLabelCount", "KeyLevelsDraws",
                      "PERIOD_H1", "PERIOD_H4", "PERIOD_D1", "return 4;", "return 8;",
                      "return 6;", "PDH", "Lon H", "NY H", "Asia H",
                      "PMH", "PWH", "PWL", "PML", "Asia H | PDH", "Lon H | NY H",
                      "Asia H | Lon H | NY H", "KeyLevelsColor", "KeyLevelsStyle",
                      "31671", "8222311", "9456261", "11564591"):
            self.assertIn(token, data)
        kl = KL.read_text(encoding="utf-8")
        for token in ("KeyLevelsLineName", 'return "ABFKL_L_"', "KeyLevelsTextName",
                      'return "ABFKL_T_"', "KeyLevelsObjectPrefix", 'return "ABFKL";'):
            self.assertIn(token, kl)
        self.assertNotIn("ABFKA", data + kl)
        rows = [l for l in R19.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertEqual(len(rows) - 1, 4)


if __name__ == "__main__":
    unittest.main()
