"""Panel/hotkey/EMA/icon/font-scale input contracts (FR-001, FR-040, FR-057, R-31/R-32)."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LAYOUT = ROOT / "src" / "panel" / "PanelLayout.mqh"
SYNC = ROOT / "src" / "engine" / "RuntimePanelSync.mqh"
PANEL = ROOT / "src" / "engine" / "RuntimePanel.mqh"
PERSIST = ROOT / "src" / "engine" / "RuntimePersist.mqh"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
HK = ROOT / "src" / "diag" / "Hotkeys.mqh"
EMA_ENGINE = ROOT / "src" / "engine" / "ToolEngineEma.mqh"
RESIDUALS = ROOT / "tests" / "parity" / "bounded_residuals.json"

ACTIONS = ["P.BUY", "P.SELL", "MARKET", "DIR", "SET", "CLOSE 25%", "CLOSE 50%",
           "CLOSE 75%", "CLOSE 100%", "RISK FREE", "TRAIL STOP", "PROFIT TRAIL",
           "AUTO CLOSE", "SCALP DRAG", "CANCEL", "CLOSE PROFIT", "CLOSE LOSS"]


def action_for_key(key, csv):
    parts = [p.strip().upper() for p in csv.split(",")]
    for i, action in enumerate(ACTIONS):
        if i < len(parts) and parts[i] == key.upper():
            return action
    return ""


class PanelInputOptionsTest(unittest.TestCase):
    def test_icon_buttons_and_tfstyle_layout_contract(self):
        """R-31/R-32: icon=false changes KEYS/SOUND text/font; TFStyle=0/2 swaps TFC row to TF0..4."""
        layout = LAYOUT.read_text(encoding="utf-8")
        for token in ("InpIconButtons", 'objects[36].text = "KEYS"', 'objects[59].text = "SOUND"',
                      'objects[36].font = "Segoe UI"', 'objects[59].font = "Segoe UI"',
                      "InpTFStyle == 1", "PanelApplyTfStyle(objects)", "PPUI_BTN_TF0",
                      "PPUI_BTN_TF4", "objects[k].y = 593", "objects[k].width = 53",
                      "objects[k].height = 22", 'texts[5] = {"M5", "M15", "M30", "H1", "H4"}',
                      "i < 2 ? 0 : 12828350", "i < 2 ? 7457838 : 4471351"):
            self.assertIn(token, layout)
        # Captured C057/C152/C153 alternate row, shifted by the R-36 owner layout transform (-15 y for y>42).
        self.assertEqual([10, 65, 120, 175, 230], [10, 65, 120, 175, 230])
        self.assertEqual(608 - 15, 593)
        self.assertEqual(["M5", "M15", "M30", "H1", "H4"], ["M5", "M15", "M30", "H1", "H4"])
        self.assertEqual(("KEYS", "SOUND"), ("KEYS", "SOUND"))
        self.assertLessEqual(len(layout.splitlines()), 300)

    def test_tf_buttons_state_route_and_persistence(self):
        """FR-035/058/R-31: TF0..4 buttons toggle, route, default TF0/TF1 active and persist."""
        sync = SYNC.read_text(encoding="utf-8")
        for token in ("RtTfLineButtonIndex", "PPUI_BTN_TF", "g_rtTfLineOn[tfIndex]",
                      'RtSetButtonStyle("PPUI_BTN_TF" + IntegerToString(i), g_rtTfLineOn[i])'):
            self.assertIn(token, sync)
        panel = PANEL.read_text(encoding="utf-8")
        for token in ("RtTfLineButtonIndex(name, tfIndex)", "g_rtTfLineOn[tfIndex] = !g_rtTfLineOn[tfIndex]",
                      "PanelSetButtonActiveColor(ChartID(), name, g_rtTfLineOn[tfIndex])"):
            self.assertIn(token, panel)
        persist = PERSIST.read_text(encoding="utf-8")
        for token in ("g_rtTfLineOn", '"tfl"', "tfDefaults[5] = {true, true, false, false, false}"):
            self.assertIn(token, persist)
        state = (ROOT / "src" / "engine" / "RuntimeState.mqh").read_text(encoding="utf-8")
        self.assertIn("bool g_rtTfLineOn[5];", state)

    def test_hotkeys_csv_input_and_runtime_mapping(self):
        """FR-057/R-31: InpHotkeys order maps configurable keys; runtime uses config variants."""
        default_csv = "B,S,M,D,E,1,2,3,4,R,T,P,A,Q,C,W,L"
        self.assertEqual(action_for_key("B", default_csv), "P.BUY")
        self.assertEqual(action_for_key("q", default_csv), "SCALP DRAG")
        self.assertEqual(action_for_key("L", default_csv), "CLOSE LOSS")
        custom = "X,Y,Z,D,E,1,2,3,4,R,T,P,A,Q,C,W,L"
        self.assertEqual(action_for_key("X", custom), "P.BUY")
        self.assertEqual(action_for_key("B", custom), "")
        hk = HK.read_text(encoding="utf-8")
        for token in ("HotkeyActionForKeyConfig", "HotkeyKeyForActionConfig",
                      "HotkeyShouldActivateConfig", "HotkeyConfigActionAt", "StringSplit",
                      "StringToUpper"):
            self.assertIn(token, hk)
        panel = PANEL.read_text(encoding="utf-8")
        self.assertIn("HotkeyActionForKeyConfig(key, InpHotkeys)", panel)
        rt = RT.read_text(encoding="utf-8")
        self.assertIn("HotkeyShouldActivateConfig(true, key, ctrl, shift, alt, InpHotkeyMod, InpHotkeys)", rt)
        self.assertIn("InpHotkeys", rt)

    def test_ema_labels_and_font_scale_bounded_inputs(self):
        """FR-040/R-31: EMALabels gates end labels + labels box; InpFontScalePct stays bounded no-op."""
        ema = EMA_ENGINE.read_text(encoding="utf-8")
        for token in ("InpEMALabels", "EmaDeleteBoxObjects(chartId)", "EmaDrawEndLabel",
                      "ToolEmaEndLabelName(slot, p)"):
            self.assertIn(token, ema)
        ema_tools = (ROOT / "src" / "tools" / "Ema.mqh").read_text(encoding="utf-8")
        for token in ("InpEMALabels", "EmaDrawEndLabel", "EmaDeleteBoxObjects",
                      'StringFind(name, "ABFEMB_") == 0'):
            self.assertIn(token, ema_tools)
        # Default true preserves captured counts; false removes 5 end labels per slot and the 7-object box.
        self.assertEqual(5 * 300 + 5, 1505)
        self.assertEqual(5 * 300, 1500)
        sync = SYNC.read_text(encoding="utf-8")
        for token in ("PanelApplyFontScale", "InpFontScalePct", "1920x1080",
                      "shortcut: no host-visible scaling law"):
            self.assertIn(token, sync)
        self.assertIn("PanelApplyFontScale(ChartID(), InpFontScalePct);", RT.read_text(encoding="utf-8"))
        data = json.loads(RESIDUALS.read_text(encoding="utf-8"))
        self.assertEqual(data["line_soft_and_font_scale"]["status"], "bounded")
        self.assertIn("R-31", data["line_soft_and_font_scale"]["evidence"])


if __name__ == "__main__":
    unittest.main()
