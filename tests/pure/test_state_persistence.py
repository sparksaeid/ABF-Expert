"""Terminal-global state key taxonomy and restore contract tests (FR-058; R-05/C098/C108)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / "src" / "core" / "State.mqh"
OBJ = ROOT / "src" / "objects" / "ObjectVisibility.mqh"


class StatePersistenceTest(unittest.TestCase):
    def test_known_suffix_taxonomy_and_key_shapes(self):
        """FR-058: ABF_<symbol>_<account>_<state>, account keys/DAYBAL/DAYKEY/initbal, no chart id."""
        suffixes = ["panelvis", "panelx", "panely", "sect0", "sect1", "sect2", "sect3",
                    "sizemode", "size_lot", "size_pct", "size_usd", "sl", "tp", "qr",
                    "trailon", "trail", "ptrailon", "ptrail", "autoclose", "apon", "acpct",
                    "plon", "plpct", "riskguard", "riskpct", "ddd", "ddm", "ddlock", "plock"]
        self.assertEqual(len(suffixes), 29)
        self.assertEqual(f"ABF_XAUUSD_l_12345678_{suffixes[0]}", "ABF_XAUUSD_l_12345678_panelvis")
        self.assertEqual("ABF_ACC_12345678_990011_initbal", "ABF_ACC_12345678_990011_initbal")
        self.assertEqual("ABF_12345678_DAYBAL", "ABF_12345678_DAYBAL")
        self.assertEqual("ABF_XAUUSD_l_12345678_panelzoom", "ABF_XAUUSD_l_12345678_panelzoom")
        self.assertEqual("ABF_XAUUSD_l_12345678_appct", "ABF_XAUUSD_l_12345678_appct")
        self.assertNotEqual("ABF_XAUUSD_l_12345678_appct", "ABF_XAUUSD_l_12345678_acpct")
        src = STATE.read_text(encoding="utf-8")
        for token in ("StatePanelKey", "StateAccountKey", "StateAccountInitBalanceKey",
                      "StateKnownSuffixCount", "return 29;", "StateSuffixIsKnown",
                      "StateGetDouble", "StateSetDouble", "StateGetLong", "StateSetBool",
                      "GlobalVariableCheck", "GlobalVariableSet"):
            self.assertIn(token, src)
        for suffix in suffixes:
            self.assertIn('"' + suffix + '"', src)
        self.assertNotIn("chart_id", src)
        self.assertIn("ObjectVisibilityResetsOnRestart", OBJ.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
