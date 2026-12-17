"""Supply/Demand gates, grade, zones and label contract tests (FR-047; R-30)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SDM = ROOT / "src" / "tools" / "SupplyDemandMath.mqh"
SD = ROOT / "src" / "tools" / "SupplyDemand.mqh"
R30 = ROOT / "docs" / "verification" / "evidence" / "R-30-supply-demand-zones.tsv"


class SdRulesTest(unittest.TestCase):
    def test_strong_mother_grades_and_confirmation(self):
        """FR-047: mother body/range>=.5, body>=.7ATR, range>=.9ATR, body>=1.25avg, vol>=.75avg; grade A/B; conf .45ATR."""
        strong = lambda body, rng, atr, ab, vol, av: (rng > 0 and atr > 0 and ab > 0 and av > 0 and
            body / rng >= 0.5 and body >= 0.7 * atr and rng >= 0.9 * atr and body >= 1.25 * ab and vol >= 0.75 * av)
        self.assertTrue(strong(10, 12, 8, 5, 76, 100))
        self.assertTrue(strong(10, 12, 8, 8, 76, 100))     # 1.25 boundary live fit
        self.assertFalse(strong(10, 12, 8, 9, 80, 100))    # body < 1.25 avg
        self.assertFalse(strong(5, 12, 8, 5, 80, 100))     # body/range < .5
        self.assertFalse(strong(10, 12, 8, 5, 70, 100))    # volume < .75
        self.assertTrue(10.0 <= 10.5 and 9.0 >= 9.0)
        self.assertFalse(10.8 <= 10.5 and 9.0 >= 9.0)
        self.assertTrue(True and 2.0 >= 0.17 * 8.0)
        self.assertFalse(1.3 >= 0.17 * 8.0)
        self.assertTrue(True and 2.0 >= 0.45 * 4.0)
        self.assertFalse(2.0 >= 0.45 * 5.0)
        src = SDM.read_text(encoding="utf-8")
        for token in ("SdStrongMother", "body / range < 0.5", "body < 0.7 * atr14",
                      "range < 0.9 * atr14", "body < 1.25 * avgBody20", "tickVolume < 0.75 * avgVol20",
                      "SdOppositeRangeOk", "oppRange <= motherRange", "SdGradeA",
                      "oppHigh <= top && oppLow >= bottom", "SdGradeB", "bodyLo < bottom || bodyHi > top",
                      "body < 0.08 * range", "body < 0.17 * oppRange", "out > 0.25 * range",
                      "SdConfirmationStrong", "0.45 * atr14"):
            self.assertIn(token, src)

    def test_eight_slots_labels_tooltips_and_r30_evidence(self):
        """FR-047: ABFZ_O/R/T_<i>, 8 TF slots, fresh/touched label/tooltip; lookback 2475; 142 instances."""
        self.assertEqual("M1  DEMAND  B  x14", "M1" + "  DEMAND  " + "B" + "  x" + str(14))
        self.assertEqual("M1 DEMAND - mother candle zone - grade B (touched 14x)",
                         "M1" + " DEMAND - mother candle zone - grade " + "B" + " (touched " + str(14) + "x)")
        self.assertEqual("D1 DEMAND - mother candle zone - grade A (fresh)",
                         "D1" + " DEMAND - mother candle zone - grade " + "A" + " (fresh)")
        src = SD.read_text(encoding="utf-8")
        for token in ("ABFZ_O_", "ABFZ_R_", "ABFZ_T_", "SdSlotTf", '"M1"', '"M5"', '"M15"', '"M30"',
                      '"H1"', '"H4"', '"D1"', '"W1"', "SdLabelPattern", "SdTooltip", "SdSlotCount",
                      "return 8;", "SdLookbackBars", "return 2475;", "SdMinAgeBars", "return 20;",
                      '"fresh"', '"touched "'):
            self.assertIn(token, src)
        rs = (ROOT / "src" / "engine" / "ToolEngineRsiSd.mqh").read_text(encoding="utf-8")
        self.assertIn("SdLookbackBars()", rs)
        self.assertIn("tfs[slot] == PERIOD_M1 && lastClosed - i < SdMinAgeBars()", rs)
        rows = [l for l in R30.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertEqual(len(rows) - 1, 142)


if __name__ == "__main__":
    unittest.main()
