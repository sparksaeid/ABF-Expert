"""Scoped RSI segment fixture guard (FR-048, FR-TST-001/004; R-22/R-12)."""
import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = ROOT / "tests" / "fixtures" / "parity" / "015"


class RsiScopedFixtureTest(unittest.TestCase):
    def test_fixture_is_segments_only_and_diff_passes(self):
        """R12 bear segments are exact; chart-scale label price stays a declared residual."""
        names = set()
        for side in ("expected", "actual"):
            path = FIXTURES / f"rsi_segments_m1_live_r12.{side}.json"
            self.assertTrue(path.exists(), f"missing {path}")
            objects = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual(len(objects), 2)
            self.assertEqual([o["name"] for o in objects], [
                "PP_RSIDIV_BEAR_1797539160_L1",
                "PP_RSIDIV_BEAR_1797539160_L2",
            ])
            for obj in objects:
                self.assertEqual(obj["type"], 2)
                self.assertEqual(obj["color"], 4536050)
                self.assertEqual(obj["style"], 0)
                self.assertEqual(obj["width"], 2)
                self.assertNotIn("_LBL", obj["name"])
                self.assertFalse(obj["name"].startswith("PP_RSIDIV_BEAR_1797542100_"))
                names.add(obj["name"])
        self.assertEqual(len(names), 2)
        proc = subprocess.run(
            [sys.executable, str(ROOT / "tests" / "parity" / "run_fixture_diff.py"),
             "--feature", "015"],
            cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace",
        )
        self.assertEqual(proc.returncode, 0, proc.stderr or proc.stdout)
        self.assertIn("1 pair(s), 0 diff(s)", proc.stdout)


if __name__ == "__main__":
    unittest.main()
