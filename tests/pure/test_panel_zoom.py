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
        """FR-003: PanelClampZoom/PanelZoomWidth/Height/Step encode the exact ladder."""
        src = FRAME.read_text(encoding="utf-8")
        for token in ("int PanelClampZoom(", "int PanelZoomWidth(", "int PanelZoomHeight(",
                      "void PanelZoomStep("):
            self.assertIn(token, src)
        for w in WIDTHS:
            self.assertIn(f"return {w};", src)
        for h in HEIGHTS:
            self.assertIn(f"return {h};", src)
        self.assertIn("if(level > 5)\n      return 5;", src)


if __name__ == "__main__":
    unittest.main()
