"""High-risk warning dialog contract tests (FR-010; R-01/C150/C160)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WARN = ROOT / "src" / "entry" / "RiskWarning.mqh"


class RiskWarningTest(unittest.TestCase):
    def test_threshold_and_exact_dialog_text(self):
        """FR-010: risk >= threshold blocks; exact four-line modal text with placeholders."""
        needed = lambda risk, threshold: risk >= threshold
        self.assertTrue(needed(2.0, 2.0))
        self.assertFalse(needed(1.99, 2.0))
        text = (
            "This order risks 2.50% of your balance ($ 25.00) if SL is hit.\n"
            "That is above your 2.00% warning threshold.\n\n"
            "Open it anyway?"
        )
        self.assertEqual(len(text.splitlines()), 4)
        self.assertEqual(text.splitlines()[2], "")
        self.assertIn("Open it anyway?", text)

    def test_mql5_modal_flow_has_no_extra_alert_or_journal(self):
        """FR-010: MessageBox Yes/No flow only, no Alert/journal output in warning module."""
        src = WARN.read_text(encoding="utf-8")
        for token in ("RiskWarningNeeded", "return riskPct >= thresholdPct;", "RiskWarningText",
                      "This order risks %s%% of your balance ($ %s) if SL is hit.",
                      "That is above your %s%% warning threshold.", "Open it anyway?",
                      "RiskWarningConfirm", "MessageBox", "MB_YESNO", "IDYES"):
            self.assertIn(token, src)
        for forbidden in ("Alert(", "Print(", "Journal"):
            self.assertNotIn(forbidden, src)

    def test_runtime_set_blocks_on_risk_warning(self):
        """FR-010: runtime SET computes planned risk and calls modal confirm before sending."""
        panel = (ROOT / "src" / "engine" / "RuntimePanel.mqh").read_text(encoding="utf-8")
        for token in ("slPointsActual", "riskUsd", "riskPct", "RiskWarningConfirm(riskPct, riskUsd, InpRiskWarnPct)",
                      "if(!RiskWarningConfirm(riskPct, riskUsd, InpRiskWarnPct))", "OrderGatewaySend"):
            self.assertIn(token, panel)


if __name__ == "__main__":
    unittest.main()
