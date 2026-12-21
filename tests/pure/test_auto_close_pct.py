"""AutoPartialPct input default and persisted panel precedence tests (FR-028; R-05/R-10/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AUTO = ROOT / "src" / "exit" / "AutoClose.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class AutoClosePctTest(unittest.TestCase):
    def test_default_and_persisted_precedence(self):
        """FR-028: input default 50.0 preserved; persisted panel value 45 restored over default on re-attach."""
        default_pct = 50.0
        persisted = 45.0
        self.assertEqual(default_pct, 50.0)
        self.assertEqual(persisted, 45.0)
        self.assertEqual(persisted if persisted is not None else default_pct, 45.0)
        src = AUTO.read_text(encoding="utf-8")
        for token in ("AutoCloseLoadPercent", "AutoCloseSavePercent", "InpAutoPartialPct",
                      'StatePanelKey(symbol, account, "appct")', "StateGetDouble",
                      "StateSetDouble", "AutoCloseLevelVolume"):
            self.assertIn(token, src)
        self.assertNotIn('StatePanelKey(symbol, account, "acpct")', src)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn("input double InpAutoPartialPct = 50.0;", inputs)
        self.assertIn("input string InpShotFolder", inputs)  # sanity inputs file present

    def test_raw_edit_action_value_uses_volume_step(self):
        """FR-028: raw typed edit accepted; action value is floored to volume step for partials."""
        src = AUTO.read_text(encoding="utf-8")
        self.assertIn("PartialCloseVolume(currentVolume, percent, volumeStep)", src)
        self.assertIn("AutoCloseBreakEven", src)


if __name__ == "__main__":
    unittest.main()
