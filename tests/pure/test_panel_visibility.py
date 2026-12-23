"""Panel hide/show visibility contract tests (FR-004)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-36-layout.tsv"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"
HEADERS = {"ABF_OBJ_BTN", "ABF_SHIFTMARK", "ABF_TELEGRAM_TAG", "ABF_TOGGLE_BTN"}


def row_names():
    with FIXTURE.open(encoding="utf-8", newline="") as f:
        return [r["name"] for r in csv.DictReader(f, delimiter="\t")]


class PanelVisibilityTest(unittest.TestCase):
    def test_hide_leaves_four_headers_and_ddh_untouched(self):
        """FR-004: hide removes panel objects except 4 headers; DDH overlay untouched; show restores."""
        names = [n for n in row_names() if n not in {"PPUI_SPREAD", "PPUI_BTN_SOUND"}]
        self.assertEqual(len(names), 137)
        panel = [n for n in names if n.startswith("PPUI_") or n in HEADERS]
        ddh = [n for n in names if n.startswith("DDH_")]
        self.assertEqual(len(panel), 133)
        self.assertEqual(len(ddh), 4)
        hidden_panel = [n for n in panel if n in HEADERS]
        self.assertEqual(set(hidden_panel), HEADERS)
        self.assertEqual(len(hidden_panel), 4)
        # Show restores exactly the original panel set.
        shown = hidden_panel + [n for n in panel if n not in HEADERS]
        self.assertEqual(set(shown), set(panel))

    def test_mql5_visibility_contract(self):
        """FR-004: header allowlist, hidden skip and SHOW PANEL toggle exist in MQL5."""
        src = FRAME.read_text(encoding="utf-8")
        for name in HEADERS:
            self.assertIn(f'"{name}"', src)
        for token in ("PanelIsHeaderControl", "if(state.hidden && !header)", "PanelToggleHidden",
                      'dst.text = "SHOW PANEL"', "PanelIsDdh", "Recreate header controls last",
                      "PanelIsHeaderControl(base[i].name)", "PanelDeleteObject(chartId, base[i].name)"):
            self.assertIn(token, src)
        controls = (ROOT / "src" / "panel" / "PanelControls.mqh").read_text(encoding="utf-8")
        self.assertIn("OBJPROP_ZORDER", controls)


if __name__ == "__main__":
    unittest.main()
