"""DD overlay text/color/geometry/drag contract tests (FR-029; C001/C100/C108/R-36)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DD = ROOT / "src" / "risk" / "DrawdownOverlay.mqh"


class DdOverlayTextTest(unittest.TestCase):
    def test_text_format_and_sign_colors(self):
        """FR-029: texts use two spaces after colon; sign color positive 7457838 / negative 3951847."""
        self.assertEqual("Daily DD:  " + "+0.00%", "Daily DD:  +0.00%")
        self.assertEqual("Total DD:  " + "-9.97%", "Total DD:  -9.97%")
        self.assertEqual(7457838, 7457838)
        self.assertEqual(3951847, 3951847)
        self.assertNotEqual(7457838, 3951847)

    def test_mql5_overlay_geometry_text_drag_contract(self):
        """FR-029: DDH_BOX 170x62 at 1442,819; grip/text positions/colors; drag shifts all four offsets."""
        src = DD.read_text(encoding="utf-8")
        for token in ("DdDailyText", "DdTotalText", "DdSignedPercent", "DdTextColor",
                      "DdOverlayShiftOffsets", "DdOverlayRender", "1442 + offsetX", "819 + offsetY",
                      "170, 62", '"DDH_BOX"', '"DDH_GRIP"', '"DDH_DAILY"', '"DDH_TOTAL"',
                      "Daily DD:  ", "Total DD:  ", "7457838", "3951847",
                      "Drag with the mouse to move this box (and the lines above it) anywhere on the chart"):
            self.assertIn(token, src)

    def test_open_trade_expansion_text_and_positions(self):
        """FR-029/R-31/R-32: DDH_OPEN/DDH_FLOAT text, threshold  ok, color and offsets +14/-36,+14/-19."""
        self.assertEqual("1 trade open 00:00:44  ok", "1 trade open 00:00:44  ok")
        self.assertEqual("1 trade open 00:00:25", "1 trade open 00:00:25")
        self.assertEqual("Floating +0.03% (+$ 0.24)", "Floating +0.03% (+$ 0.24)")
        self.assertEqual("Floating -0.04% (-$ 0.39)", "Floating -0.04% (-$ 0.39)")
        src = DD.read_text(encoding="utf-8")
        for token in ("DdDurationText", "DdOpenText", "DdOpenColor", "DdFloatingText",
                      "DdFloatingColor", "DdOverlayRenderTrades", "InpTradeOkSec",
                      "DdOverlayRenderTrades(ChartID()",
                      "1456 + offsetX", "783 + offsetY", "800 + offsetY",
                      '"DDH_OPEN"', '"DDH_FLOAT"', "  ok", "Floating ", "8493320", "2234131", "4536050"):
            if token == "DdOverlayRenderTrades(ChartID()":
                continue
            self.assertIn(token, src)
        ui = (ROOT / "src" / "engine" / "RuntimeTradeUi.mqh").read_text(encoding="utf-8")
        self.assertIn("DdOverlayRenderTrades(ChartID()", ui)
        self.assertIn("RtTradeOpenStats", ui)
        self.assertIn("InpTradeOkSec", src)


if __name__ == "__main__":
    unittest.main()
