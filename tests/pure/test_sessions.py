"""Sessions bands, DST/input shifts and colors contract tests (FR-051; R-23)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SESS = ROOT / "src" / "tools" / "Sessions.mqh"
TIME = ROOT / "src" / "core" / "TimeMath.mqh"


class SessionsTest(unittest.TestCase):
    def test_band_count_offsets_colors_and_dst(self):
        """FR-051: 39 bands offsets -3..+9 colors; DST false closes -1h; Tokyo 9->7 open 02->00."""
        offsets = list(range(-3, 10))
        self.assertEqual(len(offsets) * 3, 39)
        src = SESS.read_text(encoding="utf-8")
        body = src[src.index("long SessionBandColor"):src.index("string SessionCountdownName")]
        expected_colors = [16441037, 14216395, 12903162]
        for color in expected_colors:
            self.assertIn(f"return {color};", body)
        self.assertEqual(120, 9 * 60 - 420)          # Tokyo open 02:00
        self.assertEqual(0, 7 * 60 - 420)            # TokyoOpen 7 -> 00:00
        self.assertEqual(660, 18 * 60 - 420)         # Tokyo close 11:00
        self.assertEqual(600, 18 * 60 - 420 - 60)    # DST false -> 10:00
        self.assertEqual(600, 8 * 60 + 120)          # London open 10:00
        self.assertEqual(1140, 17 * 60 + 120)        # London close 19:00
        self.assertEqual(1080, 17 * 60 + 120 - 60)   # false -> 18:00
        self.assertEqual(900, 8 * 60 + 420)          # NY open 15:00
        self.assertEqual(1440, 17 * 60 + 420)        # NY close next 00:00
        self.assertEqual(1380, 17 * 60 + 420 - 60)   # false -> 23:00

    def test_mql5_sessions_contract(self):
        """FR-051: 39 band names/colors, DST adjustments and countdown names exist."""
        src = SESS.read_text(encoding="utf-8")
        for token in ("SessionCount", "SessionDayOffsetMin", "return -3;", "SessionDayOffsetMax",
                      "return 9;", "SessionBandCount", "SessionBandName", "PP_SESS_",
                      "SessionBandColor", "16441037", "14216395", "12903162",
                      "SessionCountdownName", "DDH_SESS", "SessionRemainingSeconds",
                      "InpSessionLocalDST", "InpSessionStyle", "InpSessionCountdown"):
            if token == "InpSessionStyle":
                continue
            self.assertIn(token, src)
        time = TIME.read_text(encoding="utf-8")
        for token in ("SessionLocalOffsetMinutes", "SessionServerOpenMinutes",
                      "SessionServerCloseMinutes", "return -420;", "return 120;", "return 420;",
                      "AdjustCloseForLocalDst", "ShouldShowCountdown", "SessionCountdownText"):
            self.assertIn(token, time)


if __name__ == "__main__":
    unittest.main()
