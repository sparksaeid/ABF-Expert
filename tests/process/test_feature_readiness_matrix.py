"""Feature readiness matrix completeness guard (FR-PRC-012/016/017, FR-TST-004)."""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MATRIX = ROOT / "docs" / "verification" / "feature-readiness-matrix.md"


class FeatureReadinessMatrixTest(unittest.TestCase):
    def test_matrix_covers_all_features_and_fixture_pairs(self):
        text = MATRIX.read_text(encoding="utf-8")
        rows = {}
        for line in text.splitlines():
            m = re.match(r"^\|\s*(\d{3}-[a-z0-9-]+)\s*\|", line)
            if m:
                rows[m.group(1)] = line
        spec_dirs = sorted(p.name for p in (ROOT / "specs").iterdir() if p.is_dir())
        self.assertEqual(sorted(rows), spec_dirs)
        self.assertEqual(len(rows), 21)
        fixtures = sorted((ROOT / "tests" / "fixtures" / "parity").glob("*/*.expected.json"))
        self.assertEqual(len(fixtures), 14)
        self.assertIn("14 parity pairs", text)
        for exp in fixtures:
            feature = exp.parent.name
            case = exp.name[:-len(".expected.json")]
            self.assertTrue((exp.parent / f"{case}.actual.json").exists())
            row = next((r for k, r in rows.items() if k.startswith(feature + "-")), "")
            self.assertIn(case, row, f"{feature}/{case} missing from matrix row")
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        status = state["release_status"]
        self.assertIn(status, {"unreleased", "candidate", "released"})
        if status == "released":
            for needle in ("Status: **released 1.0.7", "v1.0.7",
                           "independent-verification-2026-12-23-dynamic-tf-subbuttons-patch.md",
                           "live-dynamic-tf-subbuttons-2026-12-23.md", "170 pure + 23 process"):
                self.assertIn(needle, text)
        else:
            for needle in ("not independent verification or sign-off", "unreleased candidate",
                           "no `v1.0.0` tag", "External gates still open"):
                self.assertIn(needle, text)
        self.assertIn("167 pure + 23 process", text)
        for rel in ("docs/verification/verification-packet-1.0.0.md",
                    "docs/verification/release-candidate-1.0.0.md"):
            self.assertIn("167 pure + 23 process", (ROOT / rel).read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
