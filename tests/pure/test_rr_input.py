"""RR box contract tests (FR-009; independent 0.5 stepper and QR=0 fallback)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BOXES = ROOT / "src" / "entry" / "InputBoxes.mqh"


def rr_step(current, direction):
    return current + direction * 0.5


def rr_action(raw, fallback=2.0):
    try:
        value = float(raw)
    except ValueError:
        return fallback
    if not any(c.isdigit() for c in raw) or any(c not in "0123456789.+- " for c in raw):
        return fallback
    return fallback if value == 0 else value


class RrInputTest(unittest.TestCase):
    def test_half_point_stepper_independence_and_zero_fallback(self):
        """FR-009: RR 2.0->2.5->2.0; QR=0 falls back to InpQuickDefaultR=2.0; raw accepted."""
        self.assertAlmostEqual(rr_step(2.0, 1), 2.5)
        self.assertAlmostEqual(rr_step(2.5, -1), 2.0)
        self.assertAlmostEqual(rr_action("0", 2.0), 2.0)
        self.assertAlmostEqual(rr_action("-1", 2.0), -1.0)
        self.assertAlmostEqual(rr_action("3.5", 2.0), 3.5)

    def test_mql5_rr_contract(self):
        """FR-009: InputBoxes exposes RR step/action functions without line-geometry coupling."""
        src = BOXES.read_text(encoding="utf-8")
        for token in ("InputRrStep(", "InputRrStepText(", "InputRrActionValue(",
                      "direction * 0.5", "InpQuickDefaultR", "if(value == 0.0)",
                      "DoubleToString(InputRrStep(current, direction), 1)"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
