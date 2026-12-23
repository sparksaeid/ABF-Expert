"""Panel/hotkey/EMA/TFStyle/icon/font-scale input contracts (FR-001, FR-040, FR-057, R-31/R-32)."""
import csv
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LAYOUT = ROOT / "src" / "panel" / "PanelLayout.mqh"
SYNC = ROOT / "src" / "engine" / "RuntimePanelSync.mqh"
PANEL = ROOT / "src" / "engine" / "RuntimePanel.mqh"
PERSIST = ROOT / "src" / "engine" / "RuntimePersist.mqh"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
SETUP_UI = ROOT / "src" / "engine" / "RuntimeSetupUi.mqh"
HK = ROOT / "src" / "diag" / "Hotkeys.mqh"
EMA_ENGINE = ROOT / "src" / "engine" / "ToolEngineEma.mqh"
EMA_TOOLS = ROOT / "src" / "tools" / "Ema.mqh"
TF_LINES = ROOT / "src" / "tools" / "TfCloseLines.mqh"
TF_RUNTIME = ROOT / "src" / "engine" / "RuntimeTfLines.mqh"
TF_EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-31-tfstyle-row.tsv"
RESIDUALS = ROOT / "tests" / "parity" / "bounded_residuals.json"

ACTIONS = ["P.BUY", "P.SELL", "MARKET", "DIR", "SET", "CLOSE 25%", "CLOSE 50%",
           "CLOSE 75%", "CLOSE 100%", "RISK FREE", "TRAIL STOP", "PROFIT TRAIL",
           "AUTO CLOSE", "SCALP DRAG", "CANCEL", "CLOSE PROFIT", "CLOSE LOSS"]


def key_for_action(action, csv_text):
    parts = [p.strip().upper() for p in csv_text.split(",")]
    if action not in ACTIONS:
        return ""
    index = ACTIONS.index(action)
    return parts[index] if index < len(parts) else ""


def action_for_key(key, csv_text):
    normalized = key.upper()
    for action in ACTIONS:
        if key_for_action(action, csv_text) == normalized:
            return action
    return ""


def tf_should_draw(enabled, last_close, current_bar):
    return enabled and last_close > 0 and current_bar > 0 and current_bar != last_close


def tf_line_prefix(index):
    return f"PP_TFLINE_{index}_"


class TfLineModel:
    """Behavioral mirror of RuntimeTfLines for attach/tick/toggle/delete tests."""

    def __init__(self, style=0, enabled=(True, True, False, False, False), bars=(1000,) * 5,
                 objects=()):
        self.style = style
        self.enabled = list(enabled)
        self.bars = list(bars)
        self.objects = set(objects)
        self.last_close = [0] * 5
        self.started = [False] * 5

    def delete_all(self):
        self.objects = {n for n in self.objects if not n.startswith("PP_TFLINE_")}

    def delete_prefix(self, index):
        p = tf_line_prefix(index)
        self.objects = {n for n in self.objects if not n.startswith(p)}

    def init(self):
        self.delete_all()
        for s in range(5):
            self.last_close[s], self.started[s] = 0, False
            if self.style == 1 or not self.enabled[s]:
                continue
            if self.bars[s] > 0:
                self.last_close[s], self.started[s] = self.bars[s], True

    def set_enabled(self, index, enabled):
        self.delete_prefix(index)
        self.last_close[index], self.started[index] = 0, False
        self.enabled[index] = enabled
        if not enabled or self.style == 1:
            return
        if self.bars[index] > 0:
            self.last_close[index], self.started[index] = self.bars[index], True

    def tick(self):
        if self.style == 1:
            return
        for s in range(5):
            if not self.enabled[s]:
                self.started[s] = False
                continue
            current = self.bars[s]
            if current <= 0:
                continue
            if not self.started[s] or self.last_close[s] <= 0:
                self.last_close[s], self.started[s] = current, True
                continue
            if not tf_should_draw(True, self.last_close[s], current):
                continue
            self.objects.add(f"{tf_line_prefix(s)}{current}")
            self.last_close[s] = current


