"""DD overlay text/color/geometry/drag contract tests (FR-029; C001/C100/C108/R-36)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DD = ROOT / "src" / "risk" / "DrawdownOverlay.mqh"

POSITIVE_COLOR = 7457838
NEGATIVE_COLOR = 3951847
OPEN_OK_COLOR = 8493320
OPEN_WAIT_COLOR = 2234131
FLOAT_POS_COLOR = 8493320
FLOAT_NEG_COLOR = 4536050


def signed_pct(pct):
    return ("+" if pct >= 0 else "-") + f"{abs(pct):.2f}%"


def daily_text(pct):
    return "Daily DD:  " + signed_pct(pct)


def total_text(pct):
    return "Total DD:  " + signed_pct(pct)


def duration(seconds):
    sec = max(0, seconds)
    return f"{sec // 3600:02d}:{(sec % 3600) // 60:02d}:{sec % 60:02d}"


def open_text(count, elapsed, ok_sec):
    if count <= 0:
        return ""
    noun = " trade open " if count == 1 else " trades open "
    text = f"{count}{noun}{duration(elapsed)}"
    return text + ("  ok" if elapsed >= ok_sec else "")


def floating_text(pct, usd):
    sign = "+" if usd >= 0 else "-"
    return f"Floating {sign}{abs(pct):.2f}% ({sign}$ {abs(usd):.2f})"


class DdOverlayTextTest(unittest.TestCase):
    def test_text_format_and_sign_colors(self):
        """FR-029: two spaces after colon, signed percent, sign colors 7457838 / 3951847."""
        self.assertEqual(daily_text(-0.11), "Daily DD:  -0.11%")
        self.assertEqual(total_text(-9.97), "Total DD:  -9.97%")
        self.assertEqual(daily_text(0.0), "Daily DD:  +0.00%")
        self.assertNotEqual(POSITIVE_COLOR, NEGATIVE_COLOR)
        src = DD.read_text(encoding="utf-8")
        self.assertIn("if(pct >= 0.0)\n      return 7457838;\n   return 3951847;", src)
        self.assertIn('return "Daily DD:  " + DdSignedPercent(dailyPct);', src)
        self.assertIn('return "Total DD:  " + DdSignedPercent(totalPct);', src)

    def test_mql5_overlay_geometry_text_drag_contract(self):
        """FR-029: DDH_BOX 170x62 at 1442,819; grip/text positions/colors; drag shifts four offsets."""
        src = DD.read_text(encoding="utf-8")
        for token in ("DdDailyText", "DdTotalText", "DdSignedPercent", "DdTextColor",
                      "DdOverlayShiftOffsets", "DdOverlayRender", "1442 + offsetX", "819 + offsetY",
                      "170, 62", '"DDH_BOX"', '"DDH_GRIP"', '"DDH_DAILY"', '"DDH_TOTAL"',
                      '"Segoe UI Semibold"', "12828350",
                      "Drag with the mouse to move this box (and the lines above it) anywhere on the chart"):
            self.assertIn(token, src)
        self.assertIn("DdOverlayApplyObject(chartId, \"DDH_GRIP\", OBJ_LABEL, 1594 + offsetX, 823 + offsetY",
                      src)
        self.assertIn("DdOverlayApplyObject(chartId, \"DDH_DAILY\", OBJ_LABEL, 1456 + offsetX, 829 + offsetY",
                      src)
        self.assertIn("DdOverlayApplyObject(chartId, \"DDH_TOTAL\", OBJ_LABEL, 1456 + offsetX, 853 + offsetY",
                      src)

    def test_open_trade_expansion_text_threshold_and_positions(self):
        """FR-029/R-31/R-32: DDH_OPEN/DDH_FLOAT text, ok threshold >=30, colors and offsets."""
        self.assertEqual(open_text(1, 25, 30), "1 trade open 00:00:25")
        self.assertEqual(open_text(1, 30, 30), "1 trade open 00:00:30  ok")
        self.assertEqual(open_text(1, 44, 30), "1 trade open 00:00:44  ok")
        self.assertEqual(open_text(1, 34, 300), "1 trade open 00:00:34")
        self.assertEqual(open_text(2, 25, 30), "2 trades open 00:00:25")
        self.assertEqual(open_text(2, 30, 30), "2 trades open 00:00:30  ok")
        self.assertEqual(open_text(0, 10, 30), "")
        self.assertEqual(floating_text(0.03, 0.24), "Floating +0.03% (+$ 0.24)")
        self.assertEqual(floating_text(-0.04, -0.39), "Floating -0.04% (-$ 0.39)")
        self.assertNotEqual(OPEN_OK_COLOR, OPEN_WAIT_COLOR)
        self.assertNotEqual(FLOAT_POS_COLOR, FLOAT_NEG_COLOR)
        src = DD.read_text(encoding="utf-8")
        for token in ("DdDurationText", "DdOpenText", "DdOpenColor", "DdFloatingText",
                      "DdFloatingColor", "DdOverlayRenderTrades", "InpTradeOkSec",
                      "1456 + offsetX", "783 + offsetY", "800 + offsetY",
                      '"DDH_OPEN"', '"DDH_FLOAT"', "  ok", "Floating ",
                      str(OPEN_OK_COLOR), str(OPEN_WAIT_COLOR), str(FLOAT_NEG_COLOR),
                      "if(elapsedSeconds >= okSec)", 'openCount == 1 ? " trade open " : " trades open "'):
            self.assertIn(token, src)
        self.assertIn('if(ObjectFind(chartId, "DDH_OPEN") >= 0)', src)
        self.assertIn('if(ObjectFind(chartId, "DDH_FLOAT") >= 0)', src)
        ui = (ROOT / "src" / "engine" / "RuntimeTradeUi.mqh").read_text(encoding="utf-8")
        self.assertIn("DdOverlayRenderTrades(ChartID()", ui)
        self.assertIn("RtTradeOpenStats", ui)


if __name__ == "__main__":
    unittest.main()
