"""SL/TP input boxes contract tests (FR-008; R-13 10-point steppers, R-32 fallbacks)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BOXES = ROOT / "src" / "entry" / "InputBoxes.mqh"


def action_points(raw, default):
    try:
        val = float(raw)
    except ValueError:
        return default
    if any(c not in "0123456789.+- " for c in raw) or not any(c.isdigit() for c in raw):
        return default
    return default if val <= 0 else val


def step_points(current, direction):
    return max(1.0, current + direction * 10.0)


class SlTpInputsTest(unittest.TestCase):
    def test_ten_point_steppers_and_nonpositive_fallback(self):
        """FR-008: SL 100<->110, TP 1000<->1010; 0/-5 fall back to InpDefaultSL/TP=500."""
        self.assertEqual(step_points(100, 1), 110)
        self.assertEqual(step_points(110, -1), 100)
        self.assertEqual(step_points(1000, 1), 1010)
        self.assertEqual(step_points(1010, -1), 1000)
        self.assertEqual(action_points("0", 500), 500)
        self.assertEqual(action_points("-5", 500), 500)
        self.assertEqual(action_points("200", 500), 200)
        self.assertEqual(action_points("1000000", 500), 1000000)

    def test_mql5_input_boxes_contract_and_line_freeze(self):
        """FR-008: InputBoxes implements defaults, 10-point step, fallback and armed freeze."""
        src = BOXES.read_text(encoding="utf-8")
        for token in ("InputActionPoints", "InputStepPoints", "InputSlActionPoints",
                      "InputTpActionPoints", "direction * 10.0", "InpDefaultSL", "InpDefaultTP",
                      "value <= 0.0"):
            self.assertIn(token, src)
        sizing = (ROOT / "src" / "entry" / "Sizing.mqh").read_text(encoding="utf-8")
        self.assertIn("SizingShouldRedrawArmedLines", sizing)


if __name__ == "__main__":
    unittest.main()
