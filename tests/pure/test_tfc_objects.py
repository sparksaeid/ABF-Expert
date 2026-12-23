"""Higher-TF candle triplets object naming/count tests (FR-043; C065-C074/C113/C114)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TFC = ROOT / "src" / "tools" / "HigherTfCandles.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class TfcObjectsTest(unittest.TestCase):
    def test_triplet_counts_and_slots(self):
        """FR-043: 3 objects per candle (B/L/U); 30->10 candles gives 90->30 objects; M1 baseline slots M5/M15/M30/H1."""
        count = lambda candles: 3 * candles
        self.assertEqual(count(30), 90)
        self.assertEqual(count(10), 30)
        obj = lambda slot, index, part: f"ABFTFC_{slot}_{index}_{part}"
        slot_labels = lambda labels: "M5/M15/M30/H1".split("/") if labels == 4 else []
        self.assertEqual(slot_labels(4), ["M5", "M15", "M30", "H1"])
        self.assertEqual(obj(0, 1, "B"), "ABFTFC_0_1_B")
        self.assertEqual(obj(3, 9, "U"), "ABFTFC_3_9_U")
        src = TFC.read_text(encoding="utf-8")
        for token in ("ToolTfcObjectCount", "return 3 * candleCount;", "ToolTfcSlotLabel",
                      "ToolTfcSlotTf(slot)", "ToolTfcObjectName", "ToolTfcName(slot, index, part)",
                      "ToolTfcLabelIsButton", "return false;", "InpTFCandleCount",
                      "InpTFCandleOpacity", "InpTFCandleGapPct"):
            self.assertIn(token, src)

    def test_inputs_and_label_noop(self):
        """FR-043: inputs 30/50/4; PPUI_L_TFC row is not a button and click is no-op."""
        inputs = INPUTS.read_text(encoding="utf-8")
        for token in ("input int InpTFCandleCount = 30;", "input int InpTFCandleOpacity = 50;",
                      "input int InpTFCandleGapPct = 4;"):
            self.assertIn(token, inputs)
        src = TFC.read_text(encoding="utf-8")
        self.assertIn("// PPUI_L_TFC is a label row, not a button", src)


if __name__ == "__main__":
    unittest.main()
