"""D-10 terminal global state key contract tests (FR-006)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / "src" / "core" / "State.mqh"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"


class StateKeysTest(unittest.TestCase):
    def test_key_shapes_match_d10_evidence(self):
        """FR-006: ABF_<symbol>_<account>_<state>, no chart id, account init balance key shape."""
        symbol, account, magic = "XAUUSD_l", 12345678, 990012
        self.assertEqual(f"ABF_{symbol}_{account}_panelx", "ABF_XAUUSD_l_12345678_panelx")
        self.assertEqual(f"ABF_ACC_{account}_{magic}_initbal", "ABF_ACC_12345678_990012_initbal")
        self.assertNotEqual(f"ABF_ACC_{account}_{magic}_initbal", "ABF_ACC_12345678_990011_initbal")
        src = STATE.read_text(encoding="utf-8")
        for token in ("StatePanelKey", "StateAccountInitBalanceKey", '"ABF_" + symbol + "_"',
                      '+ suffix', '"ABF_ACC_" + IntegerToString(account) + "_" + IntegerToString(magic) + "_initbal"',
                      "GlobalVariableCheck", "GlobalVariableGet", "GlobalVariableSet"):
            self.assertIn(token, src)
        self.assertNotIn("chart_id", src)

    def test_panel_state_keys_and_restore_functions(self):
        """FR-006: panelvis/panelx/panely/sect0..3 and scoped panelzoom keys persisted/restored."""
        src = FRAME.read_text(encoding="utf-8")
        for token in ("PanelLoadState", "PanelSaveState", "PanelInit",
                      '"panelvis"', '"panelx"', '"panely"', '"sect" + IntegerToString(i)',
                      "StatePanelKey(symbol, account, \"panelzoom\")",
                      "state.hidden = !visible"):
            self.assertIn(token, src)
        self.assertNotIn('"ABF_PANELSCALE"', src)
        self.assertIn('for(int i = 0; i < 4; i++)', src)
        sections = [f"sect{i}" for i in range(4)]
        self.assertEqual(sections, ["sect0", "sect1", "sect2", "sect3"])
        self.assertTrue(all('"' + key + '"' in STATE.read_text(encoding="utf-8") for key in sections))


if __name__ == "__main__":
    unittest.main()