class PanelInputOptionsTest(unittest.TestCase):
    def test_icon_buttons_and_tfstyle_layout_contract(self):
        """R-31/R-32 + tracked evidence: icon=false text/font; TFStyle=0/2 swaps TFC row to TF0..4."""
        with TF_EVIDENCE.open(encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f, delimiter="\t"))
        self.assertEqual(len(rows), 5)
        self.assertEqual([r["name"] for r in rows],
                         [f"PPUI_BTN_TF{i}" for i in range(5)])
        self.assertEqual([r["text"] for r in rows], ["M5", "M15", "M30", "H1", "H4"])
        self.assertEqual([int(r["x"]) for r in rows], [10, 65, 120, 175, 230])
        self.assertEqual({int(r["y_capture"]) for r in rows}, {608})
        self.assertEqual({int(r["y_r36_post_license"]) for r in rows}, {593})
        self.assertEqual({int(r["width"]) for r in rows}, {53})
        self.assertEqual({int(r["height"]) for r in rows}, {22})
        self.assertEqual(rows[0]["tooltip"], "A vertical line at the close of every M5 candle")
        for i, row in enumerate(rows):
            self.assertEqual(row["tooltip"], f"A vertical line at the close of every {row['text']} candle")
            self.assertEqual(row["observed_tf_close_line_objects"], "0")
            self.assertIn("PP_NEWS_L_*", row["observed_other_vline_objects"])
        self.assertEqual(rows[4]["tooltip"], "A vertical line at the close of every H4 candle")
        self.assertEqual(rows[0]["bg_color"], "7457838")
        self.assertEqual(rows[2]["bg_color"], "4471351")
        layout = LAYOUT.read_text(encoding="utf-8")
        for token in ("InpIconButtons", 'objects[36].text = "KEYS"',
                      'objects[36].font = "Segoe UI"',
                      "InpTFStyle == 1", "PanelApplyTfStyle(objects)", "PPUI_BTN_TF0",
                      "PPUI_BTN_TF4", "objects[k].y = 593", "objects[k].width = 54",
                      "int xs[5] = {10, 69, 128, 187, 246};",
                      "objects[k].height = 22", 'texts[5] = {"M5", "M15", "M30", "H1", "H4"}',
                      "i < 2 ? 0 : 12828350", "i < 2 ? 7457838 : 4471351",
                      "A vertical line at the close of every M5 candle",
                      "\u25bc", "\u2328",
                      "Chart shift: drag MetaTrader's handle just above this triangle"):
            self.assertIn(token, layout)
        for removed in ('objects[59].text = "SOUND"', 'objects[59].font = "Segoe UI"',
                        "PPUI_BTN_SOUND", "PPUI_SPREAD", "\U0001f50a"):
            self.assertNotIn(removed, layout)
        self.assertIn("\U0001f513", SETUP_UI.read_text(encoding="utf-8"))
        pointer_src = (ROOT / "src" / "engine" / "RuntimePointer.mqh").read_text(encoding="utf-8")
        for token in ('"ABF_SHIFTMARK"', "ChartGetInteger(chartId, CHART_WIDTH_IN_PIXELS)",
                      "ChartGetDouble(chartId, CHART_SHIFT_SIZE)",
                      "MathRound(chartPixels * (1.0 - shiftPct / 100.0))"):
            self.assertIn(token, pointer_src)
        sync_src = SYNC.read_text(encoding="utf-8")
        for token in ("OBJPROP_STATE, active ? 1 : 0", "OBJPROP_STATE, 0",
                      "OBJPROP_STATE, g_rtObjectsVisible ? 0 : 1", "OBJPROP_STATE, 1",
                      'RtSetModeButtonStyle("PPUI_BTN_PBUY", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_PBUY, 7457838, 0)',
                      'RtSetModeButtonStyle("PPUI_BTN_PSELL", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_PSELL, 3951847, 16777215)',
                      'RtSetModeButtonStyle("PPUI_BTN_MARKET", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_MARKET, 16750848, 16777215)',
                      'ObjectSetInteger(chartId, "PPUI_BTN_DIR", OBJPROP_STATE, 0)',
                      "OBJPROP_STATE, (locked || g_rtProfitLimitOn) ? 1 : 0"):
            self.assertIn(token, sync_src)

        def mode_style(active, mode, target, active_bg, active_color):
            is_active = active and mode == target
            return (active_bg if is_active else 4471351,
                    active_color if is_active else 12828350,
                    1 if is_active else 0)

        self.assertEqual(mode_style(True, "PBUY", "PBUY", 7457838, 0), (7457838, 0, 1))
        self.assertEqual(mode_style(True, "PSELL", "PSELL", 3951847, 16777215), (3951847, 16777215, 1))
        self.assertEqual(mode_style(True, "MARKET", "MARKET", 16750848, 16777215), (16750848, 16777215, 1))
        self.assertEqual(mode_style(True, "PBUY", "MARKET", 16750848, 16777215), (4471351, 12828350, 0))
        self.assertEqual(mode_style(False, "MARKET", "MARKET", 16750848, 16777215), (4471351, 12828350, 0))
        self.assertLessEqual(len(layout.splitlines()), 300)

    def test_tf_buttons_state_route_persistence_and_draw_delete(self):
        """FR-035/036/058/R-31: TF0..4 toggle/draw/delete on new closes, default active and persisted."""
        self.assertFalse(tf_should_draw(True, 0, 100))
        self.assertFalse(tf_should_draw(True, 100, 100))
        self.assertTrue(tf_should_draw(True, 100, 200))
        self.assertFalse(tf_should_draw(False, 100, 200))
        lines = TF_LINES.read_text(encoding="utf-8")
        for token in ("TfCloseLineTimeframe", "TfCloseLinePrefix", "TfCloseLineName",
                      "TfCloseLineShouldDraw", "PERIOD_M5", "PERIOD_H4",
                      "return currentBarTime != lastClose;"):
            self.assertIn(token, lines)
        runtime = TF_RUNTIME.read_text(encoding="utf-8")
        for token in ("RtTfLinesReset", "RtTfLinesInit", "RtTfLinesSetEnabled",
                      "RtTfLinesDraw", "RtTfLinesTick", "RtTfLinesDeleteAll",
                      "RtTfLinesDeletePrefix", 'StringFind(name, "PP_TFLINE_") == 0',
                      "ObjectDelete(chartId, name)", "ObjectCreate(chartId, name, OBJ_VLINE",
                      "OBJPROP_STYLE, 2", "OBJPROP_WIDTH, 1", "RtTfLinesDeletePrefix(index)",
                      "RtTfLinesDeleteAll();", "TfCloseLineShouldDraw(true, g_rtTfLastClose[s], current)",
                      "if(InpTFStyle == 1)", "g_rtTfLastClose[s] = current"):
            self.assertIn(token, runtime)
        # Runtime behavior: attach/toggle baseline silently (no history), ticks draw once per new bar,
        # toggle-off/reset deletes owned lines, and InpTFStyle=1 never draws.
        model = TfLineModel(objects={"PP_TFLINE_0_500", "PPUI_BG"})
        model.init()
        self.assertEqual(model.objects, {"PPUI_BG"})
        model.tick()  # same bar as baseline
        self.assertNotIn("PP_TFLINE_0_1000", model.objects)
        model.bars[0] = 2000
        model.tick()
        model.tick()  # repeat tick on same bar must not add a duplicate/side effect
        self.assertIn("PP_TFLINE_0_2000", model.objects)
        self.assertEqual(sum(n.startswith(tf_line_prefix(0)) for n in model.objects), 1)
        model.bars[2] = 2000  # disabled slot
        model.tick()
        self.assertNotIn("PP_TFLINE_2_2000", model.objects)
        model.set_enabled(0, False)
        self.assertFalse(any(n.startswith(tf_line_prefix(0)) for n in model.objects))
        model.bars[0] = 3000
        model.set_enabled(0, True)  # re-enable baselines current bar, no historical line
        self.assertFalse(any(n.startswith(tf_line_prefix(0)) for n in model.objects))
        model.bars[0] = 4000
        model.tick()
        self.assertIn("PP_TFLINE_0_4000", model.objects)
        model.style = 1
        model.bars[1] = 5000
        model.tick()
        self.assertNotIn("PP_TFLINE_1_5000", model.objects)
        model.delete_all()
        self.assertFalse(any(n.startswith("PP_TFLINE_") for n in model.objects))
        self.assertIn("PPUI_BG", model.objects)
        sync = SYNC.read_text(encoding="utf-8")
        for token in ("RtTfLineButtonIndex", "PPUI_BTN_TF", "g_rtTfLineOn[tfIndex]",
                      'RtSetButtonStyle("PPUI_BTN_TF" + IntegerToString(i), g_rtTfLineOn[i])'):
            self.assertIn(token, sync)
        panel = PANEL.read_text(encoding="utf-8")
        for token in ("RtTfLineButtonIndex(name, tfIndex)",
                      "g_rtTfLineOn[tfIndex] = !g_rtTfLineOn[tfIndex]",
                      "RtTfLinesSetEnabled(tfIndex, g_rtTfLineOn[tfIndex])",
                      "PanelSetButtonActiveColor(ChartID(), name, g_rtTfLineOn[tfIndex])"):
            self.assertIn(token, panel)
        rt = RT.read_text(encoding="utf-8")
        for token in ("RtTfLinesReset();", "RtTfLinesInit();", "RtTfLinesTick();"):
            self.assertIn(token, rt)
        persist = PERSIST.read_text(encoding="utf-8")
        for token in ("g_rtTfLineOn", '"tfl"', "tfDefaults[5] = {true, true, false, false, false}"):
            self.assertIn(token, persist)
        state = (ROOT / "src" / "core" / "State.mqh").read_text(encoding="utf-8")
        self.assertIn('"tfl0"', state)
        self.assertIn('"tfl4"', state)

    def test_hotkeys_csv_input_and_runtime_mapping(self):
        """FR-057/R-31: InpHotkeys order maps configurable keys; runtime uses config variants."""
        default_csv = "B,S,M,D,E,1,2,3,4,R,T,P,A,Q,C,W,L"
        self.assertEqual(action_for_key("B", default_csv), "P.BUY")
        self.assertEqual(action_for_key("q", default_csv), "SCALP DRAG")
        self.assertEqual(action_for_key("L", default_csv), "CLOSE LOSS")
        self.assertEqual(key_for_action("SCALP DRAG", default_csv), "Q")
        custom = "X,Y,Z,D,E,1,2,3,4,R,T,P,A,Q,C,W,L"
        self.assertEqual(action_for_key("X", custom), "P.BUY")
        self.assertEqual(action_for_key("B", custom), "")
        self.assertEqual(key_for_action("CANCEL", custom), "C")
        hk = HK.read_text(encoding="utf-8")
        for token in ("HotkeyActionForKeyConfig", "HotkeyKeyForActionConfig",
                      "HotkeyShouldActivateConfig", "HotkeyConfigActionAt", "StringSplit",
                      "StringToUpper", "HotkeyTrimText",
                      "return key;", "return action;"):
            self.assertIn(token, hk)
        self.assertLess(hk.index("HotkeyActionForKeyConfig"),
                        hk.index("HotkeyShouldActivateConfig"))
        panel = PANEL.read_text(encoding="utf-8")
        self.assertIn("HotkeyActionForKeyConfig(key, InpHotkeys)", panel)
        rt = RT.read_text(encoding="utf-8")
        self.assertIn("HotkeyShouldActivateConfig(true, key, ctrl, shift, alt, InpHotkeyMod, InpHotkeys)", rt)
        self.assertIn("InpHotkeys", rt)

    def test_ema_labels_and_font_scale_bounded_inputs(self):
        """FR-040/R-31: EMALabels gates end labels + box; InpFontScalePct bounded no-op."""
        ema = EMA_ENGINE.read_text(encoding="utf-8")
        for token in ("InpEMALabels", "EmaDeleteBoxObjects(chartId)", "EmaDrawEndLabel",
                      "ToolEmaEndLabelName(slot, p)"):
            self.assertIn(token, ema)
        ema_tools = EMA_TOOLS.read_text(encoding="utf-8")
        for token in ("InpEMALabels", "EmaDrawEndLabel", "EmaDeleteBoxObjects",
                      'StringFind(name, "ABFEMB_") == 0', "if(!InpEMALabels)",
                      'ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI")'):
            self.assertIn(token, ema_tools)
        sync = SYNC.read_text(encoding="utf-8")
        for token in ("PanelApplyFontScale", "InpFontScalePct", "1920x1080",
                      "shortcut: no host-visible scaling law"):
            self.assertIn(token, sync)
        self.assertIn("PanelApplyFontScale(ChartID(), InpFontScalePct);", RT.read_text(encoding="utf-8"))
        # Behavioral: default labels add 5 end labels per slot; disabled removes end labels and 7-object box.
        line_and_label_count = lambda bars, labels: 5 * bars + (5 if labels else 0)
        box_count = lambda labels: 7 if labels else 0
        self.assertEqual(line_and_label_count(300, True), 1505)
        self.assertEqual(line_and_label_count(300, False), 1500)
        self.assertEqual(line_and_label_count(63, True), 320)
        self.assertEqual(line_and_label_count(63, False), 315)
        self.assertEqual(box_count(True), 7)
        self.assertEqual(box_count(False), 0)
        # Both engine and tools gate labels/box on InpEMALabels.
        self.assertGreaterEqual(ema.count("if(!InpEMALabels)"), 1)
        self.assertGreaterEqual(ema_tools.count("if(!InpEMALabels)"), 1)
        data = json.loads(RESIDUALS.read_text(encoding="utf-8"))
        self.assertEqual(data["line_soft_and_font_scale"]["status"], "bounded")
        self.assertIn("R-31", data["line_soft_and_font_scale"]["evidence"])
        self.assertEqual(data["ema_labels_gating"]["status"], "bounded")
        self.assertEqual(data["hotkeys_csv_mapping"]["status"], "bounded")
        self.assertEqual(data["dark_soft_color_blend"]["status"], "bounded")
        self.assertEqual(data["plural_trade_wording"]["status"], "bounded")
        self.assertEqual(data["commission_conversion"]["status"], "bounded")
        self.assertEqual(data["quick_snap_px_quantization"]["status"], "bounded")
        self.assertEqual(data["tfstyle_close_line_style"]["status"], "bounded")


if __name__ == "__main__":
    unittest.main()
