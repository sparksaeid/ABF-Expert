"""Partial close volume rounding/skip and log template tests (FR-022; R-10/C152/C153)."""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PARTIAL = ROOT / "src" / "exit" / "PartialClose.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


def floor_step(value, step):
    return round(math.floor((value + 1e-9) / step) * step, 8)


def target(volume, pct, step=0.01):
    return floor_step(volume * pct / 100.0, step)


def skip(target_vol, min_vol=0.01):
    return target_vol < min_vol or target_vol <= 0.0


class PartialVolumeTest(unittest.TestCase):
    def test_observed_volume_sequence_and_skip_rule(self):
        """FR-022: 0.04*25%->0.01; 0.03*75%->0.02; 0.01*25%->skip; 100% closes remainder."""
        self.assertAlmostEqual(target(0.04, 25), 0.01)
        self.assertAlmostEqual(target(0.03, 75), 0.02)
        self.assertAlmostEqual(target(0.01, 25), 0.0)
        self.assertTrue(skip(target(0.01, 25)))
        self.assertAlmostEqual(target(0.01, 100), 0.01)
        self.assertFalse(skip(target(0.01, 100)))
        self.assertAlmostEqual(target(0.04, 50), 0.02)

    def test_mql5_partial_contract_and_templates(self):
        """FR-022: PartialClose calls order gateway and emits exact closed/skip templates."""
        src = PARTIAL.read_text(encoding="utf-8")
        for token in ("PartialCloseTargetVolume", "PartialCloseVolume", "PartialCloseShouldSkip",
                      "PartialCloseApply", "OrderGatewayClosePartial", "LogPartialClosed",
                      "LogPartialSkippedBelowMinimum", "POSITION_MAGIC", "POSITION_SYMBOL"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert: closed %d%% on %d position(s).",
                         "ABF Expert: %d position(s) skipped (below broker's minimum volume step, or not owned by this EA)."):
            self.assertIn(fragment, log)


if __name__ == "__main__":
    unittest.main()
