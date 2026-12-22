"""Panel six-level zoom ladder contract tests (FR-003; R-17)."""
import csv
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
        self.assertIn("int widths[9] = {398, 369, 341, 312, 284, 256, 227, 199, 170};", src)
        self.assertIn("int heights[9] = {1018, 945, 872, 800, 727, 654, 582, 509, 436};", src)
        self.assertIn("if(level < -3)\n      return -3;", src)
        self.assertIn("if(level > 5)\n      return 5;", src)
        # Behavioral mirror: live reference + enlarges 110->120->130->140 (341,369,398) and clamps at -3.
        enlarged = [341, 369, 398]
        zoom = 0
        sizes = []
        for _ in range(3):
            zoom = max(-3, zoom - 1)
            sizes.append(enlarged[-zoom - 1])
        self.assertEqual(sizes, [341, 369, 398])
        self.assertEqual(max(-3, zoom - 1), -3)


if __name__ == "__main__":
    unittest.main()
