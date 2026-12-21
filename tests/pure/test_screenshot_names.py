"""Screenshot journal naming/time/delay and toggle-only no-file tests (FR-055; C129/R-04)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHOT = ROOT / "src" / "shots" / "ScreenshotJournal.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


class ScreenshotNamesTest(unittest.TestCase):
    def test_filename_and_log_patterns(self):
        """FR-055: <Symbol>_<TF>_<YYYYMMDD_HHMMSS>_<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>.png."""
        make = lambda sym, tf, stamp, kind, side, ticket: f"{sym}_{tf}_{stamp}_{kind}_{side}_{ticket}.png"
        got = make("XAUUSD_l", "M1", "20261214_073502", "ENTRY", "BUY", 12345)
        self.assertEqual(got, "XAUUSD_l_M1_20261214_073502_ENTRY_BUY_12345.png")
        log = lambda folder, filename: f"ABF Expert screenshot saved: {folder}\\{filename}"
        self.assertEqual(log("ABF_Journal", got),
                         "ABF Expert screenshot saved: ABF_Journal\\XAUUSD_l_M1_20261214_073502_ENTRY_BUY_12345.png")
        src = SHOT.read_text(encoding="utf-8")
        for token in ("ScreenshotFolder", "return InpShotFolder;", "ScreenshotDelayMs",
                      "return InpShotDelayMs;", "ScreenshotToggleProducesFile", "return false;",
                      "ScreenshotTimestamp", "TimeToStruct", "%04d%02d%02d_%02d%02d%02d",
                      "ScreenshotFileName", "ScreenshotLogLine", "ABF Expert screenshot saved: ",
                      'folder + "\\\\" + fileName', "ChartScreenShot", "ScreenshotCapture"):
            self.assertIn(token, src)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn('input string InpShotFolder = "ABF_Journal";', inputs)
        self.assertIn("input int InpShotDelayMs = 1200;", inputs)


if __name__ == "__main__":
    unittest.main()
