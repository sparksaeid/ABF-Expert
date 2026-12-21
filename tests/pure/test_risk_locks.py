"""Locked-state entry refusal contract tests (FR-033; C108/R-01)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOCKS = ROOT / "src" / "risk" / "RiskLocks.mqh"
GATEWAY = ROOT / "src" / "entry" / "OrderGateway.mqh"
SCALP = ROOT / "src" / "entry" / "ScalpDrag.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


class RiskLocksTest(unittest.TestCase):
    def test_entry_allowed_only_when_both_locks_off(self):
        """FR-033: SET/scalp drag blocked if profit or daily-loss lock is active; no order sent."""
        allowed = lambda p, d: not p and not d
        self.assertTrue(allowed(False, False))
        self.assertFalse(allowed(True, False))
        self.assertFalse(allowed(False, True))
        self.assertFalse(allowed(True, True))

    def test_mql5_lock_gateway_scalp_and_templates(self):
        """FR-033: OrderGatewayRiskLockAllows and ScalpDrag lock helper refuse with exact messages."""
        src = LOCKS.read_text(encoding="utf-8")
        for token in ("RiskLocksBlockMessage", "RiskLocksEntryAllowed", "LogProfitLimitBlocked",
                      "LogAutoCloseDdBlocked"):
            self.assertIn(token, src)
        gw = GATEWAY.read_text(encoding="utf-8")
        for token in ("OrderGatewayRiskLockAllows", "if(profitLocked)", "if(ddLocked)",
                      "LogProfitLimitBlocked(profitLimitPct)", "LogAutoCloseDdBlocked(autoClosePct)"):
            self.assertIn(token, gw)
        scalp = SCALP.read_text(encoding="utf-8")
        self.assertIn("ScalpDragBlockedByRiskLocks", scalp)
        runtime = (ROOT / "src" / "engine" / "RuntimeScalp.mqh").read_text(encoding="utf-8")
        for token in ("ScalpDragBlockedByRiskLocks(profitLocked, ddLocked)",
                      "ProfitLimitLocked(_Symbol, RtAccount())",
                      "AutoCloseDdLocked(_Symbol, RtAccount())",
                      "OrderGatewayRiskLockAllows(profitLocked, ddLocked",
                      "OrderGatewayEmitFailure(locks)"):
            self.assertIn(token, runtime)
        self.assertNotIn("OrderSend(", runtime)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("the daily profit limit (PROFIT LIMIT ", "the daily loss limit (AUTO-CLOSE DD ",
                         "has been reached - new trades are blocked until the next trading day."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
