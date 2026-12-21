"""Entry setup prices, draggable lines/live R:R, MARKET/DIR contract tests (FR-012/013/014)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LINE = ROOT / "src" / "entry" / "LineSetup.mqh"
MODES = ROOT / "src" / "entry" / "EntryModes.mqh"


def pending(is_buy, live, sl_points, tp_points, point, offset_points=0.0):
    sl_dist, tp_dist, offset = sl_points * point, tp_points * point, offset_points * point
    if is_buy:
        entry = live + sl_dist + offset
        return entry, entry - sl_dist, entry + tp_dist
    entry = live - sl_dist - offset
    return entry, entry + sl_dist, entry - tp_dist


def rr(is_buy, price, sl, tp):
    return (tp - price) / (price - sl) if is_buy else (price - tp) / (sl - price)


class LineSetupTest(unittest.TestCase):
    def test_pending_prices_and_toggle_removal(self):
        """FR-012: C134 BUY STOP prices (entry above live ask); SELL STOP below live bid; C138 removal."""
        entry, sl, tp = pending(True, 3730.77, 100, 1000, 0.01)
        self.assertAlmostEqual(entry, 3731.77)
        self.assertAlmostEqual(sl, 3730.77)
        self.assertAlmostEqual(tp, 3741.77)
        sell_entry, sell_sl, sell_tp = pending(False, 3730.77, 100, 1000, 0.01)
        self.assertAlmostEqual(sell_entry, 3729.77)
        self.assertAlmostEqual(sell_sl, 3730.77)
        self.assertAlmostEqual(sell_tp, 3719.77)
        src = LINE.read_text(encoding="utf-8")
        for token in ("LineSetupPending", "LineSetupTogglePending", "LineSetupClear",
                      "livePrice + slDist + offset", "livePrice - slDist - offset",
                      "setup.entry - slDist", "setup.entry + slDist",
                      "setup.entry + tpDist", "setup.entry - tpDist",
                      "LineSetupClear(setup)"):
            self.assertIn(token, src)

    def test_sl_drag_recomputes_live_rr_without_touching_box(self):
        """FR-013: C135 SL 3730.77->3729.33 gives RR 7.73->3.61; SL edit box unchanged."""
        price, tp = 3732.03, 3741.77
        self.assertAlmostEqual(round(rr(True, price, 3730.77, tp), 2), 7.73)
        self.assertAlmostEqual(round(rr(True, price, 3729.33, tp), 2), 3.61)
        src = LINE.read_text(encoding="utf-8")
        for token in ("LineSetupMoveSL", "LineSetupLiveRr", "RrRatio(setup.isBuy",
                      "LineSetupRrLabel", 'StringFormat("R:R %.2f"',
                      "InpRRBasis == 0", "LineSetupRrBasisValue",
                      "MathAbs(setup.tp - setup.entry) / risk"):
            self.assertIn(token, src)
        self.assertNotIn("InpDefaultSL", src)
        self.assertAlmostEqual(abs(3696.98 - 3686.98) / abs(3686.98 - 3685.98), 10.0)
        self.assertAlmostEqual(abs(3701.46 - 3691.46) / abs(3691.46 - 3690.46), 10.0)

    def test_market_mode_and_dir_toggle(self):
        """FR-014: MARKET SL/TP around live price, no entry line; DIR toggles BUY/SELL."""
        src = LINE.read_text(encoding="utf-8")
        for token in ("LineSetupMarket", "setup.hasEntryLine = false", "livePrice - slDist",
                      "livePrice + tpDist", "ABF_ENTRY_MARKET"):
            self.assertIn(token, src)
        modes = MODES.read_text(encoding="utf-8")
        for token in ("EntryDirToggle", "buyDir = !buyDir", 'return buyDir ? "BUY" : "SELL";',
                      "EntryMarketToggle", "ABF_ENTRY_MARKET"):
            self.assertIn(token, modes)
        state = (ROOT / "src" / "engine" / "RuntimeState.mqh").read_text(encoding="utf-8")
        self.assertIn("bool g_rtMarketBuy = false;", state)
        panel = (ROOT / "src" / "panel" / "PanelLayout.mqh").read_text(encoding="utf-8")
        self.assertIn('"PPUI_BTN_DIR", 103, 0, 228, 169, 68, 22, "SELL"', panel)


if __name__ == "__main__":
    unittest.main()
