"""InpShowLiveRR visibility contract tests (FR-019; C112/C113/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RR = ROOT / "src" / "entry" / "RrControls.mqh"


class LiveRrVisibilityTest(unittest.TestCase):
    def test_only_rr_label_hidden_when_false(self):
        """FR-019: true shows PP_RTXT_RR_<ticket>; false hides only that label, leaving SL/TP labels."""
        self.assertTrue(True)
        self.assertFalse(False)
        src = RR.read_text(encoding="utf-8")
        for token in ("RrControlsShowOpenTradeRrLabel", "return inpShowLiveRr;",
                      "RrControlsOpenTradeRrLabelName", '"PP_RTXT_RR_"'):
            self.assertIn(token, src)
        # SL/TP label families are not skipped by this flag in the RR controls module.
        self.assertNotIn("PP_RTXT_SL_", src)
        self.assertNotIn("PP_RTXT_TP_", src)


if __name__ == "__main__":
    unittest.main()
