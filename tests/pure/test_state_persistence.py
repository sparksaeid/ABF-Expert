"""Terminal-global state key taxonomy and restore contract tests (FR-058; R-05/C098/C108)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / "src" / "core" / "State.mqh"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"
OBJ = ROOT / "src" / "objects" / "ObjectVisibility.mqh"


def panel_key(symbol, account, suffix):
    return f"ABF_{symbol}_{account}_{suffix}"


def account_init_key(account, magic):
    return f"ABF_ACC_{account}_{magic}_initbal"


def account_day_key(account, suffix):
    return f"ABF_{account}_{suffix}"


class StatePersistenceTest(unittest.TestCase):
    def test_known_suffix_taxonomy_and_key_shapes(self):
        """FR-058: ABF_<symbol>_<account>_<state>, account keys/DAYBAL/DAYKEY/initbal, no chart id."""
        suffixes = ["panelvis", "panelx", "panely", "sect0", "sect1", "sect2", "sect3",
                    "sizemode", "size_lot", "size_pct", "size_usd", "sl", "tp", "qr",
                    "trailon", "trail", "ptrailon", "ptrail", "autoclose", "apon", "acpct",
                    "plon", "plpct", "riskguard", "riskpct", "ddd", "ddm", "ddlock", "plock",
                    "tfl0", "tfl1", "tfl2", "tfl3", "tfl4"]
        self.assertEqual(len(suffixes), 34)
        self.assertEqual(panel_key("XAUUSD_l", 12345678, suffixes[0]), "ABF_XAUUSD_l_12345678_panelvis")
        self.assertEqual(account_init_key(12345678, 990012), "ABF_ACC_12345678_990012_initbal")
        self.assertNotEqual(account_init_key(12345678, 990012), account_init_key(12345678, 990011))
        self.assertEqual(account_day_key(12345678, "DAYBAL"), "ABF_12345678_DAYBAL")
        self.assertEqual(panel_key("XAUUSD_l", 12345678, "appct"), "ABF_XAUUSD_l_12345678_appct")
        self.assertNotEqual(panel_key("XAUUSD_l", 12345678, "appct"),
                            panel_key("XAUUSD_l", 12345678, "acpct"))
        self.assertEqual(panel_key("XAUUSD_l", 12345678, "panelzoom"),
                         "ABF_XAUUSD_l_12345678_panelzoom")
        src = STATE.read_text(encoding="utf-8")
        for token in ("StatePanelKey", "StateAccountKey", "StateAccountInitBalanceKey",
                      "StateKnownSuffixCount", "return 34;", "StateSuffixIsKnown",
                      "StateGetDouble", "StateSetDouble", "StateGetLong", "StateSetBool",
                      "GlobalVariableCheck", "GlobalVariableSet",
                      'return "ABF_" + symbol + "_" + IntegerToString(account) + "_" + suffix;',
                      'return "ABF_ACC_" + IntegerToString(account) + "_" + IntegerToString(magic) + "_initbal";'):
            self.assertIn(token, src)
        for suffix in suffixes:
            self.assertIn('"' + suffix + '"', src)
        self.assertNotIn("chart_id", src)
        self.assertIn("ObjectVisibilityResetsOnRestart", OBJ.read_text(encoding="utf-8"))
        frame = FRAME.read_text(encoding="utf-8")
        self.assertIn('StatePanelKey(symbol, account, "panelzoom")', frame)
        self.assertNotIn('"ABF_PANELSCALE"', frame)


if __name__ == "__main__":
    unittest.main()
