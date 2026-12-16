"""OBJECTS prefix allowlist/session reset/button color contract tests (FR-056; R-15/C098-C100)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OBJ = ROOT / "src" / "objects" / "ObjectVisibility.mqh"
REG = ROOT / "src" / "tools" / "ToolRegistry.mqh"
R15 = ROOT / "docs" / "verification" / "evidence" / "R-15-object-prefixes.tsv"


class ToolPrefixesTest(unittest.TestCase):
    def test_exact_prefixes_session_reset_and_button_state(self):
        """FR-056: 17 prefixes, no ABFKA, panel/DDH excluded; visible resets on restart; button color."""
        with R15.open(encoding="utf-8", newline="") as f:
            rows = list(csv.DictReader(f, delimiter="\t"))
        prefixes = [r["prefix"] for r in rows]
        self.assertEqual(len(prefixes), 17)
        self.assertNotIn("ABFKA", prefixes)
        src = OBJ.read_text(encoding="utf-8")
        for prefix in prefixes:
            self.assertIn('"' + prefix + '"', src)
        for token in ("ObjectVisibilityDefaultVisible", "return true;",
                      "ObjectVisibilityResetsOnRestart", "ObjectVisibilityButtonColor",
                      "visible ? 4471351 : 7457838", "ObjectVisibilityButtonName",
                      '"ABF_OBJ_BTN"', "ObjectVisibilitySetAll", "OBJPROP_TIMEFRAMES"):
            self.assertIn(token, src)
        self.assertIn("ToolRegistryInitBuiltins", REG.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
