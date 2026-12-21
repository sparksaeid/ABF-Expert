"""Open-trade/pending label text, R:R, DD expanded text and SL-lock contract tests (FR-019, FR-029, R-31/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TRADE = ROOT / "src" / "entry" / "TradeLabels.mqh"
UI = ROOT / "src" / "engine" / "RuntimeTradeUi.mqh"
TRACK = ROOT / "src" / "engine" / "RuntimeTradeTrack.mqh"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
PTR = ROOT / "src" / "engine" / "RuntimePointer.mqh"


def signed_money(usd):
    return ("+$ " if usd >= 0 else "-$ ") + f"{abs(usd):.2f}"


def signed_pct(pct):
    return ("+" if pct >= 0 else "-") + f"{abs(pct):.2f}%"


def sl_text(price, usd, pct):
    return f"{price:.2f}  |  {signed_money(usd)}  ({signed_pct(pct)})"


def tp_text(price, usd, pct):
    return f"TP  {price:.2f}  |  {signed_money(usd)}  ({signed_pct(pct)})"


def rr_text(is_buy, entry, sl, tp, live, initial_sl):
    risk = abs(entry - initial_sl)
    current = ((live - entry) if is_buy else (entry - live)) / risk
    risk_free = sl >= entry if is_buy else sl <= entry
    target = "risk-free" if risk_free else f"{((tp - entry) if is_buy else (entry - tp)) / risk:.2f}R"
    return "R:R  " + ("+" if current >= 0 else "-") + f"{abs(current):.2f}R   /   target " + target


def move_usd(is_buy, entry, price, volume, tick_value=1.0, tick_size=0.01):
    move = price - entry if is_buy else entry - price
    return move * volume * tick_value / tick_size


def sl_move_allowed(lock, is_buy, old_sl, new_sl):
    if not lock or old_sl <= 0:
        return True
    if new_sl <= 0:
        return False
    if abs(new_sl - old_sl) < 1e-9:
        return True
    return new_sl >= old_sl if is_buy else new_sl <= old_sl


class TradeLabelsTest(unittest.TestCase):
    def test_sl_tp_text_matches_captured_scalp_pending(self):
        """FR-019/R-32: C186 pending labels use signed $/pct and TP prefix."""
        balance = 888.89
        usd = move_usd(True, 3711.22, 3709.62, 0.04)
        self.assertAlmostEqual(usd, -6.40, places=6)
        self.assertEqual(sl_text(3709.62, usd, usd / balance * 100.0),
                         "3709.62  |  -$ 6.40  (-0.72%)")
        tp_usd = move_usd(True, 3711.22, 3715.68, 0.04)
        self.assertAlmostEqual(tp_usd, 17.84, places=6)
        self.assertEqual(tp_text(3715.68, tp_usd, tp_usd / balance * 100.0),
                         "TP  3715.68  |  +$ 17.84  (+2.01%)")

    def test_rr_text_matches_captured_levels_and_risk_free_state(self):
        """FR-019: C257/C260/C261 live R and target risk-free; signed target otherwise."""
        self.assertEqual(rr_text(False, 3711.63, 3711.21, 3706.69, 3709.03, 3712.69),
                         "R:R  +2.45R   /   target risk-free")
        self.assertEqual(rr_text(False, 3710.60, 3710.18, 3705.68, 3709.1312, 3711.28),
                         "R:R  +2.16R   /   target risk-free")
        self.assertEqual(rr_text(False, 3710.60, 3709.08, 3705.68, 3707.7916, 3711.28),
                         "R:R  +4.13R   /   target risk-free")
        self.assertEqual(rr_text(False, 100.0, 105.0, 90.0, 98.0, 105.0),
                         "R:R  +0.40R   /   target 2.00R")
        self.assertEqual(rr_text(False, 100.0, 105.0, 90.0, 102.5, 105.0),
                         "R:R  -0.50R   /   target 2.00R")
        positive_sl = move_usd(False, 3711.63, 3711.21, 0.03)
        self.assertAlmostEqual(positive_sl, 1.26, places=6)
        self.assertEqual(sl_text(3711.21, positive_sl, positive_sl / 877.4 * 100.0),
                         "3711.21  |  +$ 1.26  (+0.14%)")

    def test_sl_lock_allows_only_closer_moves(self):
        """R-31: InpLockSLAfterEntry=true blocks farther BUY/SELL SL moves; false allows."""
        self.assertFalse(sl_move_allowed(True, True, 3712.50, 3711.83))
        self.assertTrue(sl_move_allowed(True, True, 3712.50, 3722.64))
        self.assertTrue(sl_move_allowed(False, True, 3712.50, 3711.83))
        self.assertFalse(sl_move_allowed(True, False, 3700.0, 3701.0))
        self.assertTrue(sl_move_allowed(True, False, 3700.0, 3699.0))
        self.assertTrue(sl_move_allowed(True, True, 3712.50, 3712.50))
        # Removing an existing stop is never a closer move when locked.
        self.assertFalse(sl_move_allowed(True, True, 3712.50, 0.0))
        self.assertFalse(sl_move_allowed(True, False, 3700.0, 0.0))
        self.assertTrue(sl_move_allowed(False, True, 3712.50, 0.0))
        self.assertTrue(sl_move_allowed(True, True, 0.0, 0.0))

    def test_mql5_helpers_and_runtime_callers_are_wired(self):
        """R-1/R-2: runtime labels/DD/lock helpers are called by lifecycle and chart events."""
        trade = TRADE.read_text(encoding="utf-8")
        for token in ("TradeSlLabelName", "TradeSlHeaderName", "TradeTpLabelName",
                      "TradeSlLabelText", "TradeTpLabelText", "TradeRrOpenText",
                      "TradeRrIsRiskFree", "TradeSlMoveAllowed", "TradeLabelTicketFromName",
                      "PP_RTXT_SL_", "PP_RTXT_TP_", "risk-free", "   /   target "):
            self.assertIn(token, trade)
        ui = UI.read_text(encoding="utf-8")
        for token in ("RtTradeRenderSlTp", "InpShowTradeSLTP", "RtTradeRenderOpenRr",
                      "InpShowLiveRR", "RrControlsShowOpenTradeRrLabel",
                      "RrControlsOpenTradeRrLabelName", "RtTradeSyncLabels",
                      "RtTradeTicketActiveOwn", "RtTradeOpenStats", "DdOverlayRenderTrades",
                      "RtTradeLabelsRefresh", "RtTradeUiSync", "PP_RTXT_"):
            self.assertIn(token, ui)
        track = TRACK.read_text(encoding="utf-8")
        for token in ("RtTradeTrackInitialSl", "RtTradeTrackSync", "InpLockSLAfterEntry",
                      "TradeSlMoveAllowed", "OrderGatewayModifyPosition", "RtTradeTrackPrune",
                      "TradeSlMoveAllowed(InpLockSLAfterEntry, isBuy, oldSl, currentSl)",
                      "OrderGatewayModifyPosition(ticket, oldSl, tp, retcode)",
                      "if(currentSl > 0.0 && MathAbs(currentSl - oldSl) <= eps)"):
            self.assertIn(token, track)
        self.assertIn("if(newSl <= 0.0)", trade)
        self.assertIn("return false;", trade)
        self.assertIn("if(!TradeSlMoveAllowed(InpLockSLAfterEntry, isBuy, oldSl, currentSl))", track)
        sync = track[track.index("void RtTradeTrackSync"):]
        self.assertNotIn("if(currentSl <= 0.0)\n         continue;", sync)
        self.assertLess(sync.index("if(oldSl <= 0.0)"), sync.index("TradeSlMoveAllowed"))
        self.assertLess(sync.index("if(!TradeSlMoveAllowed"), sync.index("OrderGatewayModifyPosition"))
        # Runtime behavior mirror: removal/farther move under lock requests restore of old SL; closer passes.
        def sync_step(lock, is_buy, old_sl, current_sl, eps=0.001):
            if old_sl <= 0:
                return ("adopt" if current_sl > 0 else "hold", current_sl if current_sl > 0 else old_sl)
            if current_sl > 0 and abs(current_sl - old_sl) <= eps:
                return ("keep", old_sl)
            if not sl_move_allowed(lock, is_buy, old_sl, current_sl):
                return ("restore", old_sl)
            return ("accept", current_sl)
        self.assertEqual(sync_step(True, True, 3712.50, 0.0), ("restore", 3712.50))
        self.assertEqual(sync_step(True, False, 3700.00, 0.0), ("restore", 3700.00))
        self.assertEqual(sync_step(True, True, 3712.50, 3711.00), ("restore", 3712.50))
        self.assertEqual(sync_step(True, True, 3712.50, 3720.00), ("accept", 3720.00))
        self.assertEqual(sync_step(True, False, 3700.00, 3690.00), ("accept", 3690.00))
        self.assertEqual(sync_step(False, True, 3712.50, 0.0), ("accept", 0.0))
        self.assertEqual(sync_step(True, True, 0.0, 3712.50), ("adopt", 3712.50))
        self.assertEqual(sync_step(True, True, 3712.50, 3712.5005), ("keep", 3712.50))
        rt = RT.read_text(encoding="utf-8")
        for token in ("RtTradeTrackReset();", "RtTradeLabelsRefresh();", "RtTradeUiSync();"):
            self.assertIn(token, rt)
        self.assertNotIn("OrderSend(", ui)
        self.assertNotIn("PositionModify(", ui)
        for path in (TRADE, UI, TRACK):
            lines = len(path.read_text(encoding="utf-8").splitlines())
            self.assertLessEqual(lines, 300, path.name)
        self.assertIn("RtTradeUiSync();", PTR.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
