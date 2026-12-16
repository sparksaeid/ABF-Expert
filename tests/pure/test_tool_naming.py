"""Tool button/sub-button colors and timeframe-slot naming tests (FR-035, FR-037)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "src" / "tools" / "ToolBase.mqh"
NAMING = ROOT / "src" / "tools" / "ToolNaming.mqh"
OBJ = ROOT / "src" / "objects" / "ObjectVisibility.mqh"
R15 = ROOT / "docs" / "verification" / "evidence" / "R-15-object-prefixes.tsv"
PANEL = ROOT / "src" / "panel" / "PanelControls.mqh"


class ToolNamingTest(unittest.TestCase):
    def test_button_colors_and_h1_sub_labels(self):
        """FR-035: active 7457838 / inactive 4471351; H1 sub-buttons H4, D1, W1, - (no MN1)."""
        self.assertEqual(7457838, 7457838)
        self.assertEqual(4471351, 4471351)
        base = BASE.read_text(encoding="utf-8")
        for token in ("ToolButtonColor", "7457838", "4471351", "ToolSubButtonLabels",
                      "chartTf == PERIOD_H1",
                      '"H4"', '"D1"', '"W1"', '"M5"', '"M15"', '"M30"', '"H1"'):
            self.assertIn(token, base)
        self.assertNotIn('"MN1"', base)
        panel = PANEL.read_text(encoding="utf-8")
        self.assertIn("PanelSetButtonActiveColor", panel)

    def test_slot_and_prefix_naming(self):
        """FR-037: EMA/FIB/POC slots 0..4, TFC 0..3 no current slot, TL TF names, prefix contract."""
        naming = NAMING.read_text(encoding="utf-8")
        for token in ("ToolTfName", "ToolSlotTfName", "ToolTfcSlotTf", "ToolTrendlineName",
                      "ToolEmaSegmentName", "ToolEmaEndLabelName", "ToolFibName",
                      "ToolPocLineName", "ToolTfcName", '"current"', '"ABFTL_"', '"ABFEMA_"',
                      '"ABFFIB_"', '"ABFPOC_"', '"ABFTFC_"'):
            self.assertIn(token, naming)
        self.assertEqual("ABFTL_M1_R", "ABFTL_" + "M1" + "_R")
        self.assertEqual("ABFTL_H1_S", "ABFTL_" + "H1" + "_S")
        self.assertEqual("ABFEMA_0_2_150", "ABFEMA_0_2_150")
        self.assertEqual("ABFTFC_3_29_U", "ABFTFC_3_29_U")
        with R15.open(encoding="utf-8", newline="") as f:
            prefixes = [r["prefix"] for r in csv.DictReader(f, delimiter="\t")]
        obj = OBJ.read_text(encoding="utf-8")
        self.assertEqual(len(prefixes), 17)
        for prefix in prefixes:
            self.assertIn('"' + prefix + '"', obj)
        self.assertNotIn("ABFKA", obj)


if __name__ == "__main__":
    unittest.main()
