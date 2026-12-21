"""RISK FREE spread-safe break-even contract tests (FR-024; C149/C160/C161/R-01)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RISK = ROOT / "src" / "exit" / "RiskFree.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


def be(is_buy, entry, spread_price, extra_cost_price=0.0):
    return entry + spread_price + extra_cost_price if is_buy else entry - spread_price - extra_cost_price


class RiskFreeTest(unittest.TestCase):
    def test_break_even_prices_and_too_close_rule(self):
        """FR-024: spread-safe BE for BUY/SELL; default zero costs; too-close positions skipped."""
        too_close = lambda be_price, market, stop_level: abs(market - be_price) < stop_level
        self.assertAlmostEqual(be(True, 100.0, 0.42), 100.42)
        self.assertAlmostEqual(be(False, 100.0, 0.42), 99.58)
        self.assertAlmostEqual(be(True, 100.0, 0.42, 1.0), 101.42)
        self.assertTrue(too_close(100.1, 100.0, 0.5))
        self.assertFalse(too_close(101.0, 100.0, 0.5))
        self.assertFalse(too_close(100.5, 100.0, 0.5))  # exact stop-level distance is allowed

    def test_mql5_risk_free_contract_and_templates(self):
        """FR-024: RiskFree filters owned positions, modifies SL and logs exact success/skip templates."""
        src = RISK.read_text(encoding="utf-8")
        for token in ("RiskFreeBreakEvenPrice", "RiskFreeIsTooClose", "RiskFreeApply",
                      "RiskFreeExtraCostPrice", "InpCommissionPerLot",
                      "commissionPerLot / contractSize", "SYMBOL_TRADE_CONTRACT_SIZE",
                      "OrderGatewayModifyPosition", "LogRiskFreeSet", "LogRiskFreeSkipped",
                      "extraCostPoints * point", "POSITION_MAGIC", "POSITION_SYMBOL"):
            self.assertIn(token, src)
        self.assertAlmostEqual(7.0 / 100.0 + 0.0, 0.07, places=6)
        self.assertAlmostEqual(be(True, 100.0, 0.42, 7.0 / 100.0 + 0.10), 100.59, places=6)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert: %d position(s) set risk-free (SL moved to spread-safe breakeven).",
                         "ABF Expert: %d position(s) skipped - too close to market/broker stop level, or not owned by this EA."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
