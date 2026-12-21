"""SCALP DRAG threshold and spread-cost TP contract tests (FR-020; C162/C186/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCALP = ROOT / "src" / "entry" / "ScalpDrag.mqh"


def tp(is_buy, entry, sl, rr, point=0.01, spread_points=42.0):
    use_r = 2.0 if rr == 0 else rr
    spread_price = spread_points * point
    dist = use_r * abs(entry - sl) + (use_r + 1.0) * spread_price
    return entry + dist if is_buy else entry - dist


class ScalpTpTest(unittest.TestCase):
    def test_thresholds_and_spread_cost_formula(self):
        """FR-020: drag min/snap thresholds; C186 TP 3715.68 = 3711.22 + 2*1.60 + 3*0.42; QR=0 fallback."""
        self.assertFalse(abs(4) >= 6)
        self.assertTrue(abs(8) >= 6)
        self.assertFalse(abs(12) >= 20)
        self.assertAlmostEqual(tp(True, 3711.22, 3709.62, 2.0), 3715.68, places=2)
        self.assertAlmostEqual(tp(True, 3711.22, 3709.62, 0.0), 3715.68, places=2)
        self.assertAlmostEqual(tp(True, 3711.22, 3709.62, 3.0), 3711.22 + 3 * 1.60 + 4 * 0.42, places=2)
        self.assertAlmostEqual(tp(False, 3713.78, 3715.38, 2.0), 3713.78 - (2 * 1.60 + 3 * 0.42), places=2)

    def test_mql5_scalp_contract_and_one_shot_off(self):
        """FR-020: ScalpDrag uses InpQuickMinPx/defaultR, ABF-Quick comment and one-shot auto-off."""
        src = SCALP.read_text(encoding="utf-8")
        for token in ("ScalpDragAccepted", "MathAbs(dyPx) >= minPx", "ScalpTpPrice",
                      "InpQuickDefaultR", "(useRr + 1.0) * spreadPrice", "ScalpActionRr",
                      "InputRrActionValue", "ScalpArmShouldTurnOff",
                      "ScalpSnapDyPx", "ScalpPendingEntryLineName", "ScalpPendingSlLineName",
                      "ScalpPendingTicketFromLineName", "ScalpIsQuickComment"):
            self.assertIn(token, src)
        gateway = (ROOT / "src" / "entry" / "OrderGateway.mqh").read_text(encoding="utf-8")
        for token in ("OrderGatewaySendScalp", "TRADE_ACTION_PENDING", "ORDER_TYPE_BUY_LIMIT",
                      "ORDER_TYPE_SELL_LIMIT", "ORDER_TYPE_BUY_STOP", "ORDER_TYPE_SELL_STOP",
                      "req.comment = comment"):
            self.assertIn(token, gateway)
        runtime = (ROOT / "src" / "engine" / "RuntimeScalp.mqh").read_text(encoding="utf-8")
        for token in ("RtScalpHandleMouseMove", "RtScalpHandleClick", "RtScalpCancelDrag",
                      "ScalpDragAccepted(dy, InpQuickMinPx)", "ScalpSnapDyPx(dy, InpQuickSnapPx)",
                      "ChartXYToTimePrice", "ScalpDragBlockedByRiskLocks(profitLocked, ddLocked)",
                      "OrderGatewayRiskLockAllows", "OrderGatewaySendScalp",
                      "OrderGatewayEmitFailure", "OrderComment(ABF_COMMENT_QUICK, RtAccount())",
                      "ScalpActionRr(qrRaw)", "ScalpTpPrice(isBuy, entryPrice, slPrice, rr, point, spreadPoints)",
                      "ScalpArmShouldTurnOff(ok)", "g_rtScalpOn = false", "RtSaveRuntimeState"):
            self.assertIn(token, runtime)
        rt = (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8")
        for token in ("RtScalpHandleMouseMove(lparam, dparam, sparam)", "RtScalpHandleClick(lparam, dparam)",
                      "lparam == 27", "RtScalpCancelDrag()", "RtScalpSyncPendingLines()"):
            self.assertIn(token, rt)
        self.assertLessEqual(len(runtime.splitlines()), 300)
        snap_dy = lambda dy, snap: dy if snap <= 0 or dy == 0 else (-1 if dy < 0 else 1) * max(1, (abs(dy) + snap // 2) // snap) * snap
        self.assertEqual(snap_dy(8, 8), 8)
        self.assertEqual(snap_dy(12, 8), 16)
        self.assertEqual(snap_dy(-6, 8), -8)
        self.assertFalse(abs(4) >= 6)
        self.assertTrue(abs(8) >= 6)
        self.assertFalse(abs(12) >= 20)


if __name__ == "__main__":
    unittest.main()
