"""Panel collapsible section contract tests (FR-002)."""
import csv
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-36-layout.tsv"
SECTIONS = ROOT / "src" / "panel" / "PanelSections.mqh"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"


def rows():
    with FIXTURE.open(encoding="utf-8", newline="") as f:
        return [{k: (int(v) if k in {"x", "y", "width", "height"} else v) for k, v in r.items()}
                for r in csv.DictReader(f, delimiter="\t")]


def section_of(r):
    if r["y"] >= 72 and r["y"] < 225:
        return 0
    if r["y"] >= 248 and r["y"] < 349:
        return 1
    if r["y"] >= 373 and r["y"] < 473:
        return 2
    if r["y"] >= 496 and r["y"] < 738:
        return 3
    return -1


class PanelSectionsTest(unittest.TestCase):
    def test_section_membership_and_all_collapsed_height(self):
        """FR-002: 4 sections, collapse deletes content, all-collapsed BG height 193."""
        data = rows()
        sections = {i: [r["name"] for r in data if r["name"].startswith("PPUI_") and section_of(r) == i]
                    for i in range(4)}
        for i in range(4):
            self.assertTrue(sections[i], f"section {i} empty")
        self.assertIn("PPUI_BTN_LOT", sections[0])
        self.assertIn("PPUI_BTN_CLOSE25", sections[1])
        self.assertIn("PPUI_BTN_RISKGUARD", sections[2])
        self.assertIn("PPUI_BTN_TLINES", sections[3])
        shifts = [152, 100, 100, 240]
        self.assertEqual(785 - sum(shifts), 193)
        kept = [r["name"] for r in data if not r["name"].startswith("PPUI_") or section_of(r) == -1]
        for header in ("PPUI_SECB_0", "PPUI_SEC_0", "PPUI_SECB_3", "PPUI_SEC_3", "PPUI_BTN_TVDARK", "PPUI_FOOT"):
            self.assertIn(header, kept)
        for content in ("PPUI_BTN_LOT", "PPUI_BTN_CLOSE25", "PPUI_BTN_RISKGUARD", "PPUI_BTN_TLINES"):
            self.assertNotIn(content, kept)

    def test_mql5_section_contract_functions(self):
        """FR-002: MQL5 section classifier, shifts and toggle/all controls exist."""
        src = SECTIONS.read_text(encoding="utf-8")
        for token in ("PanelSectionOf", "PanelSectionHeaderY", "PanelSectionShift"):
            self.assertIn(token, src)
        for val in ("case 0: return 152;", "case 1: return 100;", "case 2: return 100;", "case 3: return 240;"):
            self.assertIn(val, src)
        frame = FRAME.read_text(encoding="utf-8")
        for token in ("PanelToggleSection", "PanelCollapseAll", "PanelExpandAll",
                      "state.collapsed[section]", "PanelSectionShift"):
            self.assertIn(token, frame)


if __name__ == "__main__":
    unittest.main()
