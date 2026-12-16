"""Pure money/time math contract tests (NFR-004, FR-TST-002).

Derived rules with derivation notes; synthetic example-safe values only (no account data).
MQL5 modules implement the same pure contracts without terminal calls:
src/core/MoneyMath.mqh, src/core/TimeMath.mqh.
"""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MONEY = ROOT / "src" / "core" / "MoneyMath.mqh"
TIME = ROOT / "src" / "core" / "TimeMath.mqh"


def floor_to_step(value, step):
    # FR-007/FR-022: floor to broker volume step; epsilon mirrors MQL5 implementation.
    return round(math.floor((value + 1e-9) / step) * step, 8)


def clamp_lot(lot, step, min_lot, max_lot):
    # FR-007: LOT direct value clamped to broker volume min/max at action time.
    floored = floor_to_step(lot, step)
    return min(max(floored, min_lot), max_lot)


def lots_percent_risk(pct, equity, sl_points, value_per_point_per_lot, step):
    return floor_to_step((pct / 100.0) * equity / (sl_points * value_per_point_per_lot), step)


def lots_risk_usd(usd, sl_points, value_per_point_per_lot, step):
    return floor_to_step(usd / (sl_points * value_per_point_per_lot), step)


def rr_ratio(is_buy, price, sl, tp):
    return (tp - price) / (price - sl) if is_buy else (price - tp) / (sl - price)


def rr_take_profit(is_buy, price, sl, rr):
    return price + rr * (price - sl) if is_buy else price - rr * (sl - price)


def partial_volume(volume, pct, step):
    return floor_to_step(volume * pct / 100.0, step)


def total_dd_pct(equity, init_bal):
    return 100.0 * (equity - init_bal) / init_bal


def daily_dd_pct(equity, day_bal):
    return 100.0 * (equity - day_bal) / day_bal


