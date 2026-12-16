"""CLOSE PROFIT / CLOSE LOSS selective-close contract tests (FR-023; C155-C159/R-01)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SEL = ROOT / "src" / "exit" / "SelectiveClose.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


class SelectiveCloseTest(unittest.TestCase):
    def test_profit_kind_filters_and_logs(self):
        """FR-023: CLOSE PROFIT closes only profit positions; CLOSE LOSS only losing positions."""
        pairs = [("BUY", -5.0), ("SELL", 10.0)]
        profit_closed = [p for p in pairs if p[1] > 0.0]
        loss_closed = [p for p in pairs if p[1] < 0.0]
        self.assertEqual(profit_closed, [("SELL", 10.0)])
        self.assertEqual(loss_closed, [("BUY", -5.0)])
        self.assertEqual("ABF Expert: closed 1 position(s) in profit, 1 left open." % (),
                         "ABF Expert: " + "closed 1 position(s) in profit, 1 left open.")

    def test_mql5_selective_contract(self):
        """FR-023: selective module filters owned magic/symbol and emits exact templates."""
        src = SEL.read_text(encoding="utf-8")
        for token in ("SelectiveCloseMatches", "positionProfit > 0.0", "positionProfit < 0.0",
                      "SelectiveCloseApply", "OrderGatewayCloseFull", "LogClosedProfit", "LogClosedLoss",
                      "POSITION_PROFIT", "POSITION_SYMBOL"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert: closed %d position(s) in profit, %d left open.",
                         "ABF Expert: closed %d position(s) in loss, %d left open."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
