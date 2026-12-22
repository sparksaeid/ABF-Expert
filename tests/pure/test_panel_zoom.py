"""Panel six-level zoom ladder contract tests (FR-003; R-17)."""
import csv
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-17-zoom-levels.tsv"
EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-17-zoom-levels.tsv"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"
WIDTHS = [312, 284, 256, 227, 199, 170]
HEIGHTS = [800, 727, 654, 582, 509, 436]


class PanelZoomTest(unittest.TestCase):
    def test_r17_ladder_values_and_minimum_restore(self):
        """FR-003: exact six-level ladder, no-op at minimum, restore after five + clicks."""
        self.assertEqual(FIXTURE.read_text(encoding="utf-8"), EVIDENCE.read_text(encoding="utf-8"))
        with FIXTURE.open(encoding="utf-8", newline="") as f:
            data = list(csv.DictReader(f, delimiter="\t"))
        levels = [r for r in data if r["level"].isdigit()]
        self.assertEqual(len(levels), 7)
        self.assertEqual([int(r["bg_width"]) for r in levels[:6]], WIDTHS)
        self.assertEqual([int(r["bg_height"]) for r in levels[:6]], HEIGHTS)
        self.assertEqual((int(levels[6]["bg_width"]), int(levels[6]["bg_height"])), (170, 436))
        self.assertEqual(levels[6]["note"], "minimum; further - is a no-op")
        zoom = 0
        for _ in range(5):
            zoom = min(5, zoom + 1)
        self.assertEqual((WIDTHS[zoom], HEIGHTS[zoom]), (170, 436))
        self.assertEqual(min(5, zoom + 1), 5)
        for _ in range(5):
            zoom = max(0, zoom - 1)
        self.assertEqual((WIDTHS[zoom], HEIGHTS[zoom]), (312, 800))

    def test_mql5_zoom_contract_functions(self):
        """FR-003: PanelClampZoom/PanelZoomWidth/Height/Step encode R-17 ladder + live enlarge levels."""
        src = FRAME.read_text(encoding="utf-8")
        for token in ("int PanelClampZoom(", "int PanelZoomWidth(", "int PanelZoomHeight(",
                      "void PanelZoomStep("):
            self.assertIn(token, src)
        for w in WIDTHS + [341, 369, 398]:
            self.assertIn(str(w), src)
        for h in HEIGHTS + [872, 945, 1018]:
            self.assertIn(str(h), src)
        widths_match = re.search(r"int widths\[9\] = \{([0-9, ]+)\};", src)
        heights_match = re.search(r"int heights\[9\] = \{([0-9, ]+)\};", src)
        self.assertIsNotNone(widths_match)
        self.assertIsNotNone(heights_match)
        widths = [int(v) for v in widths_match.group(1).split(",")]
        heights = [int(v) for v in heights_match.group(1).split(",")]
        self.assertEqual(widths, [398, 369, 341] + WIDTHS)
        self.assertEqual(heights, [1018, 945, 872] + HEIGHTS)
        min_clamp = int(re.search(r"if\(level < (-\d+)\)\s+return \1;", src).group(1))
        max_clamp = int(re.search(r"if\(level > (\d+)\)\s+return \1;", src).group(1))
        self.assertEqual((min_clamp, max_clamp), (-3, 5))
        offset = abs(min_clamp)

        def clamp(level):
            return max(min_clamp, min(max_clamp, level))

        def size(level):
            index = clamp(level) + offset
            return widths[index], heights[index]

        # Live enlarge ladder 110->120->130->140 and clamp/restore using parsed source arrays/bounds.
        zoom = 0
        enlarged = []
        for _ in range(3):
            zoom = clamp(zoom - 1)
            enlarged.append(size(zoom))
        self.assertEqual(enlarged, [(341, 872), (369, 945), (398, 1018)])
        self.assertEqual(size(clamp(zoom - 1)), (398, 1018))
        for _ in range(3):
            zoom = clamp(zoom + 1)
        self.assertEqual(size(zoom), (312, 800))
        for _ in range(5):
            zoom = clamp(zoom + 1)
        self.assertEqual(size(zoom), (170, 436))
        self.assertEqual(size(clamp(zoom + 1)), (170, 436))
        # Clone enlarge BG heights use transformed R-36 base height (license row omitted).
        for level, expected_height in ((-1, 856), (-2, 927), (-3, 999)):
            sy = heights[clamp(level) + offset] / 800.0
            self.assertEqual(round(785 * sy), expected_height)
        self.assertIn("if(zoom < 0 || PanelHasAnyCollapsed(state))", src)
        self.assertIn("MathRound((785 - PanelCollapsedShiftSum(state)) * sy)", src)


if __name__ == "__main__":
    unittest.main()
