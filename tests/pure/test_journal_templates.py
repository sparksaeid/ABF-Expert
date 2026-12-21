"""Verbatim journal/Alert template registry contract tests (FR-059; R-01/R-02/R-04/R-10)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOG = ROOT / "src" / "core" / "Log.mqh"
SHOT = ROOT / "src" / "shots" / "ScreenshotJournal.mqh"


class JournalTemplatesTest(unittest.TestCase):
    def test_registry_exact_templates_exist(self):
        """FR-059: all verified event templates present verbatim, exact spacing/periods."""
        log = LOG.read_text(encoding="utf-8")
        for fragment in (
            "ABF Expert: closed %d%% on %d position(s).",
            "ABF Expert: closed %d position(s) in profit, %d left open.",
            "ABF Expert: closed %d position(s) in loss, %d left open.",
            "ABF Expert: %d position(s) set risk-free (SL moved to spread-safe breakeven).",
            "ABF Expert: %d position(s) skipped - too close to market/broker stop level, or not owned by this EA.",
            "ABF Expert: %d position(s) skipped (below broker's minimum volume step, or not owned by this EA).",
            "ABF Expert auto close: %s%% x %d level(s) -> %s lots closed (ticket %s)",
            "ABF Expert auto close: stop of ticket ",
            " moved to ",
            " (",
            "ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.",
            "ABF Expert: %d pending order(s) cancelled by the CANCEL button / its keyboard shortcut.",
            "ABF Expert: the order was NOT placed - no order type is selected - press P.BUY, P.SELL or MARKET first, place the lines, then press SET.",
            "ABF Expert: the order was NOT placed - the SL / TP lines are not on the chart - press the mode button (P.BUY / P.SELL / MARKET) again.",
            "ABF Expert: risk guard closed ALL trades - total floating loss ",
        ):
            self.assertIn(fragment, log)
        shot = SHOT.read_text(encoding="utf-8")
        self.assertIn("ABF Expert screenshot saved: ", shot)
        self.assertEqual("ABF Expert: closed 25% on 1 position(s).",
                         "ABF Expert: closed %d%% on %d position(s)." % (25, 1))
        self.assertEqual("ABF Expert: 2 pending order(s) cancelled by the CANCEL button / its keyboard shortcut.",
                         "ABF Expert: %d pending order(s) cancelled by the CANCEL button / its keyboard shortcut." % 2)
        stop_moved = lambda ticket, price, label: (
            f"ABF Expert auto close: stop of ticket {ticket} moved to {price:.2f} ({label})")
        self.assertEqual(stop_moved(1, 3710.18, "break-even"),
                         "ABF Expert auto close: stop of ticket 1 moved to 3710.18 (break-even)")
        partial_closed = lambda pct, levels, lots, ticket: (
            f"ABF Expert auto close: {pct:.0f}% x {levels} level(s) -> {lots:.2f} lots closed (ticket {ticket})")
        self.assertEqual(partial_closed(45, 1, 0.01, 1),
                         "ABF Expert auto close: 45% x 1 level(s) -> 0.01 lots closed (ticket 1)")

    def test_no_divergent_alert_template_and_functions_exist(self):
        """FR-059: functions exist and Alert/journal emitter uses same template text."""
        log = LOG.read_text(encoding="utf-8")
        for fn in ("LogPartialClosed", "LogClosedProfit", "LogClosedLoss", "LogRiskFreeSet",
                   "LogRiskFreeSkipped", "LogPartialSkippedBelowMinimum", "LogTradeClosedTrailReset",
                   "LogCancelledPending", "LogAutoCloseStopMoved", "LogAutoClosePartialClosed",
                   "LogBrokerFailure", "LogNoOrderTypeText", "LogMissingLinesText",
                   "LogEmitAlertAndJournal"):
            self.assertIn(fn, log)
        self.assertIn("Alert(text);\n   Print(text);", log)


if __name__ == "__main__":
    unittest.main()
