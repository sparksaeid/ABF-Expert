"""Integrated EA/runtime wiring static contract tests (OPS-001, FR-PRC-016)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EA = ROOT / "src" / "ABFExpert.mq5"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
RT_STATE = ROOT / "src" / "engine" / "RuntimeState.mqh"
RT_PANEL = ROOT / "src" / "engine" / "RuntimePanel.mqh"


class RuntimeIntegrationTest(unittest.TestCase):
    def test_ea_is_thin_and_wires_runtime_hooks(self):
        """OPS-001, FR-PRC-016: ABFExpert delegates to runtime; lifecycle hooks call router."""
        ea = EA.read_text(encoding="utf-8")
        for token in ('#include "engine/Runtime.mqh"', "RtRuntimeInit();", "RtRuntimeDeinit();",
                      "RtRuntimeTick();", "RtRuntimeTimer();", "RtRuntimeChartEvent(",
                      "OnTradeTransaction", "RtHandleTradeTransaction(trans)"):
            self.assertIn(token, ea)
        self.assertLessEqual(len(ea.splitlines()), 300)
        rt = RT.read_text(encoding="utf-8") + RT_STATE.read_text(encoding="utf-8") + RT_PANEL.read_text(encoding="utf-8")
        for token in ("RtHandlePanelClick", "ABF_TOGGLE_BTN", "ABF_OBJ_BTN", "PPUI_BTN_ZM",
                      "PPUI_BTN_PBUY", "PPUI_BTN_SET", "PPUI_BTN_CANCELP", "PPUI_BTN_CLOSE25",
                      "PPUI_BTN_CLOSEWIN", "PPUI_BTN_RISKFREE", "PPUI_BTN_TRAIL",
                      "PPUI_BTN_PTRAIL", "PPUI_BTN_APARTIAL", "PPUI_BTN_PLIMIT",
                      "PPUI_BTN_RISKGUARD", "PPUI_BTN_AUTOCLOSE", "PPUI_BTN_FREE",
                      "PPUI_BTN_TVDARK", "PPUI_BTN_SOUND", "PPUI_BTN_KEYS", "PPUI_BTN_SHOT",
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
                      "TERMINAL_KEYSTATE_SHIFT", "TERMINAL_KEYSTATE_MENU"):
            self.assertIn(token, rt)
        for path in (RT, RT_STATE, RT_PANEL):
            self.assertLessEqual(len(path.read_text(encoding="utf-8").splitlines()), 300)

    def test_runtime_has_no_direct_trade_api_or_extra_network_outside_gateway(self):
        """FR-PRC-016/OPS-001: runtime delegates trade sends to OrderGateway, WebRequest only in FfNews."""
        rt = RT.read_text(encoding="utf-8") + RT_STATE.read_text(encoding="utf-8") + RT_PANEL.read_text(encoding="utf-8")
        for forbidden in ("OrderSend(", "PositionClose", "PositionModify(", "WebRequest("):
            self.assertNotIn(forbidden, rt)


if __name__ == "__main__":
    unittest.main()
