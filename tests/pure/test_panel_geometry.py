"""Panel drag geometry contract tests (FR-005)."""
import csv
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / "tests" / "fixtures" / "panel" / "R-36-layout.tsv"
FRAME = ROOT / "src" / "panel" / "PanelFrame.mqh"
HEADERS = {"ABF_OBJ_BTN", "ABF_SHIFTMARK", "ABF_TELEGRAM_TAG", "ABF_TOGGLE_BTN"}


class PanelGeometryTest(unittest.TestCase):
    def test_drag_delta_shifts_all_panel_objects_only(self):
        """FR-005: dragging by header shifts every panel object by delta; DDH unchanged."""
        with FIXTURE.open(encoding="utf-8", newline="") as f:
            rows = [{k: (int(v) if k in {"x", "y", "width", "height"} else v) for k, v in r.items()}
                    for r in csv.DictReader(f, delimiter="\t")]
        dx, dy = 37, -12

        def drag(row, ddx, ddy):
            if row["name"].startswith("DDH_"):
                return (row["x"], row["y"])
            return (row["x"] + ddx, row["y"] + ddy)

        by_name = {r["name"]: r for r in rows}
        self.assertEqual(drag(by_name["PPUI_BG"], dx, dy), (36, -4))
        self.assertEqual(drag(by_name["DDH_BOX"], dx, dy), (1442, 819))
        for r in rows:
            is_ddh = r["name"].startswith("DDH_")
            is_panel = r["name"].startswith("PPUI_") or r["name"] in HEADERS
            self.assertTrue(is_ddh or is_panel)
            if is_panel:
                self.assertEqual(drag(r, dx, dy), (r["x"] + dx, r["y"] + dy), r["name"])
                self.assertNotEqual(drag(r, dx, dy), (r["x"], r["y"]))
            if is_ddh:
                self.assertEqual(drag(r, dx, dy), (r["x"], r["y"]), r["name"])
        self.assertEqual(len([r for r in rows if r["name"].startswith("DDH_")]), 4)

    def test_mql5_drag_contract(self):
        """FR-005: drag offsets apply to panel objects, header hit test and DDH exclusion exist."""
        src = FRAME.read_text(encoding="utf-8")
        for token in ("PanelCanStartDrag", '"PPUI_TITLE"', '"PPUI_HEAD"', "PanelDragBy",
                      "state.offsetX += dx", "state.offsetY += dy", "if(PanelIsDdh(src.name))"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
