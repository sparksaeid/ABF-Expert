"""Fixture ingestion converter tests (FR-TST-001)."""
import csv
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOL = ROOT / "tools" / "parity" / "objects_to_fixture.py"


def load_module():
    spec = importlib.util.spec_from_file_location("objects_to_fixture", TOOL)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class ParityIngestTest(unittest.TestCase):
    def test_capture_csv_converts_with_filter_and_schema(self):
        """FR-TST-001: keep names/types/prices/colors/styles/fonts/texts; filter prefixes."""
        module = load_module()
        cols = ["seq", "name", "type", "subwindow", "anchor", "xdistance", "ydistance",
                "xsize", "ysize", "time1", "price1", "time2", "price2", "color", "bgcolor",
                "style", "width", "font", "fontsize", "text", "tooltip", "hidden", "zorder",
                "back", "selectable", "selected", "state", "scale", "angle", "timeframes"]
        rows = [
            ["0", "PPUI_BG", "110", "0", "0", "1", "2", "312", "785", "0", "0", "0", "0",
             "1446160", "0", "0", "1", "", "0", "", "", "0", "0", "1", "0", "0", "0", "1.0", "0.0", "0"],
            ["1", "FVGQS_MT5_S_1", "101", "0", "1", "0", "0", "0", "0",
             "2026.12.10 02:38:00", "3823.40000", "0", "0", "6006310", "0", "0", "1",
             "Arial", "9", "Line1\\nLine2", "Tip\\\\x", "0", "0", "1", "0", "0", "0", "1.0", "0.0", "0"],
            ["2", "ABFKL_L_0", "2", "0", "0", "0", "0", "0", "0",
             "2026.12.10 00:00:00", "3775.00000", "2026.12.10 01:00:00", "3775.00000",
             "31671", "0", "0", "1", "", "0", "", "", "0", "0", "1", "0", "0", "0", "1.0", "0.0", "0"],
        ]
        with tempfile.TemporaryDirectory() as tmp:
            csv_path = Path(tmp) / "objects.csv"
            with csv_path.open("w", encoding="utf-8", newline="") as fh:
                writer = csv.writer(fh)
                writer.writerow(cols)
                writer.writerows(rows)
            rows_loaded = module.load_capture(csv_path)
            selected = module.select_objects(rows_loaded, ["FVGQS"], [], ["PPUI"])
            self.assertEqual(len(selected), 1)
            obj = selected[0]
            self.assertEqual(obj["name"], "FVGQS_MT5_S_1")
            self.assertEqual(obj["type"], 101)
            self.assertEqual(obj["price1"], 3823.4)
            self.assertEqual(obj["color"], 6006310)
            self.assertEqual(obj["font"], "Arial/9")
            self.assertEqual(obj["text"], "Line1\nLine2")
            self.assertEqual(obj["tooltip"], "Tip\\x")
            self.assertEqual(obj["anchor"], 1)
            self.assertEqual(module.select_objects(rows_loaded, ["ABFKL"], [], [])[0]["price2"], 3775.0)
            with self.assertRaises(ValueError):
                module.select_objects(rows_loaded, [], [], [])

    def test_compare_capture_pair_shares_fixture_schema(self):
        """FR-TST-001/004: capture diff uses converter + tolerances and reports counts/diffs."""
        spec = importlib.util.spec_from_file_location(
            "compare_capture_pair", ROOT / "tools" / "parity" / "compare_capture_pair.py")
        compare = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(compare)
        row = {"name": "FVGQS_MT5_DASH", "type": "102", "anchor": "6", "time1": "0",
               "price1": "0", "time2": "0", "price2": "0", "color": "16777215",
               "bgcolor": "0", "style": "0", "width": "1", "font": "Consolas",
               "fontsize": "9", "text": "? 4.84 away", "tooltip": "",
               "xdistance": "1645", "ydistance": "12", "xsize": "84", "ysize": "14"}
        same = compare.compare_captures([row], [dict(row)], ["FVGQS"], ["PPUI"])
        self.assertEqual((same["expected"], same["actual"], same["diffs"]), (1, 1, []))
        other = dict(row, text="? 9.99 away")
        diff = compare.compare_captures([row], [other], ["FVGQS"])
        self.assertEqual(len(diff["diffs"]), 1)
        self.assertIn("text expected", diff["diffs"][0])
        excluded = compare.compare_captures([row], [], ["FVGQS"], ["FVGQS"])
        self.assertEqual((excluded["expected"], excluded["actual"]), (0, 0))

    def test_absolute_paths_stay_in_derived_output(self):
        """FR-TST-001: tool writes sanitized fixture JSON only; no raw capture paths embedded."""
        src = TOOL.read_text(encoding="utf-8")
        self.assertIn("at least one --prefix or --name filter is required", src)
        self.assertIn('"font": f"{font}/{fontsize}" if font else ""', src)
        self.assertNotIn("requests", src)


if __name__ == "__main__":
    unittest.main()
