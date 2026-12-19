"""Fixture provenance manifest guard (FR-TST-001/004, FR-PRC-016)."""
import csv
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PARITY = ROOT / "tests" / "fixtures" / "parity"
MANIFEST = ROOT / "docs" / "verification" / "fixture-provenance.tsv"


class FixtureProvenanceTest(unittest.TestCase):
    def test_manifest_covers_every_fixture_pair_and_filters(self):
        with MANIFEST.open(encoding="utf-8", newline="") as fh:
            reader = csv.DictReader(fh, delimiter="\t")
            self.assertEqual(reader.fieldnames, [
                "feature", "case", "capture", "expected_filter", "actual_filter",
                "tolerance", "notes"])
            rows = list(reader)
        self.assertEqual(len(rows), 14)
        actual = set()
        for exp in PARITY.glob("*/*.expected.json"):
            case = exp.name[:-len(".expected.json")]
            self.assertTrue((exp.parent / f"{case}.actual.json").exists())
            actual.add((exp.parent.name, case))
        manifest = {(r["feature"], r["case"]) for r in rows}
        self.assertEqual(manifest, actual)
        self.assertEqual(len(manifest), len(rows))
        for row in rows:
            self.assertRegex(row["capture"], r"^CAP-\d{8}-\d{3}-[A-Za-z0-9-]+$")
            self.assertIn("--prefix", row["expected_filter"])
            self.assertEqual(row["expected_filter"], row["actual_filter"])
            self.assertNotIn("/", row["capture"])
            tol = row["tolerance"]
            if tol == "none":
                self.assertFalse((PARITY / row["feature"] / f"{row['case']}.tolerances.json").exists())
            else:
                self.assertTrue((PARITY / tol).exists(), tol)
            self.assertTrue(row["notes"].strip())
        rsi = next(r for r in rows if r["feature"] == "015")
        self.assertIn("scoped", rsi["notes"])
        self.assertIn("_LBL", rsi["notes"])


if __name__ == "__main__":
    unittest.main()
