"""Integrated EA/runtime wiring static contract tests (OPS-001, FR-PRC-016)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EA = ROOT / "src" / "ABFExpert.mq5"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
RT_STATE = ROOT / "src" / "engine" / "RuntimeState.mqh"
RT_PANEL = ROOT / "src" / "engine" / "RuntimePanel.mqh"
RT_CONTROLS = ROOT / "src" / "engine" / "RuntimeControls.mqh"
RT_SETUP = ROOT / "src" / "engine" / "RuntimeSetupUi.mqh"
RT_SYNC = ROOT / "src" / "engine" / "RuntimePanelSync.mqh"
RT_PERSIST = ROOT / "src" / "engine" / "RuntimePersist.mqh"
RT_POINTER = ROOT / "src" / "engine" / "RuntimePointer.mqh"
RT_TRADE_UI = ROOT / "src" / "engine" / "RuntimeTradeUi.mqh"
RT_TRADE_TRACK = ROOT / "src" / "engine" / "RuntimeTradeTrack.mqh"
RT_SCALP = ROOT / "src" / "engine" / "RuntimeScalp.mqh"
RT_STATEFILE = RT_STATE


def runtime_text():
    return "".join(p.read_text(encoding="utf-8") for p in
                   (RT, RT_STATE, RT_PANEL, RT_CONTROLS, RT_SETUP,
                    RT_SYNC, RT_PERSIST, RT_POINTER, RT_TRADE_UI, RT_TRADE_TRACK, RT_SCALP))


class RuntimeIntegrationTest(unittest.TestCase):
    def test_ea_is_thin_and_wires_runtime_hooks(self):
        """OPS-001, FR-PRC-016: ABFExpert delegates to runtime; lifecycle hooks call router."""
        ea = EA.read_text(encoding="utf-8")
        for token in ('#include "engine/Runtime.mqh"', "RtRuntimeInit();", "RtRuntimeDeinit();",
                      "RtRuntimeTick();", "RtRuntimeTimer();", "RtRuntimeChartEvent(",
                      "OnTradeTransaction", "RtHandleTradeTransaction(trans)"):
            self.assertIn(token, ea)
        self.assertLessEqual(len(ea.splitlines()), 300)
        rt = runtime_text()
        for token in ("RtHandlePanelClick", "ABF_TOGGLE_BTN", "ABF_OBJ_BTN", "PPUI_BTN_ZM",
                      "PPUI_BTN_PBUY", "PPUI_BTN_SET", "PPUI_BTN_CANCELP", "PPUI_BTN_CLOSE25",
                      "PPUI_BTN_CLOSEWIN", "PPUI_BTN_RISKFREE", "PPUI_BTN_TRAIL",
                      "PPUI_BTN_PTRAIL", "PPUI_BTN_APARTIAL", "PPUI_BTN_PLIMIT",
                      "PPUI_BTN_RISKGUARD", "PPUI_BTN_AUTOCLOSE", "PPUI_BTN_FREE",
                      "PPUI_BTN_TVDARK", "PPUI_BTN_KEYS", "PPUI_BTN_SHOT",
                      "RtHandleToolButton", "RtHandleHotkeyAction", "RtRuntimeTick",
                      "RtRuntimeTimer", "RtRuntimeChartEvent", "ObjectVisibilitySetAll",
                      "OrderGatewayValidateRequest", "OrderGatewayRiskLockAllows",
                      "PartialCloseApply", "SelectiveCloseApply", "RiskFreeApply",
                      "ProfitLimitEvaluate", "AutoCloseDdEvaluate", "RiskGuardEvaluate",
                      "DdOverlayRender", "CandleTimerRender", "SessionWindowText",
                      "RtHandleTradeTransaction", "DEAL_ENTRY_IN", "DEAL_ENTRY_OUT",
                      "HistoryDealSelect", "ScreenshotCapture", "ScreenshotLogLine",
                      "FfNewsLoadedFreshLog", "FfNewsPlotSelected",
                      "RtToolEngineSync", "RtToolEngineRefreshAll", "RtHandleStepper",
                      "PPUI_STP_SIZE_M", "PPUI_STP_SL_P", "PPUI_EDIT_TRAIL",
                      "PPUI_EDIT_PLIMIT", "PPUI_EDIT_RISKPCT", "RtFetchAndPlotNews",
                      "FfNewsRetryDue", "PPUI_BTN_SCALP", "TERMINAL_KEYSTATE_CONTROL",
                      "TERMINAL_KEYSTATE_SHIFT", "TERMINAL_KEYSTATE_MENU",
                      "RtTradeTrackReset", "RtTradeLabelsRefresh", "RtTradeUiSync",
                      "RtScalpHandleMouseMove", "RtScalpHandlePendingDrag", "RtScalpHandleClick",
                      "RtScalpCancelDrag", "RtScalpResetInteraction"):
            self.assertIn(token, rt)
        for removed in ("PPUI_BTN_SOUND", "PPUI_SPREAD", "g_rtSoundOn", "SoundSetEnabled"):
            self.assertNotIn(removed, rt)
        for path in (RT, RT_STATE, RT_PANEL):
            self.assertLessEqual(len(path.read_text(encoding="utf-8").splitlines()), 300)

    def test_setup_lines_zones_grid_and_rr_controls_contract(self):
        """FR-012..014/018: setup objects, dynamic RR controls, drag recompute, delete on off."""
        setup = (ROOT / "src" / "engine" / "RuntimeSetupUi.mqh").read_text(encoding="utf-8")
        panel = (ROOT / "src" / "engine" / "RuntimePanel.mqh").read_text(encoding="utf-8")
        rt = (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8")
        for token in ("PP_LINE_ENTRY", "PP_LINE_SL", "PP_LINE_TP", "PP_ZONE_SL", "PP_ZONE_TP",
                      "PP_TXT_ENTRY", "PP_TXT_SL", "PP_TXT_TP", "PP_RGRID_L",
                      "PP_RGRID_T", "PP_RRLBL", "PP_RRLOCK", "PP_RR_", "PP_PFLOCK",
                      "OBJ_HLINE", "OBJ_RECTANGLE", "RtSetupRender", "RtSetupUpdateLiveLabel",
                      "RtSetupHandleObjectDrag", "LineSetupRrLabel", "RrControlsToggleLock",
                      "RrControlsQuickRr", "LineSetupMoveSL", "LineSetupMoveTP"):
            self.assertIn(token, setup)
        for token in ("RtHandleSetupRrButton", "PP_RRLOCK", "PP_PFLOCK", "RtSetupRender();"):
            self.assertIn(token, panel)
        for token in ("RtSetupDeleteAll", "RtSetupUpdateLiveLabel", "CHARTEVENT_OBJECT_DRAG",
                      "RtSetupHandleObjectDrag"):
            self.assertIn(token, rt)
        for name in ("RuntimeSetupUi.mqh", "RuntimeControls.mqh", "RuntimePanel.mqh", "Runtime.mqh"):
            lines = len((ROOT / "src" / "engine" / name).read_text(encoding="utf-8").splitlines())
            self.assertLessEqual(lines, 300, name)
        self.assertNotIn("OrderSend(", setup)
        self.assertNotIn("WebRequest(", setup)

    def test_auto_close_runtime_only_touches_owned_positions(self):
        """FR-027/028 + SEC-004: R-level partial/stop via gateway, own magic/symbol filter."""
        src = (ROOT / "src" / "engine" / "RuntimeAutoClose.mqh").read_text(encoding="utf-8")
        rt = (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8")
        for token in ("RtAutoCloseTick", "RtAutoCloseReset", "RtAutoClosePrune",
                      "PositionGetString(POSITION_SYMBOL) != _Symbol",
                      "PositionGetInteger(POSITION_MAGIC) != InpMagic",
                      "AutoCloseBreakEven", "AutoCloseStopForTrigger",
                      "AutoCloseLevelVolume", "AutoClosePartialLog", "AutoCloseStopLog",
                      "OrderGatewayClosePartial", "OrderGatewayModifyPosition",
                      "TrailingIsFavorable"):
            self.assertIn(token, src)
        for forbidden in ("OrderSend(", "PositionClose", "PositionModify(", "WebRequest("):
            self.assertNotIn(forbidden, src)
        self.assertLessEqual(len(src.splitlines()), 300)
        self.assertIn("RtAutoCloseTick();", rt)
        self.assertIn("RtAutoCloseReset();", rt)

    def test_runtime_has_no_direct_trade_api_or_extra_network_outside_gateway(self):
        """FR-PRC-016/OPS-001: runtime delegates trade sends to OrderGateway, WebRequest only in FfNews."""
        rt = runtime_text()
        for forbidden in ("OrderSend(", "PositionClose", "PositionModify(", "WebRequest("):
            self.assertNotIn(forbidden, rt)

    def test_persistence_control_sync_drag_and_trailing_reset_contract(self):
        """FR-006/028/053/056/058/061: state restore/save, control/theme sync, drag, scroll and trail reset hooks."""
        rt = runtime_text()
        for token in ("RtLoadRuntimeState", "RtSaveRuntimeState", "RtSyncPanelTexts", "RtSyncPanelButtons",
                      "RtSyncLockIndicators", "RtApplyTheme", "RtRenderPanel", "RtSizeModeButton",
                      "RtHandleMouseMove", "RtHandleChartChange", "RtCheckTrailReset",
                      "PanelSaveState(_Symbol, RtAccount(), g_rtPanelState)", "PPUI_EDIT_INITBAL",
                      "CHARTEVENT_MOUSE_MOVE", "CHARTEVENT_CHART_CHANGE",
                      "CHART_EVENT_MOUSE_MOVE", "GlobalVariablesFlush",
                      "g_rtTrailResetPending", "LogTradeClosedTrailReset"):
            self.assertIn(token, rt)
        persist = RT_PERSIST.read_text(encoding="utf-8")
        for key in ('"sizemode"', '"size_lot"', '"size_pct"', '"size_usd"', '"sl"', '"tp"', '"qr"',
                    '"trail"', '"ptrail"', '"appct"', '"acpct"', '"plpct"', '"riskpct"', '"ddd"',
                    '"ddm"', '"marketbuy"', '"plon"', '"riskguard"', '"autoclose"', '"apon"',
                    '"trailon"', '"ptrailon"', '"keyson"', '"shoton"', '"freescroll"', '"scalp"',
                    '"bos"', '"choch"', '"rrlock"', '"rrlockval"', "HotkeyKeysTooltip"):
            self.assertIn(key, persist)
        sync = RT_SYNC.read_text(encoding="utf-8")
        for token in ("LOCKED", "PROFIT LIMIT", "ObjectVisibilityButtonColor",
                      "ThemeActiveTimeframeColor", "ABF_TELEGRAM_TAG", "10195084", "6905434"):
            self.assertIn(token, sync)
        pointer = RT_POINTER.read_text(encoding="utf-8")
        for token in ("RtOwnedPositionsExist", "RtHandleMouseMove", "PanelDragBy", "RtTradeUiSync();",
                      "PanelHandleAutoScrollPast", "Print(LogTradeClosedTrailReset())"):
            self.assertIn(token, pointer)
        panel = RT_PANEL.read_text(encoding="utf-8")
        for token in ("RtSizeModeButton(ABF_SIZE_LOT)", "RtApplyTheme(", "ObjectVisibilityButtonColor"):
            self.assertIn(token, panel)
        for path in (RT_PERSIST, RT_SYNC, RT_POINTER, RT_PANEL, RT, RT_STATE,
                     RT_TRADE_UI, RT_TRADE_TRACK, RT_SCALP):
            self.assertLessEqual(len(path.read_text(encoding="utf-8").splitlines()), 300, path.name)


if __name__ == "__main__":
    unittest.main()
