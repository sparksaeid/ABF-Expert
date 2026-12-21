"""Order failure/retcode template contract tests (FR-015, FR-017, NFR-003; R-01/R-02)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOG = ROOT / "src" / "core" / "Log.mqh"
GATEWAY = ROOT / "src" / "entry" / "OrderGateway.mqh"

T_INVALID = ("ABF Expert: the order was NOT placed - the broker answered: invalid stops (code 10016) - "
             "the entry / SL / TP is too close to the market price. This broker needs at least 10 points.")
T_NO_CONN = "ABF Expert: the order was NOT placed - the broker answered: no connection (code 10031)"
T_CLOSED = ("ABF Expert: the order was NOT placed - the broker answered: market closed (code 10018) - "
            "the market is closed for this symbol.")
T_NO_TYPE = ("ABF Expert: the order was NOT placed - no order type is selected - press P.BUY, P.SELL or "
             "MARKET first, place the lines, then press SET.")
T_NO_LINES = ("ABF Expert: the order was NOT placed - the SL / TP lines are not on the chart - press the "
              "mode button (P.BUY / P.SELL / MARKET) again.")


class RetcodeTemplatesTest(unittest.TestCase):
    def test_observed_templates_exact(self):
        """FR-015, FR-017: exact 10016/10018/10031 and validation templates with placeholders."""
        for text in (T_INVALID, T_NO_CONN, T_CLOSED, T_NO_TYPE, T_NO_LINES):
            self.assertIn("ABF Expert: the order was NOT placed - ", text)
        self.assertIn("This broker needs at least 10 points.", T_INVALID)
        log = LOG.read_text(encoding="utf-8")
        for fragment in (
            "invalid stops (code 10016) - the entry / SL / TP is too close to the market price. This broker needs at least ",
            "market closed (code 10018) - the market is closed for this symbol.",
            "no connection (code 10031)",
            "no order type is selected - press P.BUY, P.SELL or MARKET first, place the lines, then press SET.",
            "the SL / TP lines are not on the chart - press the mode button (P.BUY / P.SELL / MARKET) again.",
            'IntegerToString(minPoints) + " points."',
        ):
            self.assertIn(fragment, log)

    def test_unknown_retcode_fallback_and_no_silent_retry(self):
        """FR-015, FR-017, NFR-003: unknown code uses broker-text fallback; failure emits Alert+journal, no retry."""
        gw = GATEWAY.read_text(encoding="utf-8")
        for token in ("OrderGatewayFailureMessage", "OrderGatewayBrokerText", "LogBrokerFailure",
                      "OrderGatewayEmitFailure", "LogEmitAlertAndJournal", "OrderGatewayValidateRequest",
                      "TRADE_ACTION_DEAL", "TRADE_ACTION_PENDING", "req.magic = (ulong)magic"):
            self.assertIn(token, gw)
        log = LOG.read_text(encoding="utf-8")
        self.assertIn('return "ABF Expert: the order was NOT placed - the broker answered: " + brokerText', log)
        self.assertIn("Alert(text);", log)
        self.assertIn("Print(text);", log)
        self.assertEqual(gw.count("OrderSend(req, res)"), 4)  # send + scalp send + modify + cancel remove; no retry loop


if __name__ == "__main__":
    unittest.main()
