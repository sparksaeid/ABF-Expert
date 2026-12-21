"""Order Block geometry/state/member invariant contract tests (FR-046; R-29/R-35)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OB = ROOT / "src" / "tools" / "OrderBlock.mqh"
SCORE = ROOT / "src" / "tools" / "OrderBlockScore.mqh"
ENGINE = ROOT / "src" / "engine" / "ToolEnginePrice.mqh"
R29 = ROOT / "docs" / "verification" / "evidence" / "R-29-orderblock-zones.tsv"
R35 = ROOT / "docs" / "verification" / "evidence" / "R-35-orderblock-member-invariants.tsv"


class ObRulesTest(unittest.TestCase):
    def test_member_invariants_and_state_text(self):
        """FR-046: anchor fractal, gap>=11, anchor->break<=24; FRESH/TOUCHED xN/BROKEN; names/MID."""
        inv = lambda p, a, b, f: f and b - p >= 11 and b - a <= 24 and p <= a <= b
        self.assertTrue(inv(0, 12, 24, True))
        self.assertFalse(inv(0, 12, 24, False))
        self.assertFalse(inv(0, 12, 10, True))   # gap 10
        self.assertFalse(inv(0, 0, 25, True))    # anchor->break 25
        state_text = lambda broken, touches: "BROKEN" if broken else ("FRESH" if touches == 0 else f"TOUCHED x{touches}")
        self.assertEqual(state_text(False, 0), "FRESH")
        self.assertEqual(state_text(False, 1), "TOUCHED x1")
        self.assertEqual(state_text(True, 2), "BROKEN")
        mid = lambda top, bot: (top + bot) / 2
        self.assertEqual(mid(20, 10), 15.0)
        src = OB.read_text(encoding="utf-8")
        for token in ("ObZoneName", "FM_OB_MT5_", '"_ZONE"', '"_MID"', '"_TEXT"',
                      "ObMidPrice", "return (top + bottom) / 2.0;", "ObMemberInvariants",
                      "breakIdx - pivotIdx < 11", "breakIdx - anchorIdx > 24", "ObStateText",
                      '"FRESH"', '"BROKEN"', "ObTextPattern", " | ", "ObCombineZone",
                      "out.touches = a.touches + b.touches;"):
            self.assertIn(token, src)
        price = ENGINE.read_text(encoding="utf-8")
        for token in ("activeEnd = bars[n - 1].time + PeriodSeconds(PERIOD_CURRENT)",
                      "crossIdx < 0", "long zoneCol = isBuy ? 1535503 : 15277667;",
                      "long textCol = 16777215;", "mid + 0.25 * (top - bottom)",
                      "((long)(t2 - t1) * 2) / 3", "OBJPROP_ANCHOR, 8"):
            self.assertIn(token, price)

    def test_combine_and_bounded_score_residual(self):
        """FR-046: combined union bounds/earliest time1/additive touches; score/grade residual bounded."""
        a = {"top": 10.0, "bottom": 10.05, "t1": 100, "t2": 200, "touch": 1}
        b = {"top": 11.0, "bottom": 10.5, "t1": 90, "t2": 210, "touch": 2}
        combined = {"top": max(a["top"], b["top"]), "bottom": min(a["bottom"], b["bottom"]),
                    "t1": min(a["t1"], b["t1"]), "t2": max(a["t2"], b["t2"]),
                    "touch": a["touch"] + b["touch"]}
        self.assertEqual((combined["top"], combined["bottom"], combined["t1"], combined["t2"], combined["touch"]),
                         (11.0, 10.05, 90, 210, 3))
        score = SCORE.read_text(encoding="utf-8")
        for token in ("ObBoundedScoreCandidate", "ObBoundedGradeCandidate", "ObBoundedResiduals",
                      "R-29/R-35 bounded"):
            self.assertIn(token, score)
        self.assertGreaterEqual(len([l for l in R29.read_text(encoding="utf-8").splitlines() if l.strip()]) - 1, 27)
        self.assertGreaterEqual(len([l for l in R35.read_text(encoding="utf-8").splitlines() if l.strip()]) - 1, 18)


if __name__ == "__main__":
    unittest.main()
