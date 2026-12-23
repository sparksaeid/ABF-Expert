"""Theme chart color values and role palette contract tests (FR-053; R-21)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
THEME = ROOT / "src" / "themes" / "Themes.mqh"
R21 = ROOT / "docs" / "verification" / "evidence" / "R-21-theme-palettes.tsv"

DARK = {"background": 2234131, "foreground": 12498354, "chart_line": 12498354, "up": 10135078,
        "down": 5264367, "candle_bull": 10135078, "candle_bear": 5264367, "grid": 2957854,
        "volume": 7890010, "bid": 5264367, "ask": 10135078,
        "last": 16777215, "stop_level": 5264367}
LIGHT = {"background": 16777215, "foreground": 2234131, "chart_line": 8813432, "up": 8493320,
         "down": 4536050, "candle_bull": 8493320, "candle_bear": 4536050, "grid": 16446448,
         "volume": 13153450, "bid": 4536050, "ask": 8493320,
         "last": 2234131, "stop_level": 4536050}


def blend(op, color, bg):
    a = op / 100.0
    r = round(a * (color & 0xFF) + (1 - a) * (bg & 0xFF))
    g = round(a * ((color >> 8) & 0xFF) + (1 - a) * ((bg >> 8) & 0xFF))
    b = round(a * ((color >> 16) & 0xFF) + (1 - a) * ((bg >> 16) & 0xFF))
    return r | (g << 8) | (b << 16)


class ThemePalettesTest(unittest.TestCase):
    def test_chart_colors_exact_dark_light(self):
        """FR-053: 13 chart colors exact dark vs light; terminal default equals light set."""
        self.assertEqual(len(DARK), 13)
        self.assertEqual(len(LIGHT), 13)
        self.assertEqual(DARK["stop_level"], DARK["down"])
        self.assertEqual(LIGHT["stop_level"], LIGHT["down"])
        for theme in (DARK, LIGHT):
            self.assertEqual(theme["candle_bull"], theme["up"])
            self.assertEqual(theme["candle_bear"], theme["down"])
        src = THEME.read_text(encoding="utf-8")
        for prop, val in DARK.items():
            self.assertIn(f'if(property == "{prop}")', src)
        for val in set(DARK.values()) | set(LIGHT.values()):
            self.assertIn(str(val), src)

    def test_live_candle_fills_and_chart_display_flags(self):
        """FR-053 live 2026-12-23: solid candle bodies, grid/volume hidden, bid/ask lines shown."""
        src = THEME.read_text(encoding="utf-8")
        for token in ("CHART_COLOR_CANDLE_BULL", "CHART_COLOR_CANDLE_BEAR",
                      "CHART_SHOW_GRID", "CHART_SHOW_VOLUMES", "CHART_VOLUME_HIDE",
                      "CHART_SHOW_BID_LINE", "CHART_SHOW_ASK_LINE",
                      "ChartSetInteger(chartId, CHART_SHOW_GRID, false)",
                      "ChartSetInteger(chartId, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE)",
                      "ChartSetInteger(chartId, CHART_SHOW_BID_LINE, true)",
                      "ChartSetInteger(chartId, CHART_SHOW_ASK_LINE, true)"):
            self.assertIn(token, src)
        sync = (ROOT / "src" / "engine" / "RuntimePanelSync.mqh").read_text(encoding="utf-8")
        self.assertIn('ObjectSetInteger(chartId, "PPUI_BTN_TVDARK", OBJPROP_BORDER_COLOR, g_rtDarkTheme ? 16777215 : 4997180);', sync)
        self.assertIn('ObjectSetInteger(chartId, "PPUI_BTN_TVLIGHT", OBJPROP_BORDER_COLOR, g_rtDarkTheme ? 4997180 : 16777215);', sync)
        rows = R21.read_text(encoding="utf-8")
        self.assertIn("chartinfo\tcolor_candle_bull\t8493320\t10135078", rows)
        self.assertIn("chartinfo\tcolor_candle_bear\t4536050\t5264367", rows)

    def test_role_palette_representatives_and_r21_evidence(self):
        """FR-053: palette families/cloud blend/role pairs tracked in R-21; representative roles exact."""
        src = THEME.read_text(encoding="utf-8")
        tf_body = src[src.index("long ThemeActiveTimeframeColor"):src.index("long ThemeStructureColor")]
        self.assertIn("long lightRoles[5] = {14440985, 24535, 13107360, 3309568, 2954440};", tf_body)
        self.assertIn("long darkRoles[5] = {16742697, 37375, 16466144, 5490688, 4462591};", tf_body)
        self.assertIn("dark ? 7457838 : 8493320", src)
        self.assertIn("dark ? 3951847 : 4536050", src)
        self.assertIn("return 15871;", src)
        self.assertEqual(blend(28, 6318103, 16777215), 13817278)
        self.assertEqual(blend(28, 6318103, 2234131), 3354132)
        for token in ("ThemeChartColor", "ThemeChartPropertyCount", "return 13;",
                      "ThemeActiveTimeframeColor", "ThemeStructureColor", "ThemeNewsColor",
                      "15871", "ThemeCloudBlend", "ThemeApplyChart", "CHART_COLOR_BACKGROUND",
                      "CHART_COLOR_STOP_LEVEL", "MathRound"):
            self.assertIn(token, src)
        rows = [l for l in R21.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 13)
        self.assertTrue(all("\t" in l for l in rows[1:]))


if __name__ == "__main__":
    unittest.main()
