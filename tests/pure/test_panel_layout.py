"""Panel layout contract tests for R-36 history and the owner-justified clone layout (FR-001).

Verifies the historical R-36 fixture/evidence/transform (remove 3 license objects, PPUI_BG height 785,
PPUI_* y>42 shift up 15px, header/DDH unchanged, 139 rows) and the derived R-40 clone fixture
(R-36 minus owner-excluded spread/sound plus owner Q-015 x/width justification 10..300; 137 rows).
R-36 is owner-derived, not reference-observed post-removal behavior.
"""
import ast
import csv
import re
import unittest
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-36-layout.tsv"
EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-36-panel-post-license-layout.tsv"
CLONE_FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-40-owner-justified-clone-layout.tsv"
CLONE_EVIDENCE = ROOT / "docs" / "verification" / "evidence" / "R-40-owner-justified-clone-layout.tsv"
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


def read_fixture(path=FIXTURE):
    with path.open(encoding="utf-8", newline="") as f:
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

    def test_mql5_layout_table_matches_owner_justified_clone_rows_exactly(self):
        """FR-001 + Q-014/Q-015: 137 R-36 rows minus spread/sound with justified geometry 10..300; fields exact."""
        fixture = read_fixture()
        removed = {"PPUI_SPREAD", "PPUI_BTN_SOUND"}
        base = [r for r in fixture if r["name"] not in removed]
        self.assertEqual(len(base), 137)
        self.assertEqual(CLONE_FIXTURE.read_text(encoding="utf-8"),
                         CLONE_EVIDENCE.read_text(encoding="utf-8"))
        clone_fixture = read_fixture(CLONE_FIXTURE)
        self.assertEqual([r["name"] for r in clone_fixture], [r["name"] for r in base])
        base_by_name = {r["name"]: r for r in base}
        clone_by_name = {r["name"]: r for r in clone_fixture}
        for name, row in base_by_name.items():
            for key, value in row.items():
                if key in ("x", "width"):
                    continue
                self.assertEqual(clone_by_name[name][key], value, f"{name}.{key}")
        bg = clone_by_name["PPUI_BG"]
        self.assertEqual((bg["x"], bg["y"], bg["width"], bg["height"]), (-1, 8, 312, 785))
        self.assertEqual(10 - bg["x"], bg["x"] + bg["width"] - 300)  # 11px margins both sides
        for row in clone_fixture:
            if row["name"].startswith("PPUI_") and row["name"] not in ("PPUI_BG", "PPUI_HEAD"):
                self.assertGreaterEqual(row["x"], 10, row["name"])
                self.assertLessEqual(row["x"] + row["width"], 300, row["name"])
        rows_by_y = defaultdict(list)
        for row in clone_fixture:
            if row["type"] in (103, 107) and row["y"] < 764:
                rows_by_y[row["y"]].append(row)
        for y, row in rows_by_y.items():
            self.assertEqual(max(r["x"] + r["width"] for r in row), 300, f"row y={y}")
        for y in (10, 764):
            self.assertEqual(max(r["x"] + r["width"] for r in clone_fixture
                                 if r["type"] == 103 and r["y"] == y), 300, f"row y={y}")
        for name in ("PPUI_SECB_0", "PPUI_SECB_1", "PPUI_SECB_2", "PPUI_SECB_3",
                     "PPUI_SEP0", "PPUI_SEP1"):
            self.assertEqual((clone_by_name[name]["x"], clone_by_name[name]["width"]), (10, 290))
        for name in ("ABF_TOGGLE_BTN", "PPUI_BTN_ZM", "PPUI_BTN_ZP", "PPUI_BTN_DIR",
                     "PPUI_BTN_FREE", "PPUI_BTN_TVLIGHT", "PPUI_SECX_CLOSE"):
            row = clone_by_name[name]
            self.assertLessEqual(row["x"] + row["width"], 300, name)
        self.assertEqual(clone_by_name["ABF_TOGGLE_BTN"]["width"], 76)
        self.assertEqual(clone_by_name["PPUI_BTN_KEYS"]["x"] + clone_by_name["PPUI_BTN_KEYS"]["width"], 204)
        self.assertEqual(clone_by_name["PPUI_SECX_OPEN"]["x"], 208)
        self.assertEqual(clone_by_name["PPUI_SECX_CLOSE"]["x"] + clone_by_name["PPUI_SECX_CLOSE"]["width"], 300)
        for name, minimum in {"ABF_TOGGLE_BTN": 74, "PPUI_BTN_TRAIL": 72,
                              "PPUI_BTN_PTRAIL": 76, "PPUI_BTN_RISKGUARD": 74,
                              "PPUI_BTN_PLIMIT": 76, "PPUI_BTN_APARTIAL": 78}.items():
            self.assertGreaterEqual(clone_by_name[name]["width"], minimum, name)
        source = LAYOUT.read_text(encoding="utf-8")
        self.assertLessEqual(len(source.splitlines()), 300)
        for decl in ("struct PanelObject", "int PanelLayoutCount()", "void AddPanelObject(",
                     "void BuildPanelLayout("):
            self.assertIn(decl, source)
        self.assertIn("return 137;", source)
        self.assertNotIn('"PPUI_SPREAD"', source)
        self.assertNotIn('"PPUI_BTN_SOUND"', source)
        self.assertIn("int xs[5] = {10, 69, 128, 187, 246};", source)
        self.assertIn("objects[k].width = 54;", source)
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
        self.assertIn("\nShortcut: C", clone_by_name["PPUI_BTN_CANCELP"]["tooltip"])
        self.assertNotIn("\\n", clone_by_name["PPUI_BTN_CANCELP"]["tooltip"])
        self.assertEqual(clone_by_name["ABF_SHIFTMARK"]["text"], "\u25bc")
        self.assertEqual(clone_by_name["PPUI_BTN_KEYS"]["text"], "\u2328")
        self.assertNotIn("PPUI_BTN_SOUND", clone_by_name)
        self.assertNotIn("PPUI_SPREAD", clone_by_name)
        for i in range(4):
            self.assertTrue(clone_by_name[f"PPUI_SEC_{i}"]["text"].startswith("\u25bc  "))
        self.assertIn("Chart shift: drag MetaTrader's handle just above this triangle",
                      clone_by_name["ABF_SHIFTMARK"]["tooltip"])
        self.assertEqual(clone_by_name["PPUI_FOOT"]["text"], "XAUUSD_l  |  Magic 990012")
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
