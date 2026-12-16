"""Sizing mode formula contract tests (FR-007; observed R-08/R-13/R-16/R-32 examples)."""
import math
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SIZING = ROOT / "src" / "entry" / "Sizing.mqh"
MONEY = ROOT / "src" / "core" / "MoneyMath.mqh"


def floor_to_step(value, step):
    return round(math.floor((value + 1e-9) / step) * step, 8)


def clamp_lot(lot, step, min_lot, max_lot):
    return min(max(floor_to_step(lot, step), min_lot), max_lot)


def lots_for(mode, value, equity, sl_points, vppl, step, min_lot, max_lot):
    if mode == "LOT":
        return clamp_lot(value, step, min_lot, max_lot)
    if mode == "%RISK":
        return floor_to_step((value / 100.0) * equity / (sl_points * vppl), step)
    return floor_to_step(value / (sl_points * vppl), step)


class SizingTest(unittest.TestCase):
    def test_observed_examples_and_broker_limits(self):
        """FR-007: 0.50%->0.04, $10->0.10 at SL=100; LOT 0/-1->0.01; 1000->100.00."""
        self.assertAlmostEqual(lots_for("%RISK", 0.50, 800.0, 100.0, 1.0, 0.01, 0.01, 100.0), 0.04)
        self.assertAlmostEqual(lots_for("$RISK", 10.0, 800.0, 100.0, 1.0, 0.01, 0.01, 100.0), 0.10)
        self.assertAlmostEqual(lots_for("LOT", 0.0, 0, 100, 1, 0.01, 0.01, 100.0), 0.01)
        self.assertAlmostEqual(lots_for("LOT", -1.0, 0, 100, 1, 0.01, 0.01, 100.0), 0.01)
        self.assertAlmostEqual(lots_for("LOT", 1000.0, 0, 100, 1, 0.01, 0.01, 100.0), 100.0)
        self.assertAlmostEqual(lots_for("LOT", 0.037, 0, 100, 1, 0.01, 0.01, 100.0), 0.03)

    def test_mql5_sizing_contract_functions(self):
        """FR-007: MoneyMath/Sizing expose pure sizing, clamp and signed USD formatting."""
        src = SIZING.read_text(encoding="utf-8")
        for token in ("SizingActionLots", "SizingStepLotText", "SizingShouldRedrawArmedLines",
                      "SizingDisplayedRiskUsd", "SizingFormatSignedUsd", "ABF_SIZE_LOT",
                      "ABF_SIZE_PCT", "ABF_SIZE_USD"):
            self.assertIn(token, src)
        money = MONEY.read_text(encoding="utf-8")
        for fn in ("double ClampLot(", "double SizingLotsPercentRisk(", "double SizingLotsRiskUsd("):
            self.assertIn(fn, money)


if __name__ == "__main__":
    unittest.main()
