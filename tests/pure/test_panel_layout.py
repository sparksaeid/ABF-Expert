"""Panel layout contract tests for the R-36 post-license table (FR-001).

Verifies the copied fixture, the SRS Appendix B -> R-36 transform (remove 3 license objects,
PPUI_BG height 785, PPUI_* y>42 shift up 15px, header/DDH unchanged) and that the MQL5
PanelLayout table encodes all 139 fixture rows exactly. R-36 is owner-derived, not
reference-observed post-removal behavior.
"""
import ast
import csv
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-36-layout.tsv"
EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-36-panel-post-license-layout.tsv"
SRS = ROOT / "docs" / "source" / "SRS.md"
LAYOUT = ROOT / "src" / "panel" / "PanelLayout.mqh"

ADD_RE = re.compile(
    r'AddPanelObject\(objects, (\d+), ("(?:[^"\\]|\\.)*"), (-?\d+), (-?\d+), (-?\d+), (-?\d+), '
    r'(-?\d+), (-?\d+), ("(?:[^"\\]|\\.)*"), ("(?:[^"\\]|\\.)*"), ("(?:[^"\\]|\\.)*"), '
    r'(-?\d+), (-?\d+), (-?\d+), (-?\d+), (-?\d+)\);'
)


def fixture_logical(value):
    """Decode capture/TSV C-style escapes (\\n newline, \\\\ backslash) to rendered text."""
    out = []
    i = 0
    while i < len(value):
        if value[i] == "\\" and i + 1 < len(value):
            nxt = value[i + 1]
            if nxt == "n":
                out.append("\n")
                i += 2
                continue
            if nxt == "\\":
                out.append("\\")
                i += 2
                continue
        out.append(value[i])
        i += 1
    return "".join(out)


def read_fixture():
    with FIXTURE.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    ints = {"type", "anchor", "x", "y", "width", "height", "fontsize", "color", "bgcolor", "style", "width_px"}
    decoded = []
    for r in rows:
        item = {k: (int(v) if k in ints else v) for k, v in r.items()}
        item["tooltip"] = fixture_logical(item["tooltip"])
        decoded.append(item)
    return decoded


def appendix_b():
    text = SRS.read_text(encoding="utf-8")
    section = text[text.index("## Appendix B"):text.index("### Appendix B.2")]
    rows = {}
    for line in section.splitlines():
        if not line.startswith("|"):
            continue
        line = line.replace("\\|", "\u00a7PIPE\u00a7")
        parts = [p.strip().replace("\u00a7PIPE\u00a7", "|") for p in line.strip("|").split("|")]
        if len(parts) != 7 or parts[0] in ("Object", "") or set(parts[0]) <= set("-: "):
            continue
        rows[parts[0]] = parts
    return rows


