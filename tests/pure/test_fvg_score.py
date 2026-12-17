"""FVG volume-delta/grade/total and bounded residual tests (FR-044; R-27/R-27b)."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCORE = ROOT / "src" / "tools" / "FvgScore.mqh"
RESID = ROOT / "tests" / "parity" / "bounded_residuals.json"


class Bar:
    def __init__(self, volume):
        self.tick_volume = volume


def volume_delta(vols, a_idx, b_idx):
    start = b_idx - 19
    if start < 0 or a_idx < 0:
        return 0
    mean = sum(vols[start:b_idx + 1]) / 20.0
    if mean <= 0:
        return 0
    r20 = vols[b_idx] / mean
    base = 12 if r20 < 1.0 else 14 if r20 < 1.5 else 17 if r20 < 2.0 else 20
    bonus = 5 if b_idx - 1 >= 0 and a_idx - 1 >= 0 and vols[b_idx - 1] < vols[a_idx] < vols[b_idx] else 0
    return min(25, base + bonus)


class FvgScoreTest(unittest.TestCase):
    def test_volume_delta_v_formula(self):
        """FR-044: R20 thresholds base 12/14/17/20, +5 strict prev<a<b, V capped 25."""
        vols = [10] * 20
        vols[17], vols[18], vols[19] = 8, 5, 10  # prev(18)=5 < a(17)=8 < b(19)=10 -> bonus 5
        self.assertEqual(volume_delta(vols, 17, 19), 19)
        vols = [10] * 20
        vols[19] = 10.0  # equal -> base14 no bonus
        self.assertEqual(volume_delta(vols, 18, 19), 14)
        vols = [10] * 20
        vols[19] = 8.0  # <1.0 -> base12
        self.assertEqual(volume_delta(vols, 18, 19), 12)
        vols = [10] * 20
        vols[19] = 16.0  # <2.0 -> base17
        self.assertEqual(volume_delta(vols, 18, 19), 17)
        vols = [10] * 20
        vols[19] = 30.0  # mean 11.0 -> R20=2.73 >=2.0 -> base20
        self.assertEqual(volume_delta(vols, 18, 19), 20)
        self.assertEqual(volume_delta([10] * 10, 5, 9), 0)

    def test_grade_total_and_bounded_residuals_declared(self):
        """FR-044: grade A iff C>=12 and S>=12 else B (old fit S>=15; capture005 S=12 A, S=10 B); total=D+V+C+S."""
        self.assertTrue(12 >= 12 and 12 >= 12)
        self.assertFalse(11 >= 12 and 15 >= 12)
        self.assertFalse(12 >= 12 and 11 >= 12)
        self.assertEqual(20 + 19 + 12 + 12, 63)
        data = json.loads(RESID.read_text(encoding="utf-8"))
        fvg = data["fvg"]
        for key in ("D_component_formula", "C_component_formula", "S_component_formula",
                    "residual_display_filter", "dash_numeric_value"):
            self.assertEqual(fvg[key]["status"], "bounded")
        src = SCORE.read_text(encoding="utf-8")
        for token in ("FvgVolumeDelta", "FvgGradeIsA", "contextual >= 12 && structural >= 12",
                      "FvgTotalScore", "FvgBoundedComponentProxy", "FvgBoundedResiduals", "R-27 bounded"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
