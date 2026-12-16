"""Tool registry lifecycle, cleanup and immediate toggling tests (FR-036, FR-038)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REG = ROOT / "src" / "tools" / "ToolRegistry.mqh"
OBJ = ROOT / "src" / "objects" / "ObjectVisibility.mqh"
R15 = ROOT / "docs" / "verification" / "evidence" / "R-15-object-prefixes.tsv"


class ToolRegistryTest(unittest.TestCase):
    def test_prefix_ownership_and_cleanup(self):
        """FR-036: each tool owns exact prefix; toggle-off deletes only its own objects."""
        with R15.open(encoding="utf-8", newline="") as f:
            prefixes = [r["prefix"] for r in csv.DictReader(f, delimiter="\t")]
        self.assertEqual(len(prefixes), len(set(prefixes)))
        for a in prefixes:
            for b in prefixes:
                if a != b:
                    self.assertFalse(b.startswith(a), f"prefix overlap {a} vs {b}")
        src = REG.read_text(encoding="utf-8")
        for prefix in prefixes:
            self.assertIn('"' + prefix + '"', src)
        for token in ("ToolRegistryToggle", "g_toolEnabled[i] = !g_toolEnabled[i]",
                      "StringFind(name, g_toolPrefixes[i]) == 0", "ObjectDelete(chartId, name)",
                      "ToolRegistryIsEnabled", "ToolRegistryRefreshOnNewBar"):
            self.assertIn(token, src)

    def test_immediate_click_and_global_visibility_contract(self):
        """FR-036, FR-038: click handler toggles synchronously; OBJECTS toggles only tool prefixes."""
        reg = REG.read_text(encoding="utf-8")
        for token in ("ToolRegistryOnButtonClick", "return ToolRegistryToggle(chartId, id);"):
            self.assertIn(token, reg)
        for deferred in ("OnTimer", "Sleep(", "EventSetTimer"):
            self.assertNotIn(deferred, reg)
        obj = OBJ.read_text(encoding="utf-8")
        for token in ("ABF_TOOL_PREFIX_COUNT = 17", "ObjectVisibilityShouldToggle",
                      "ObjectVisibilitySetAll", "OBJPROP_TIMEFRAMES",
                      "visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS"):
            self.assertIn(token, obj)
        for excluded in ("ABF_OBJ_BTN", "ABF_TOGGLE_BTN", "ABF_SHIFTMARK", "ABF_TELEGRAM_TAG"):
            self.assertNotIn('"' + excluded + '"', obj)


if __name__ == "__main__":
    unittest.main()
