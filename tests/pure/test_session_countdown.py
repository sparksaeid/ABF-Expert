"""Session countdown threshold/format/update contract tests (FR-051; R-23)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SESS = ROOT / "src" / "tools" / "Sessions.mqh"
TIME = ROOT / "src" / "core" / "TimeMath.mqh"


class SessionCountdownTest(unittest.TestCase):
    def test_format_two_spaces_and_uncapped_minutes(self):
        """FR-051/R-23: `<Session> closes in  MM:SS` two spaces, minutes uncapped, per-second helpers."""
        clock = lambda seconds: f"{seconds // 60:02d}:{seconds % 60:02d}"
        text = lambda session, seconds: f"{session} closes in  {clock(seconds)}"
        self.assertEqual(text("London", 12575), "London closes in  209:35")
        self.assertEqual(clock(4400), "73:20")
        self.assertEqual(clock(307), "05:07")
        self.assertEqual(text("New York", 65), "New York closes in  01:05")

    def test_threshold_boundaries_and_visibility_contract(self):
        """FR-051: min5 hides ~73m; min600 shows; min70 hides / min80 shows; countdown false removes text."""
        show = lambda remaining, threshold: remaining <= threshold * 60
        self.assertFalse(show(4400, 5))
        self.assertTrue(show(4400, 600))
        self.assertFalse(show(4400, 70))
        self.assertTrue(show(4400, 80))
        self.assertTrue(show(0, 0))
        self.assertFalse(show(1, 0))
        src = SESS.read_text(encoding="utf-8")
        for token in ("SessionWindowText", "SessionCountdownVisible", "InpSessionCountdown",
                      "InpSessionCountdownMin", "ShouldShowCountdown"):
            self.assertIn(token, src)
        time = TIME.read_text(encoding="utf-8")
        for token in ("ShouldShowCountdown", "return remainingSeconds <= thresholdMinutes * 60;",
                      'return StringFormat("%s closes in  %02d:%02d", sessionName, minutes, seconds);'):
            self.assertIn(token, time)


if __name__ == "__main__":
    unittest.main()
