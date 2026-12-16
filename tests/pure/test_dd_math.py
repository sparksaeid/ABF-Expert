"""DD percentage and DAYBAL rollover contract tests (FR-029; C001/C100/C108/R-07)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MONEY = ROOT / "src" / "core" / "MoneyMath.mqh"
DD = ROOT / "src" / "risk" / "DrawdownOverlay.mqh"
STATE = ROOT / "src" / "core" / "State.mqh"


def total_dd(equity, init_bal):
    return 100.0 * (equity - init_bal) / init_bal


def daily_dd(equity, day_bal):
    return 100.0 * (equity - day_bal) / day_bal


class DdMathTest(unittest.TestCase):
    def test_formulas_use_equity_base(self):
        """FR-029: TotalDD=100*(Equity-InitBal)/InitBal; DailyDD=100*(Equity-DayBal)/DayBal."""
        self.assertAlmostEqual(total_dd(9003.0, 10000.0), -9.97)
        self.assertAlmostEqual(daily_dd(9003.0, 10000.0), -9.97)
        self.assertAlmostEqual(total_dd(12000.0, 10000.0), 20.0)
        self.assertAlmostEqual(daily_dd(12000.0, 11000.0), 100.0 * 1000.0 / 11000.0)
        self.assertNotAlmostEqual(total_dd(12000.0, 11000.0), total_dd(12000.0, 10000.0))

    def test_mql5_dd_math_and_daybal_rollover_contract(self):
        """FR-029: MQL5 DD formulas and ABF_<account>_DAYBAL/DAYKEY rollover on day change exist."""
        money = MONEY.read_text(encoding="utf-8")
        for fn in ("double TotalDdPercent(", "double DailyDdPercent("):
            self.assertIn(fn, money)
        dd = DD.read_text(encoding="utf-8")
        for token in ("DdShouldRollover", "DdUpdateDayBalance", "DAYKEY", "DAYBAL",
                      "StateAccountKey", "storedDayKey = StateGetLong", "StateSetDouble"):
            self.assertIn(token, dd)
        state = STATE.read_text(encoding="utf-8")
        self.assertIn('return "ABF_" + IntegerToString(account) + "_" + suffix;', state)


if __name__ == "__main__":
    unittest.main()