class PanelLayoutTest(unittest.TestCase):
    def test_fixture_matches_evidence_and_transform(self):
        """FR-001: fixture copied from R-36 evidence; Appendix B transform yields 139 rows."""
        self.assertEqual(FIXTURE.read_text(encoding="utf-8"), EVIDENCE.read_text(encoding="utf-8"))
        fixture = read_fixture()
        self.assertEqual(len(fixture), 139)
        names = {r["name"] for r in fixture}
        self.assertEqual(len(names), 139)
        for removed in ("PPUI_LIC", "PPUI_LIC_BIG", "PPUI_LIC_DIM"):
            self.assertNotIn(removed, names)
        by_name = {r["name"]: r for r in fixture}
        self.assertEqual((by_name["PPUI_BG"]["x"], by_name["PPUI_BG"]["y"],
                          by_name["PPUI_BG"]["width"], by_name["PPUI_BG"]["height"]), (-1, 8, 312, 785))
        self.assertEqual((by_name["PPUI_SPREAD"]["x"], by_name["PPUI_SPREAD"]["y"]), (206, 42))
        self.assertEqual(by_name["PPUI_BTN_SOUND"]["text"], "\U0001f50a")
        self.assertEqual((by_name["DDH_BOX"]["x"], by_name["DDH_BOX"]["y"],
                          by_name["DDH_BOX"]["width"], by_name["DDH_BOX"]["height"]), (1442, 819, 170, 62))
        app = appendix_b()
        self.assertEqual(len(app), 142)
        expected_names = set(app) - {"PPUI_LIC", "PPUI_LIC_BIG", "PPUI_LIC_DIM"}
        self.assertEqual(names, expected_names)
        for name in expected_names:
            x, y, w, h = (int(app[name][i]) for i in (1, 2, 3, 4))
            if name == "PPUI_BG":
                h = 785
            if name.startswith("PPUI_") and y > 42:
                y -= 15
            row = by_name[name]
            self.assertEqual((row["x"], row["y"], row["width"], row["height"]), (x, y, w, h), name)

    def test_mql5_layout_table_matches_clone_rows_exactly(self):
        """FR-001 + owner Q-014: PanelLayout.mqh encodes 137 R-36 rows minus spread/sound (fields/order exact)."""
        fixture = read_fixture()
        removed = {"PPUI_SPREAD", "PPUI_BTN_SOUND"}
        clone_fixture = [r for r in fixture if r["name"] not in removed]
        self.assertEqual(len(clone_fixture), 137)
        source = LAYOUT.read_text(encoding="utf-8")
        self.assertLessEqual(len(source.splitlines()), 300)
        for decl in ("struct PanelObject", "int PanelLayoutCount()", "void AddPanelObject(",
                     "void BuildPanelLayout("):
            self.assertIn(decl, source)
        self.assertIn("return 137;", source)
        self.assertNotIn('"PPUI_SPREAD"', source)
        self.assertNotIn('"PPUI_BTN_SOUND"', source)
        matches = ADD_RE.findall(source)
        self.assertEqual(len(matches), 137)
        fields = ("name", "type", "anchor", "x", "y", "width", "height", "text", "tooltip",
                  "font", "fontsize", "color", "bgcolor", "style", "width_px")
        for idx, match in enumerate(matches):
            (num, name, typ, anchor, x, y, width, height, text, tooltip, font, fontsize,
             color, bgcolor, style, width_px) = match
            self.assertEqual(int(num), idx)
            got = {
                "name": ast.literal_eval(name), "type": int(typ), "anchor": int(anchor),
                "x": int(x), "y": int(y), "width": int(width), "height": int(height),
                "text": ast.literal_eval(text), "tooltip": ast.literal_eval(tooltip),
                "font": ast.literal_eval(font), "fontsize": int(fontsize), "color": int(color),
                "bgcolor": int(bgcolor), "style": int(style), "width_px": int(width_px),
            }
            self.assertEqual({k: got[k] for k in fields}, clone_fixture[idx], f"row {idx}")
        self.assertIn("\nShortcut: C", clone_fixture[12]["tooltip"])
        self.assertNotIn("\\n", clone_fixture[12]["tooltip"])
        by_name = {r["name"]: r for r in clone_fixture}
        self.assertEqual(by_name["ABF_SHIFTMARK"]["text"], "\u25bc")
        self.assertEqual(by_name["PPUI_BTN_KEYS"]["text"], "\u2328")
        self.assertNotIn("PPUI_BTN_SOUND", by_name)
        self.assertNotIn("PPUI_SPREAD", by_name)
        for i in range(4):
            self.assertTrue(by_name[f"PPUI_SEC_{i}"]["text"].startswith("\u25bc  "))
        self.assertIn("Chart shift: drag MetaTrader's handle just above this triangle",
                      by_name["ABF_SHIFTMARK"]["tooltip"])
        self.assertEqual(by_name["PPUI_FOOT"]["text"], "XAUUSD_l  |  Magic 990012")
        frame_src = (ROOT / "src" / "panel" / "PanelFrame.mqh").read_text(encoding="utf-8")
        self.assertIn("ChartGetInteger(0, CHART_WIDTH_IN_PIXELS)", frame_src)
        self.assertIn("ChartGetDouble(0, CHART_SHIFT_SIZE)", frame_src)
        self.assertIn("MathRound(chartWidth * (1.0 - shiftPct / 100.0))", frame_src)

    def test_tooltip_literals_produce_real_newlines(self):
        """FR-001/FR-057/R-4: MQL5 tooltip escapes encode actual newlines, not literal backslash-n."""
        layout = LAYOUT.read_text(encoding="utf-8")
        hotkeys = (ROOT / "src" / "diag" / "Hotkeys.mqh").read_text(encoding="utf-8")
        setup = (ROOT / "src" / "engine" / "RuntimeSetupUi.mqh").read_text(encoding="utf-8")
        fvg = (ROOT / "src" / "tools" / "Fvg.mqh").read_text(encoding="utf-8")
        for src in (layout, hotkeys, setup, fvg):
            self.assertNotIn("\\\\n", src)
        tip_match = re.search(r'string tip = ("(?:[^"\\]|\\.)*");', hotkeys)
        self.assertIsNotNone(tip_match)
        tip = ast.literal_eval(tip_match.group(1))
        self.assertTrue(tip.startswith("Keyboard shortcuts: OFF (click to switch ON)\nShortcuts:\n  P.BUY  =  B"))
        tips = {}
        for m in ADD_RE.finditer(layout):
            rendered = ast.literal_eval(m.group(10))
            tips[ast.literal_eval(m.group(2))] = rendered
            self.assertNotIn("\\n", rendered)
        self.assertIn("\nShortcut: C", tips["PPUI_BTN_CANCELP"])
        self.assertIn("MQL5\\Files", tips["PPUI_BTN_SHOT"])
        fvg_literal = re.search(r'return ("FVG Quality[^;]*?");', fvg)
        self.assertIsNotNone(fvg_literal)
        self.assertIn("\nDisplacement:", ast.literal_eval(fvg_literal.group(1)))
        self.assertIn('"\\n"', setup)


if __name__ == "__main__":
    unittest.main()
