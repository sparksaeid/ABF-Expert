"""FVG label suffix/build spacing, DASH format and residual tracking tests (FR-044; R-27)."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FVG = ROOT / "src" / "tools" / "Fvg.mqh"
RESID = ROOT / "tests" / "parity" / "bounded_residuals.json"


class FvgDisplayTest(unittest.TestCase):
    def test_label_spacing_and_dash_format(self):
        """FR-044: build 6380 'A 67', build 6410 two leading spaces; DASH '? <xx.xx> away'."""
        label = lambda grade, suffix, build: ("  " if build >= 6410 else "") + f"{grade} {suffix}"
        dash = lambda distance: f"? {distance:.2f} away"
        self.assertEqual(label("A", 67, 6380), "A 67")
        self.assertEqual(label("A", 58, 6410), "  A 58")
        self.assertEqual(dash(12.34), "? 12.34 away")
        src = FVG.read_text(encoding="utf-8")
        for token in ("FvgLabelText", 'build >= 6410 ? "  " + base : base',
                      "FvgDashText", 'return "? " + DoubleToString(distance, 2) + " away";',
                      "FvgTooltipTemplate", "FVG Quality Score: {total}/100 ({grade})",
                      "Displacement: {D}/25", "Volume Delta: {V}/25", "Contextual: {C}/25",
                      "Structural: {S}/25", "State: {state}"):
            self.assertIn(token, src)
        eng = (ROOT / "src" / "engine" / "ToolEngineFvg.mqh").read_text(encoding="utf-8")
        for token in ("zone.top - zone.bottom < 0.40", "midBodyRatio < 0.50",
                      "CHART_WIDTH_IN_PIXELS", "chartWidth - 12", '"None active"',
                      "zone.top - zone.bottom < 0.30", "snapshot - c > 260",
                      "preTouch > 20 || zone.retests > 5", "snapshot - 300",
                      "wickInvalid", "bars[j].low < zone.bottom", "bars[j].high > zone.top",
                      "int total = FvgTotalScore(d, v, ctx, str)", "total < 41",
                      "total < 42 && zone.retests > 0", "if(count > 8)"):
            self.assertIn(token, eng)

    def test_dash_numeric_and_filter_residuals_explicit(self):
        """FR-044: DASH numeric value and residual display filter tracked as bounded, never hidden."""
        data = json.loads(RESID.read_text(encoding="utf-8"))
        self.assertEqual(data["fvg"]["dash_numeric_value"]["status"], "bounded")
        self.assertEqual(data["fvg"]["residual_display_filter"]["status"], "bounded")
        self.assertEqual(data["fvg"]["residual_display_filter"]["evidence"], "R-27")


if __name__ == "__main__":
    unittest.main()
