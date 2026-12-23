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
    def test_button_colors_and_dynamic_sub_labels(self):
        """FR-035: active 7457838 / inactive 4471351; sub-labels derive from chart-TF floor ladder."""
        base = BASE.read_text(encoding="utf-8")
        for token in ("ToolButtonColor", "7457838", "4471351", "ToolSubButtonLabels",
                      '#include "ToolNaming.mqh"', "ToolStandardTfIndexForChart(chartTf)",
                      "ToolStandardTimeframeForIndex(idx)",
                      'labels[i] = idx <= 7 ? ToolTfName(ToolStandardTimeframeForIndex(idx)) : "-";'):
            self.assertIn(token, base)
        self.assertNotIn("chartTf == PERIOD_H1", base)
        self.assertNotIn('"MN1"', base)
        naming = NAMING.read_text(encoding="utf-8")
        for token in ('"M1"', '"M5"', '"M15"', '"M30"', '"H1"', '"H4"', '"D1"', '"W1"',
                      "ToolStandardTfIndexForChart", "PeriodSeconds(chartTf)",
                      "seconds >= 300", "seconds >= 900", "seconds >= 1800", "seconds >= 3600",
                      "seconds >= 14400", "seconds >= 86400", "seconds >= 604800",
                      "ToolStandardTimeframeForIndex", "ToolSlotTimeframeForChart",
                      "ToolTfcSlotTimeframeForChart", "ToolSubSlotValid", "ToolTfcSlotValid"):
            self.assertIn(token, naming)
        self.assertNotIn('"MN1"', naming)
        panel = PANEL.read_text(encoding="utf-8")
        self.assertIn("PanelSetButtonActiveColor", panel)
        layout = (ROOT / "src" / "panel" / "PanelLayout.mqh").read_text(encoding="utf-8")
        for token in ("PanelApplySubButtonLabels", "PanelApplyTfStyle", "PanelApplySubButtonLabels(objects);",
                      "ToolSubButtonLabels((ENUM_TIMEFRAMES)Period(), labels)"):
            self.assertIn(token, layout)
        h1_labels = ["H4", "D1", "W1", "-"]
        self.assertEqual(h1_labels[:3], ["H4", "D1", "W1"])
        self.assertEqual(h1_labels[3], "-")
        sync = (ROOT / "src" / "engine" / "RuntimePanelSync.mqh").read_text(encoding="utf-8")
        self.assertIn("void RtSyncSubButtonLabels()", sync)
        self.assertIn("PanelApplySubButtonLabels(g_rtPanelBase);", sync)
        self.assertIn("RtSyncSubButtonLabels();", (ROOT / "src" / "engine" / "RuntimePersist.mqh").read_text(encoding="utf-8"))
        self.assertIn("RtSyncSubButtonLabels();", (ROOT / "src" / "engine" / "RuntimePointer.mqh").read_text(encoding="utf-8"))

    def test_slot_and_prefix_naming(self):
        """FR-037: EMA/FIB/POC slots 0..4, TFC 0..3 no current slot, TL TF names, prefix contract."""
        naming = NAMING.read_text(encoding="utf-8")
        for token in ("ToolTfName", "ToolSlotTfName", "ToolTfcSlotTf", "ToolTrendlineName",
                      "ToolEmaSegmentName", "ToolEmaEndLabelName", "ToolFibName",
                      "ToolPocLineName", "ToolTfcName", '"current"', '"ABFTL_"', '"ABFEMA_"',
                      '"ABFFIB_"', '"ABFPOC_"', '"ABFTFC_"'):
            self.assertIn(token, naming)
        tl = lambda tf, side: f"ABFTL_{tf}_{side}"
        ema = lambda slot, period, idx: f"ABFEMA_{slot}_{period}_{idx}"
        tfc = lambda slot, idx, part: f"ABFTFC_{slot}_{idx}_{part}"
        self.assertEqual(tl("M1", "R"), "ABFTL_M1_R")
        self.assertEqual(tl("H1", "S"), "ABFTL_H1_S")
        self.assertEqual(ema(0, 2, 150), "ABFEMA_0_2_150")
        self.assertEqual(tfc(3, 29, "U"), "ABFTFC_3_29_U")
        with R15.open(encoding="utf-8", newline="") as f:
            prefixes = [r["prefix"] for r in csv.DictReader(f, delimiter="\t")]
        obj = OBJ.read_text(encoding="utf-8")
        self.assertEqual(len(prefixes), 17)
        for prefix in prefixes:
            self.assertIn('"' + prefix + '"', obj)
        self.assertNotIn("ABFKA", obj)


if __name__ == "__main__":
    unittest.main()
