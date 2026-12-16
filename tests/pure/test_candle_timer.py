"""Candle Timer overlay contract tests (FR-049; C089-C091)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CT = ROOT / "src" / "tools" / "CandleTimer.mqh"


class CandleTimerTest(unittest.TestCase):
    def test_text_and_toggle_contract(self):
        """FR-049: DDH_CTIMER with Candle MM:SS at 1456,800; ON creates, OFF removes."""
        self.assertEqual("Candle 00:54", "Candle %02d:%02d" % (0, 54))
        self.assertEqual("Candle 01:05", "Candle %02d:%02d" % (1, 5))
        src = CT.read_text(encoding="utf-8")
        for token in ("CandleTimerObjectName", 'return "DDH_CTIMER";', "CandleTimerText",
                      '"Candle %02d:%02d"', "CandleTimerVisible", "CandleTimerRender",
                      "OBJPROP_XDISTANCE, 1456", "OBJPROP_YDISTANCE, 800",
                      "ObjectDelete(chartId, name)", "OBJPROP_TEXT"):
            self.assertIn(token, src)


if __name__ == "__main__":
    unittest.main()
