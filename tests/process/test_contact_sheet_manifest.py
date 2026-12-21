"""Contact-sheet manifest/worksheet integrity guard (SEC-001, FR-PRC-016, FR-TST-001)."""
import csv
import hashlib
import struct
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "docs" / "verification" / "evidence" / "contact-sheet-manifest.tsv"
WORKSHEET = ROOT / "docs" / "verification" / "contact-sheet-review-worksheet.md"


class ContactSheetManifestTest(unittest.TestCase):
    def test_manifest_hashes_dimensions_and_independent_signoff(self):
        with MANIFEST.open(encoding="utf-8", newline="") as fh:
            rows = list(csv.DictReader(fh, delimiter="\t"))
        self.assertEqual(len(rows), 2)
        self.assertEqual({r["file"] for r in rows}, {
            "docs/verification/evidence/contact-sheet-1.0.0-core.png",
            "docs/verification/evidence/contact-sheet-1.0.0-price-action.png",
        })
        for row in rows:
            path = ROOT / row["file"]
            self.assertTrue(path.exists(), row["file"])
            data = path.read_bytes()
            self.assertEqual(hashlib.sha256(data).hexdigest(), row["sha256"])
            self.assertEqual(len(data), int(row["bytes"]))
            width, height = struct.unpack(">II", data[16:24])
            self.assertEqual((width, height), (int(row["width_px"]), int(row["height_px"])))
            self.assertEqual(row["visual_signoff"], "pass-with-disclosed-caveats-2026-12-21")
            self.assertTrue(row["notes"].strip())
            self.assertIn("independent verifier sign-off 2026-12-21", row["notes"])
            self.assertIn("not release/tag approval", row["notes"])
        worksheet = WORKSHEET.read_text(encoding="utf-8")
        for needle in (
            "signed by independent non-implementer verifier",
            "2026-12-21",
            "Pass with disclosed caveats",
            "not forensic or OCR proof",
            "not a release or `v1.0.0` tag approval",
            "R-36",
        ):
            self.assertIn(needle, worksheet)
        self.assertNotIn("pending - unsigned", worksheet)
        self.assertNotIn("- [ ]", worksheet)


if __name__ == "__main__":
    unittest.main()
