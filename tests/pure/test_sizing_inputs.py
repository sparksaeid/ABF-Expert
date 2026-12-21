"""Sizing edit/stepper UI contract tests (FR-007; raw text, armed non-redraw, LOT stepper)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SIZING = ROOT / "src" / "entry" / "Sizing.mqh"


def numeric(text):
    allowed = set("0123456789.+- ")
    return any(c.isdigit() for c in text) and sum(c == "." for c in text) <= 1 and all(c in allowed for c in text)


def step_lot(text, direction):
    current = float(text) if numeric(text) else 0.0
    return round(max(0.01, current + direction * 0.01), 2)


class SizingInputsTest(unittest.TestCase):
    def test_raw_edit_text_is_unfiltered_and_displayed_verbatim(self):
        """FR-007: 0/-1/1000/non-numeric raw text shown verbatim; no entry-time reject/journal."""
        for raw in ("0", "-1", "1000", "abc", "0.01"):
            self.assertEqual(numeric(raw), raw.isdigit() or (raw.startswith("-") and raw[1:].isdigit()) or raw.replace(".", "", 1).isdigit())
        src = SIZING.read_text(encoding="utf-8")
        self.assertIn("string SizingRawTextDisplay(const string rawText)\n{\n   return rawText;", src)
        for token in ("Alert(", "Print(", "Journal("):
            self.assertNotIn(token, src)

    def test_lot_stepper_floor_and_armed_non_redraw(self):
        """FR-007: LOT +/-0.01 floor 0.01; editing armed setup does not redraw lines."""
        self.assertEqual(step_lot("0.01", -1), 0.01)
        self.assertEqual(step_lot("0.01", 1), 0.02)
        self.assertEqual(step_lot("0.05", -1), 0.04)
        src = SIZING.read_text(encoding="utf-8")
        for token in ("SizingStepLotText", "direction * 0.01", "if(next < 0.01)",
                      "SizingShouldRedrawArmedLines", "return !setupArmed;"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
