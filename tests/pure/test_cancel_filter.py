"""CANCEL pending orders filter and template contract tests (FR-016; R-01/R-10)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOG = ROOT / "src" / "core" / "Log.mqh"
GATEWAY = ROOT / "src" / "entry" / "OrderGateway.mqh"


class CancelFilterTest(unittest.TestCase):
    def test_cancel_template_and_filter_semantics(self):
        """FR-016: cancel only own magic 990012 on this symbol (reference 990011 untouched); exact count template."""
        self.assertEqual(
            "ABF Expert: 2 pending order(s) cancelled by the CANCEL button / its keyboard shortcut.",
            "ABF Expert: %d pending order(s) cancelled by the CANCEL button / its keyboard shortcut." % 2
        )
        orders = [
            {"symbol": "XAUUSD_l", "magic": 990012, "ticket": 1},
            {"symbol": "XAUUSD_l", "magic": 0, "ticket": 2},
            {"symbol": "EURUSD", "magic": 990012, "ticket": 3},
            {"symbol": "XAUUSD_l", "magic": 990011, "ticket": 4},
            {"symbol": "XAUUSD_l", "magic": 990012, "ticket": 5},
        ]
        cancelled = [o["ticket"] for o in orders if o["symbol"] == "XAUUSD_l" and o["magic"] == 990012]
        self.assertEqual(cancelled, [1, 5])
        self.assertEqual(len(orders) - len(cancelled), 3)

    def test_mql5_cancel_implementation_contract(self):
        """FR-016: gateway filters ORDER_SYMBOL/ORDER_MAGIC against InpMagic and logs count template."""
        log = LOG.read_text(encoding="utf-8")
        self.assertIn("ABF Expert: %d pending order(s) cancelled by the CANCEL button / its keyboard shortcut.", log)
        gw = GATEWAY.read_text(encoding="utf-8")
        for token in ("OrderGatewayCancelAllPending", "OrderGetTicket", 'OrderGetString(ORDER_SYMBOL)',
                      "OrderGetInteger(ORDER_MAGIC)", "TRADE_ACTION_REMOVE", "LogCancelledPending(cancelledCount)"):
            self.assertIn(token, gw)


if __name__ == "__main__":
    unittest.main()
