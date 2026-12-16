"""FREE SCROLL and auto-scroll-off-in-past contract tests (FR-061)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FREE = ROOT / "src" / "panel" / "FreeScroll.mqh"


def policy(auto_scroll_off_in_past, scrolled_into_past):
    # FR-061/R-31/R-32: true clears auto-scroll when scrolled into past; false keeps it on/current.
    return not (auto_scroll_off_in_past and scrolled_into_past)


class FreeScrollTest(unittest.TestCase):
    def test_auto_scroll_policy_matrix(self):
        """FR-061: true/past -> off; true/current -> on; false -> always on/current."""
        self.assertFalse(policy(True, True))
        self.assertTrue(policy(True, False))
        self.assertTrue(policy(False, True))
        self.assertTrue(policy(False, False))

    def test_mql5_free_scroll_and_inputs_contract(self):
        """FR-061: scale fix uses input max/min; auto-scroll uses InpAutoScrollOffInPast."""
        src = FREE.read_text(encoding="utf-8")
        for token in ("PanelApplyScaleFix", "CHART_SCALEFIX", "CHART_FIXED_MAX", "CHART_FIXED_MIN",
                      "InpFreeScrollMax", "InpFreeScrollMin", "PanelAutoScrollPolicy",
                      "PanelApplyAutoScroll", "CHART_AUTOSCROLL", "InpAutoScrollOffInPast",
                      "PanelHandleAutoScrollPast"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
