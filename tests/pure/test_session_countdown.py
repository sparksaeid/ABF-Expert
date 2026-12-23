"""Session countdown threshold/format/per-second/hide contract tests (FR-051; R-23)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SESS = ROOT / "src" / "tools" / "Sessions.mqh"
TIME = ROOT / "src" / "core" / "TimeMath.mqh"
RT = ROOT / "src" / "engine" / "Runtime.mqh"


def remaining_seconds(close_minutes, now_seconds):
    diff = close_minutes * 60 - now_seconds
    if diff < 0:
        diff += 86400
    return diff


def countdown_visible(remaining, threshold_minutes, enabled=True):
    return enabled and remaining > 0 and remaining <= threshold_minutes * 60


def countdown_text(session, seconds):
    return f"{session} closes in  {seconds // 60:02d}:{seconds % 60:02d}"


class SessionCountdownTest(unittest.TestCase):
    def test_format_two_spaces_and_uncapped_minutes(self):
        """FR-051/R-23: `<Session> closes in  MM:SS` two spaces, minutes uncapped, per-second helpers."""
        self.assertEqual(countdown_text("London", 12575), "London closes in  209:35")
        self.assertEqual(countdown_text("London", 4400), "London closes in  73:20")
        self.assertEqual(countdown_text("London", 307), "London closes in  05:07")
        self.assertEqual(countdown_text("New York", 65), "New York closes in  01:05")

    def test_threshold_boundaries_and_visibility_contract(self):
        """FR-051: min5 hides ~73m; min600 shows; min70 hides / min80 shows; countdown false removes text."""
        show = lambda remaining, threshold: remaining <= threshold * 60
        self.assertFalse(show(4400, 5))
        self.assertTrue(show(4400, 600))
        self.assertFalse(show(4400, 70))
        self.assertTrue(show(4400, 80))
        self.assertTrue(show(0, 0))
        self.assertFalse(show(1, 0))
        time = TIME.read_text(encoding="utf-8")
        for token in ("ShouldShowCountdown", "return remainingSeconds <= thresholdMinutes * 60;",
                      'return StringFormat("%s closes in  %02d:%02d", sessionName, minutes, seconds);'):
            self.assertIn(token, time)

    def test_per_second_countdown_window_and_hide(self):
        """Owner Q-016/R-23: seconds tick 05:00->00:01, hide at 0/after, reappear next day."""
        close_min = 1140  # London 19:00 server
        cases = [
            (18 * 3600 + 55 * 60 + 0, 300, "London closes in  05:00", True),
            (18 * 3600 + 55 * 60 + 1, 299, "London closes in  04:59", True),
            (18 * 3600 + 55 * 60 + 59, 241, "London closes in  04:01", True),
            (18 * 3600 + 59 * 60 + 59, 1, "London closes in  00:01", True),
            (19 * 3600, 0, "", False),
            (19 * 3600 + 1, 86399, "", False),
            (19 * 3600 + 2 * 3600, None, "", False),
        ]
        for now, expected_rem, text, visible in cases:
            rem = remaining_seconds(close_min, now)
            if expected_rem is not None:
                self.assertEqual(rem, expected_rem)
            self.assertEqual(countdown_visible(rem, 5), visible, now)
            if visible:
                self.assertEqual(countdown_text("London", rem), text)
        # Next day's same window reappears after the wrap.
        self.assertEqual(remaining_seconds(close_min, 18 * 3600 + 55 * 60), 300)
        self.assertTrue(countdown_visible(300, 5))
        self.assertFalse(countdown_visible(300, 5, enabled=False))
        self.assertFalse(countdown_visible(301, 5))
        self.assertTrue(countdown_visible(300, 5))

    def test_mql5_countdown_and_hide_contract(self):
        """FR-051: MQL uses full server seconds, hides/deletes DDH_SESS outside windows."""
        src = SESS.read_text(encoding="utf-8")
        for token in ("SessionWindowText", "SessionCountdownVisible", "InpSessionCountdown",
                      "InpSessionCountdownMin", "ShouldShowCountdown",
                      "int SessionRemainingSeconds(const int sessionIndex, const int serverNowSeconds)",
                      "int closeSeconds = closeMinutes * 60;",
                      "int diff = closeSeconds - serverNowSeconds;",
                      "diff += 86400;",
                      "if(remainingSeconds <= 0)",
                      "return ShouldShowCountdown(remainingSeconds, InpSessionCountdownMin);"):
            self.assertIn(token, src)
        rt = RT.read_text(encoding="utf-8")
        for token in ("TimeTradeServer()", "int serverNowSeconds = dt.hour * 3600 + dt.min * 60 + dt.sec;",
                      "SessionWindowText(s, SessionRemainingSeconds(s, serverNowSeconds))",
                      "if(!sessionShown && ObjectFind(ChartID(), SessionCountdownName()) >= 0)",
                      "ObjectDelete(ChartID(), SessionCountdownName());"):
            self.assertIn(token, rt)


if __name__ == "__main__":
    unittest.main()
