"""Daily/Max DD limit persistence without enforcement tests (FR-034; C174-C183/R-05/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LIMITS = ROOT / "src" / "risk" / "DdLimits.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class DdLimitsTest(unittest.TestCase):
    def test_defaults_persistence_keys_and_no_enforcement(self):
        """FR-034: defaults 5.0/12.0; persisted ddd/ddm per symbol+magic; no block/close/alert enforcement."""
        src = LIMITS.read_text(encoding="utf-8")
        for token in ("DdLimitsLoadDaily", "DdLimitsLoadMax", "DdLimitsSaveDaily", "DdLimitsSaveMax",
                      'StatePanelKey(symbol, account, "ddd")', 'StatePanelKey(symbol, account, "ddm")',
                      "InpDailyDDLimit", "InpMaxDDLimit", "DdLimitsActionValue",
                      "DdLimitsEnforcesEntryBlock", "return false;"):
            self.assertIn(token, src)
        for forbidden in ("OrderGateway", "LogClosed", "LogEmitAlert", "Alert(", "OrderSend"):
            self.assertNotIn(forbidden, src)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn("input double InpDailyDDLimit = 5.0;", inputs)
        self.assertIn("input double InpMaxDDLimit = 12.0;", inputs)

    def test_raw_edit_and_action_value(self):
        """FR-034: raw edit displayed verbatim; numeric/fallback values parsed."""
        src = LIMITS.read_text(encoding="utf-8")
        for token in ("DdLimitsRawTextDisplay", "return SizingRawTextDisplay(rawText);",
                      "SizingIsNumericText(rawText)", "StringToDouble(rawText)"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