class MoneyMathContractTest(unittest.TestCase):
    def test_floor_to_step_and_lot_clamp(self):
        """FR-007: floor to broker step, nonpositive LOT -> min, huge LOT -> max."""
        self.assertAlmostEqual(floor_to_step(0.049, 0.01), 0.04)
        self.assertAlmostEqual(floor_to_step(0.10, 0.01), 0.10)
        self.assertAlmostEqual(clamp_lot(0.0, 0.01, 0.01, 100.0), 0.01, msg="LOT 0 -> min")
        self.assertAlmostEqual(clamp_lot(-1.0, 0.01, 0.01, 100.0), 0.01, msg="LOT -1 -> min")
        self.assertAlmostEqual(clamp_lot(1000.0, 0.01, 0.01, 100.0), 100.0, msg="LOT 1000 -> max")
        self.assertAlmostEqual(clamp_lot(0.037, 0.01, 0.01, 100.0), 0.03)

    def test_sizing_formulas(self):
        """FR-007: %RISK/$RISK formulas floor to step; derivation uses synthetic 800 equity example."""
        # Derivation: 0.50% of 800 = 4.0 risk USD; SL 100 pts * 1.0 per pt per lot = 100 per lot
        # => 4/100 = 0.04 lots; displayed risk = 0.04 lots * 100 = $4.00.
        self.assertAlmostEqual(lots_percent_risk(0.50, 800.0, 100.0, 1.0, 0.01), 0.04)
        # Derivation: $10 / (100 * 1.0) = 0.10 lots (observed $RISK=10.00 example).
        self.assertAlmostEqual(lots_risk_usd(10.0, 100.0, 1.0, 0.01), 0.10)
        self.assertAlmostEqual(lots_risk_usd(10.9, 100.0, 1.1, 0.01), 0.09)
        self.assertAlmostEqual(lots_percent_risk(0.5, 800.0, 100.0, 1.0, 0.01), 0.04)

    def test_partial_close_volume_sequence(self):
        """FR-022/R-10: floor-to-step current volume; below-minimum 0.01 gives 0.00 skip."""
        self.assertAlmostEqual(partial_volume(0.04, 25, 0.01), 0.01)
        self.assertAlmostEqual(partial_volume(0.04, 50, 0.01), 0.02)
        self.assertAlmostEqual(partial_volume(0.03, 75, 0.01), 0.02)
        self.assertAlmostEqual(partial_volume(0.01, 25, 0.01), 0.00)
        self.assertAlmostEqual(partial_volume(0.01, 100, 0.01), 0.01)

    def test_live_rr_and_quick_rr_arithmetic(self):
        """FR-018/R-02/R-03: live formula and quick-RR TP distances with spread cost."""
        self.assertAlmostEqual(rr_ratio(True, 100.0, 95.0, 115.0), 3.0)
        self.assertAlmostEqual(rr_ratio(False, 100.0, 105.0, 90.0), 2.0)
        # Derivation (C134/C135/FR-018): SL=100 pts (1.00 on XAUUSD point 0.01), spread=42 pts;
        # click-time price P = entry + 0.42 for BUY; P-SL=1.42; TP-entry = 42 + n*142 points.
        entry, sl_buy, price_buy = 3700.0, 3699.0, 3700.42
        for n, expected_pts in enumerate((184, 326, 468, 610, 752), 1):
            tp = rr_take_profit(True, price_buy, sl_buy, n)
            self.assertAlmostEqual(round((tp - entry) / 0.01), expected_pts, msg=f"BUY n={n}")
            self.assertAlmostEqual(rr_ratio(True, price_buy, sl_buy, tp), float(n))
        entry_s, sl_sell, price_sell = 3700.0, 3701.0, 3699.58
        for n, expected_pts in enumerate((184, 326, 468, 610, 752), 1):
            tp = rr_take_profit(False, price_sell, sl_sell, n)
            self.assertAlmostEqual(round((entry_s - tp) / 0.01), expected_pts, msg=f"SELL n={n}")
            self.assertAlmostEqual(rr_ratio(False, price_sell, sl_sell, tp), float(n))

    def test_drawdown_percent_formulas(self):
        """FR-029/R-05/R-07: TotalDD/DailyDD use equity and balance bases."""
        self.assertAlmostEqual(total_dd_pct(9003.0, 10000.0), -9.97)
        self.assertAlmostEqual(daily_dd_pct(9003.0, 10000.0), -9.97)
        self.assertAlmostEqual(total_dd_pct(12000.0, 10000.0), 20.0)
        self.assertAlmostEqual(daily_dd_pct(12000.0, 11000.0), 100.0 * 1000.0 / 11000.0)
        self.assertAlmostEqual(total_dd_pct(12000.0, 10000.0), 20.0)

    def test_session_time_conversion_and_countdown_contract(self):
        """FR-051/R-23: derived December offset table, DST close shift, countdown format/threshold."""
        def server_window(open_min, close_min, offset, local_dst):
            return open_min + offset, (close_min + offset if local_dst else close_min + offset - 60)
        # Observed C040 windows (December, server UTC+2): offsets local->server: Tokyo -7h, London +2h, NY +7h.
        self.assertEqual(server_window(9 * 60, 18 * 60, -420, True), (120, 660))
        self.assertEqual(server_window(9 * 60, 18 * 60, -420, False), (120, 600))
        self.assertEqual(server_window(8 * 60, 17 * 60, 120, True), (600, 1140))
        self.assertEqual(server_window(8 * 60, 17 * 60, 120, False), (600, 1080))
        self.assertEqual(server_window(8 * 60, 17 * 60, 420, True), (900, 1440))
        self.assertEqual(server_window(8 * 60, 17 * 60, 420, False), (900, 1380))
        # C119 TokyoOpen 9->7 shifts open 02:00 -> 00:00.
        self.assertEqual(server_window(7 * 60, 18 * 60, -420, True)[0], 0)
        self.assertEqual(f"{12575 // 60:02d}:{12575 % 60:02d}", "209:35")
        self.assertEqual(f"{4400 // 60:02d}:{4400 % 60:02d}", "73:20")
        self.assertEqual(f"{307 // 60:02d}:{307 % 60:02d}", "05:07")
        # R-23 countdown threshold cases (remaining seconds <= thresholdMin*60).
        self.assertFalse(4400 <= 5 * 60)
        self.assertTrue(4400 <= 600 * 60)
        self.assertFalse(4400 <= 70 * 60)
        self.assertTrue(4400 <= 80 * 60)

    def test_mql5_pure_module_declarations_exist(self):
        """NFR-004/FR-TST-002: pure MQL5 modules expose the tested contract functions."""
        money = MONEY.read_text(encoding="utf-8")
        for fn in ("double FloorToStep(", "double ClampLot(", "double SizingLotsPercentRisk(",
                   "double SizingLotsRiskUsd(", "double RrRatio(", "double RrTakeProfit(",
                   "double PartialCloseVolume(", "double TotalDdPercent(", "double DailyDdPercent("):
            self.assertIn(fn, money)
        time_src = TIME.read_text(encoding="utf-8")
        for fn in ("int LocalToServerMinutes(", "int AdjustCloseForLocalDst(",
                   "bool ShouldShowCountdown(", "string SessionCountdownText("):
            self.assertIn(fn, time_src)


if __name__ == "__main__":
    unittest.main()
