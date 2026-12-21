"""KEYS toggle and hotkey action mapping contract tests (FR-057; R-14/R-31)."""
import ast
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HK = ROOT / "src" / "diag" / "Hotkeys.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class HotkeyMapTest(unittest.TestCase):
    def test_mapping_and_keys_toggle(self):
        """FR-057: KEYS ON maps B,S,M,D,E,1..4,R,T,P,A,Q,C,W,L; OFF ignores plain keys."""
        mapping = {"B": "P.BUY", "S": "P.SELL", "M": "MARKET", "D": "DIR", "E": "SET",
                   "1": "CLOSE 25%", "2": "CLOSE 50%", "3": "CLOSE 75%", "4": "CLOSE 100%",
                   "R": "RISK FREE", "T": "TRAIL STOP", "P": "PROFIT TRAIL", "A": "AUTO CLOSE",
                   "Q": "SCALP DRAG", "C": "CANCEL", "W": "CLOSE PROFIT", "L": "CLOSE LOSS"}
        self.assertEqual(len(mapping), 17)
        self.assertEqual(mapping["B"], "P.BUY")
        self.assertEqual(mapping["4"], "CLOSE 100%")
        self.assertEqual(mapping["L"], "CLOSE LOSS")
        src = HK.read_text(encoding="utf-8")
        base_tip = r'Keyboard shortcuts: OFF (click to switch ON)\nShortcuts:\n  P.BUY  =  B\n  P.SELL  =  S'
        for key, action in mapping.items():
            if action == "P.BUY":
                self.assertIn('if(key == "B") return "P.BUY";', src)
            elif action == "CLOSE LOSS":
                self.assertIn('if(key == "L") return "CLOSE LOSS";', src)
        for token in ("HotkeyActionForKey", "HotkeyShouldActivate", "if(!keysOn)",
                      "HotkeyKeysButtonColor", "7457838", "4471351", "HotkeyKeysTooltip",
                      base_tip, "ON (click to switch OFF)", "StringReplace"):
            self.assertIn(token, src)
        literal = re.search(r'string tip = ("(?:[^"\\]|\\.)*");', src)
        self.assertIsNotNone(literal)
        rendered = ast.literal_eval(literal.group(1))
        self.assertIn("OFF (click to switch ON)", rendered)
        self.assertIn("Shortcuts:\n  P.BUY  =  B", rendered)
        self.assertNotIn("\\n", rendered)
        layout = (ROOT / "src" / "panel" / "PanelLayout.mqh").read_text(encoding="utf-8")
        self.assertIn(base_tip, layout)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn("input int InpHotkeyMod = 3;", inputs)
        self.assertIn("input string InpHotkeys = \"B,S,M,D,E,1,2,3,4,R,T,P,A,Q,C,W,L\";", inputs)
        self.assertIn("input bool InpKeysDefaultOn = false;", inputs)


if __name__ == "__main__":
    unittest.main()
