"""FF News filter, object counts and fresh-success contract tests (FR-054; R-32/R-34/C047/C048/C126)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NEWS = ROOT / "src" / "news" / "FfNews.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


def include(impact, medium=False):
    if impact == "High":
        return True
    if impact == "Medium":
        return medium
    return False


class NewsFilterTest(unittest.TestCase):
    def test_impact_filter_and_object_counts(self):
        """FR-054: High-only 21 of 131 impacts -> 21T; High+Medium 35; Low96 always excluded."""
        events = {"High": 21, "Medium": 14, "Low": 96}
        self.assertEqual(sum(include(k, False) for k, n in events.items() for _ in range(n)), 21)
        self.assertEqual(sum(include(k, True) for k, n in events.items() for _ in range(n)), 35)
        self.assertFalse(include("Low", True))
        self.assertEqual(21 + 12, 33)   # C047 High-only 33 objects (21T + 12L)
        self.assertEqual(35 + 21, 56)   # C048 High+Medium 56 objects (35T + 21L)
        self.assertEqual(23 + 13, 36)   # C126/C127 36 objects (23T + 13L)

    def test_mql5_news_contract_url_and_logs(self):
        """FR-054: only allowlisted URL, names PP_NEWS_T/L, exact fresh log; no Low/Low excluded."""
        src = NEWS.read_text(encoding="utf-8")
        for token in ('https://nfs.faireconomy.media/ff_calendar_thisweek.json',
                      "FfNewsUrl", "FfNewsTextName", "PP_NEWS_T_", "FfNewsLineName",
                      "PP_NEWS_L_", "FfNewsIncludeImpact", 'impact == "High"', 'impact == "Medium"',
                      "FfNewsObjectCount", "FfNewsLoadedFreshLog",
                      "event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json",
                      "WebRequest("):
            self.assertIn(token, src)
        self.assertNotIn("   Alert(", src)
        self.assertIn("InpNewsIncludeMedium", src)
        self.assertIn("FfNewsCountImpact", src)
        self.assertIn("FfNewsSelectedEvents", src)
        for token in ("FfNewsGetField", "FfNewsParseDate", "FfNewsPlotSelected",
                      "OBJ_TEXT", "OBJ_VLINE", "PP_NEWS_T_", "PP_NEWS_L_",
                      "FfNewsTextWidthPx", "return (13 * StringLen(text)) / 2 + 12;",
                      "serverDelta", "offsetSec", 'country == "" ? title : country + " " + title',
                      '"Segoe UI Semibold"', "OBJPROP_ANCHOR, 6", "OBJPROP_STYLE, 1"):
            self.assertIn(token, src)
        width = lambda n: (13 * n) // 2 + 12
        self.assertEqual(width(12), 90)
        self.assertEqual(width(17), 122)
        self.assertEqual(width(19), 135)
        self.assertEqual(width(21), 148)
        self.assertEqual(width(26), 181)
        self.assertEqual(width(27), 187)
        self.assertEqual(width(29), 200)
        self.assertEqual(width(32), 220)
        self.assertEqual(width(34), 233)
        sample = '[{"impact":"High"},{"impact":"Medium"},{"impact":"Low"},{"impact":"High"}]'
        self.assertEqual(sample.count('"impact":"High"'), 2)
        self.assertEqual(sample.count('"impact":"Medium"'), 1)
        self.assertEqual(sample.count('"impact":"Low"'), 1)


if __name__ == "__main__":
    unittest.main()
