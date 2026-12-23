"""Panel frame/controls rendering contract (FR-001).

Contract test for MQL5 chart object type mapping/property assignment and baseline render
entry points; MQL5 compiles separately via MetaEditor. Runtime fixture capture remains
the primary parity gate (FR-TST-001) and is tracked as a limitation until MT5 run.
"""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONTROLS = ROOT / "src" / "panel" / "PanelControls.mqh"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"
LAYOUT = ROOT / "src" / "panel" / "PanelLayout.mqh"


class PanelRenderContractTest(unittest.TestCase):
    def test_object_type_mapping_and_properties(self):
        """FR-001: R-36 type codes map to MQL5 objects and all fixture properties are applied."""
        src = CONTROLS.read_text(encoding="utf-8")
        for line in ("case 102: return OBJ_LABEL;", "case 103: return OBJ_BUTTON;",
                     "case 107: return OBJ_EDIT;", "case 110: return OBJ_RECTANGLE_LABEL;"):
            self.assertIn(line, src)
        for prop in ("OBJPROP_XDISTANCE", "OBJPROP_YDISTANCE", "OBJPROP_XSIZE", "OBJPROP_YSIZE",
                     "OBJPROP_ANCHOR", "OBJPROP_FONT", "OBJPROP_FONTSIZE", "OBJPROP_COLOR",
                     "OBJPROP_BGCOLOR", "OBJPROP_STYLE", "OBJPROP_WIDTH", "OBJPROP_TEXT",
                     "OBJPROP_TOOLTIP", "OBJPROP_CORNER", "OBJPROP_STATE", "OBJPROP_BORDER_COLOR"):
            self.assertIn(prop, src)
        self.assertIn("if(type == OBJ_BUTTON || type == OBJ_EDIT)\n      ObjectSetInteger(chartId, obj.name, OBJPROP_BORDER_COLOR, 4997180);", src)
        self.assertIn("if(type == OBJ_BUTTON)\n      ObjectSetInteger(chartId, obj.name, OBJPROP_STATE, false);", src)
        self.assertIn("ObjectSetInteger(chartId, name, OBJPROP_STATE, active ? 1 : 0);", src)
        for rel in ("src/engine/RuntimeSetupUi.mqh", "src/engine/ToolEngineEma.mqh"):
            other = (ROOT / rel).read_text(encoding="utf-8")
            self.assertIn("ObjectSetInteger(chartId, name, OBJPROP_BORDER_COLOR, 4997180);", other, rel)
        ema = (ROOT / "src" / "engine" / "ToolEngineEma.mqh").read_text(encoding="utf-8")
        self.assertIn("ObjectSetInteger(chartId, bn, OBJPROP_STATE, g_rtEmaChip[p] ? 1 : 0);", ema)
        self.assertIn("ObjectSetInteger(chartId, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);", ema)
        dd = (ROOT / "src" / "risk" / "DrawdownOverlay.mqh").read_text(encoding="utf-8")
        self.assertIn("ObjectSetInteger(chartId, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);", dd)
        self.assertIn("if(type == OBJ_RECTANGLE_LABEL)\n      ObjectSetInteger(chartId, obj.name, OBJPROP_BORDER_TYPE, BORDER_FLAT);", src)
        for token in ("long PanelObjectZOrder(", "return 100050;", "return 100001;",
                      "return 100000;", "ObjectSetInteger(chartId, obj.name, OBJPROP_ZORDER, PanelObjectZOrder(obj.name, type));"):
            self.assertIn(token, src)
        for rel in ("src/risk/DrawdownOverlay.mqh", "src/engine/ToolEngineEma.mqh",
                    "src/engine/RuntimeSetupUi.mqh", "src/tools/CandleTimer.mqh",
                    "src/engine/Runtime.mqh"):
            zsrc = (ROOT / rel).read_text(encoding="utf-8")
            self.assertIn("OBJPROP_ZORDER, 100000", zsrc, rel)
        for rel in ("src/engine/ToolEngine.mqh", "src/tools/Ema.mqh",
                    "src/engine/ToolEngineFvg.mqh", "src/engine/ToolEngineTrendlines.mqh",
                    "src/news/FfNews.mqh"):
            self.assertIn("OBJPROP_BACK, true", (ROOT / rel).read_text(encoding="utf-8"), rel)
        for fn in ("PanelObjectType", "PanelApplyObject", "PanelRenderObjects", "PanelDeleteObject"):
            self.assertIn(fn, src)

    def test_baseline_init_render_uses_r36_layout(self):
        """FR-001: PanelInit builds R-36 layout and renders through state transform."""
        frame = FRAME.read_text(encoding="utf-8")
        for token in ("BuildPanelLayout(base)", "PanelLoadState", "PanelRender(chartId, base, state)",
                      "PanelComputeObject", "PanelCollapseAll", "PanelExpandAll"):
            self.assertIn(token, frame)
        self.assertIn("return 137;", LAYOUT.read_text(encoding="utf-8"))
        for path in (CONTROLS, FRAME):
            self.assertLess(len(path.read_text(encoding="utf-8").splitlines()), 300)


if __name__ == "__main__":
    unittest.main()
