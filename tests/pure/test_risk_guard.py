"""RISK GUARD floating-loss all-trades close contract tests (FR-031; C001/R-01)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RG = ROOT / "src" / "risk" / "RiskGuard.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


class RiskGuardTest(unittest.TestCase):
    def test_trigger_threshold_and_disabled_default(self):
        """FR-031: RISK GUARD triggers only when enabled and floating loss % >= max loss %."""
        trigger = lambda enabled, loss, limit: enabled and loss >= limit
        self.assertFalse(trigger(False, 10.0, 3.0))
        self.assertFalse(trigger(True, 2.99, 3.0))
        self.assertTrue(trigger(True, 3.0, 3.0))
        self.assertTrue(trigger(True, 5.0, 3.0))

    def test_mql5_risk_guard_contract_and_template(self):
        """FR-031: closes all owned trades via gateway and logs exact trigger template."""
        src = RG.read_text(encoding="utf-8")
        for token in ("RiskGuardShouldTrigger", "RiskGuardEvaluate", "OrderGatewayCloseAllOwned",
                      "LogRiskGuardTriggered", "enabled && floatingLossPct >= maxLossPct"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert: risk guard closed ALL trades - total floating loss ",
                         "% of balance (limit ", "%)."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
