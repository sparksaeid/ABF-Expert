"""Dynamic chart-TF sub-button labels and slot mapping contract tests (FR-035, FR-037)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-39-dynamic-tf-subbuttons.tsv"
NAMING = ROOT / "src" / "tools" / "ToolNaming.mqh"
BASE = ROOT / "src" / "tools" / "ToolBase.mqh"
SYNC = ROOT / "src" / "engine" / "RuntimePanelSync.mqh"

LADDER = [("M1", 60), ("M5", 300), ("M15", 900), ("M30", 1800),
          ("H1", 3600), ("H4", 14400), ("D1", 86400), ("W1", 604800)]


def anchor_index(seconds):
    for idx in range(len(LADDER) - 1, -1, -1):
        if seconds >= LADDER[idx][1]:
            return idx
    return 0


def labels_for(seconds):
    base = anchor_index(seconds)
    return [LADDER[base + 1 + i][0] if base + 1 + i < len(LADDER) else "-" for i in range(4)]


class TfSubButtonTest(unittest.TestCase):
    def test_reference_table_all_chart_timeframes(self):
        """FR-035/037: printed labels are next four ladder TFs after chart-TF floor; '-' past W1."""
        with EVIDENCE.open(encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f, delimiter="\t"))
        self.assertEqual(len(rows), 21)
        for row in rows:
            seconds = int(row["period_seconds"])
            self.assertEqual(anchor_index(seconds), LADDER.index((row["anchor"], LADDER[anchor_index(seconds)][1])))
            expected = labels_for(seconds)
            self.assertEqual(expected, [row[f"emah{i}"] for i in range(4)], row["chart_tf"])
            self.assertEqual(expected, [row[f"tfc{i}"] for i in range(4)], row["chart_tf"])
            base = anchor_index(seconds)
            for slot in range(1, 5):
                valid = base + slot <= 7
                mapped = LADDER[base + slot][0] if valid else "-"
                self.assertEqual(mapped, row[f"emah{slot - 1}"], (row["chart_tf"], slot))
            for slot in range(4):
                valid = base + 1 + slot <= 7
                mapped = LADDER[base + 1 + slot][0] if valid else "-"
                self.assertEqual(mapped, row[f"tfc{slot}"], (row["chart_tf"], slot))
        m10 = next(r for r in rows if r["chart_tf"] == "M10")
        self.assertIn("EMAH0->ABFEMA_1 M15", m10["live_evidence"])
        self.assertIn("TFC3->ABFTFC_3 90 objects", m10["live_evidence"])

    def test_source_implements_floor_ladder_and_base_sync(self):
        """FR-035/037: source uses 300/900/1800/3600/14400/86400/604800 floors and syncs base labels."""
        naming = NAMING.read_text(encoding="utf-8")
        for token in ("ToolStandardTfIndexForChart", "int seconds = PeriodSeconds(chartTf);",
                      "seconds >= 300", "seconds >= 900", "seconds >= 1800", "seconds >= 3600",
                      "seconds >= 14400", "seconds >= 86400", "seconds >= 604800",
                      "ToolStandardTimeframeForIndex", "ToolSlotTimeframeForChart",
                      "ToolTfcSlotTimeframeForChart", "ToolStandardTfIndexForChart(chartTf) + slot <= 7",
                      "ToolStandardTfIndexForChart(chartTf) + 1 + slot <= 7"):
            self.assertIn(token, naming)
        base = BASE.read_text(encoding="utf-8")
        for token in ("int base = ToolStandardTfIndexForChart(chartTf);",
                      "int idx = base + 1 + i;",
                      'labels[i] = idx <= 7 ? ToolTfName(ToolStandardTimeframeForIndex(idx)) : "-";'):
            self.assertIn(token, base)
        sync = SYNC.read_text(encoding="utf-8")
        self.assertIn("PanelApplySubButtonLabels(g_rtPanelBase);", sync)


if __name__ == "__main__":
    unittest.main()
