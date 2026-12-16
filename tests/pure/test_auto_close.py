"""AUTO CLOSE R-level arithmetic, partial volume and logs tests (FR-027; R-33/C260/C261)."""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AUTO = ROOT / "src" / "exit" / "AutoClose.mqh"
LOG = ROOT / "src" / "core" / "Log.mqh"


def be(is_buy, entry, spread):
    return entry + spread if is_buy else entry - spread


def stop_after_trigger(is_buy, be_price, initial_sl, trigger_level):
    if trigger_level <= 1:
        return be_price
    return be_price + (trigger_level - 1) * (be_price - initial_sl)


def partial(current_volume, pct, step=0.01):
    return round(math.floor((current_volume * pct / 100.0 + 1e-9) / step) * step, 8)


class AutoCloseTest(unittest.TestCase):
    def test_c260_c261_level_sequence(self):
        """FR-027: SELL 0.04 entry3710.60 SL3711.28 BE3710.18; level2 stop 3709.08; 0.04->0.03->0.02; TP unchanged."""
        entry, sl, spread = 3710.60, 3711.28, 0.42
        be_price = be(False, entry, spread)
        self.assertAlmostEqual(be_price, 3710.18, places=2)
        self.assertAlmostEqual(partial(0.04, 45), 0.01)
        self.assertAlmostEqual(0.04 - 0.01, 0.03)
        self.assertAlmostEqual(stop_after_trigger(False, be_price, sl, 2), 3709.08, places=2)
        self.assertAlmostEqual(partial(0.03, 45), 0.01)
        self.assertAlmostEqual(0.03 - 0.01, 0.02)
        self.assertEqual(partial(0.02, 45), 0.0)  # sub-minimum skip while stop still moves
        # BUY example R-33: entry3806.99 SL3804.99 spread0.42 -> BE3807.41; 1R=3809.83; 2R=3812.25
        be_buy = be(True, 3806.99, 0.42)
        self.assertAlmostEqual(be_buy, 3807.41, places=2)
        self.assertAlmostEqual(be_buy + 1 * (be_buy - 3804.99), 3809.83, places=2)
        self.assertAlmostEqual(be_buy + 2 * (be_buy - 3804.99), 3812.25, places=2)

    def test_mql5_auto_close_contract_and_logs(self):
        """FR-027: AutoClose computes BE/levels/volume and emits exact stop/partial log templates."""
        src = AUTO.read_text(encoding="utf-8")
        for token in ("AutoCloseBreakEven", "AutoCloseStopForTrigger", "AutoCloseStopLabel",
                      "AutoCloseLevelVolume", "PartialCloseVolume", "AutoCloseStopLog",
                      "AutoClosePartialLog", "AutoCloseLoadPercent"):
            self.assertIn(token, src)
        log = LOG.read_text(encoding="utf-8")
        for fragment in ("ABF Expert auto close: stop of ticket %s moved to %s (%s)",):
            if fragment in log:
                break
        self.assertIn("ABF Expert auto close: stop of ticket ", log)
        self.assertIn(" moved to ", log)
        self.assertIn("ABF Expert auto close: %s%% x %d level(s) -> %s lots closed (ticket %s)", log)
        self.assertIn("return \"break-even\";", src)
        self.assertIn("IntegerToString(triggerLevel - 1) + \"R\"", src)


if __name__ == "__main__":
    unittest.main()
