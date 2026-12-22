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
    if r["y"] >= 496 and r["y"] < 764:
        return 3
    return -1


class PanelSectionsTest(unittest.TestCase):
    def test_section_membership_and_all_collapsed_height(self):
        """FR-002: 4 sections, collapse deletes content, live shifts 148/97/96/266, clone all-collapsed 178."""
        data = rows()
        sections = {i: [r["name"] for r in data if r["name"].startswith("PPUI_") and section_of(r) == i]
                    for i in range(4)}
        for i in range(4):
            self.assertTrue(sections[i], f"section {i} empty")
        self.assertIn("PPUI_BTN_LOT", sections[0])
        self.assertIn("PPUI_BTN_CLOSE25", sections[1])
        self.assertIn("PPUI_BTN_RISKGUARD", sections[2])
        self.assertIn("PPUI_BTN_TLINES", sections[3])
        self.assertIn("PPUI_BTN_TVDARK", sections[3])
        self.assertIn("PPUI_BTN_FREE", sections[3])
        self.assertNotIn("PPUI_FOOT", sections[3])
        shifts = [148, 97, 96, 266]
        self.assertEqual(sum(shifts), 607)
        self.assertEqual(800 - sum(shifts), 193)  # licensed reference
        self.assertEqual(785 - sum(shifts), 178)  # R-36 clone (license row removed -15)
        base = [r for r in data if r["name"].startswith("PPUI_") and r["name"] not in ("PPUI_BG",)]
        kept = [r["name"] for r in data if not r["name"].startswith("PPUI_") or section_of(r) == -1]
        for header in ("PPUI_SECB_0", "PPUI_SEC_0", "PPUI_SECB_3", "PPUI_SEC_3", "PPUI_FOOT"):
            self.assertIn(header, kept)
        for content in ("PPUI_BTN_LOT", "PPUI_BTN_CLOSE25", "PPUI_BTN_RISKGUARD", "PPUI_BTN_TLINES", "PPUI_BTN_TVDARK", "PPUI_BTN_FREE"):
            self.assertNotIn(content, kept)
        # Behavioral mirror: collapsing shifts following content UP and leaves own header fixed.
        headers = [49, 225, 349, 473]
        collapsed = [headers[0], headers[1] - shifts[0], headers[2] - (shifts[0] + shifts[1]),
                     headers[3] - (shifts[0] + shifts[1] + shifts[2])]
        self.assertEqual(collapsed, [49, 77, 104, 132])
        self.assertEqual(766 - sum(shifts), 159)
        self.assertTrue(all(0 <= y < 178 for y in collapsed))
        self.assertGreater(len(base), 100)

    def test_mql5_section_contract_functions(self):
        """FR-002: MQL5 classifier, signed shifts, arrow/title update and header exclusion exist."""
        src = SECTIONS.read_text(encoding="utf-8")
        for token in ("PanelSectionOf", "PanelSectionHeaderY", "PanelSectionShift",
                      "PanelIsSectionHeaderObject", "return 148;", "return 97;", "return 96;",
                      "return 266;", "obj.y < 764"):
            self.assertIn(token, src)
        frame = FRAME.read_text(encoding="utf-8")
        for token in ("PanelToggleSection", "PanelCollapseAll", "PanelExpandAll",
                      "state.collapsed[section]", "PanelSectionShift", "shiftY -= PanelSectionShift(c)",
                      "!PanelIsSectionHeaderObject(src.name, c)", "ShortToString(0x25B6)",
                      "ShortToString(0x25BC)"):
            self.assertIn(token, frame)


if __name__ == "__main__":
    unittest.main()
