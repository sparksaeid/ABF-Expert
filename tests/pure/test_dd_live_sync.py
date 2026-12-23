"""Live DD overlay refresh and initial-balance sync contract tests (FR-029; owner Q-016/ADR-0005)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DD = ROOT / "src" / "risk" / "DrawdownOverlay.mqh"
RT = ROOT / "src" / "engine" / "Runtime.mqh"
PERSIST = ROOT / "src" / "engine" / "RuntimePersist.mqh"


def adopt_reference(own, day, ref, has_ref):
    if not has_ref or own <= 0 or day <= 0 or ref <= 0:
        return False
    if abs(ref - own) < 0.005:
        return False
    return abs(own - day) < 0.005


def resolve(own_exists, own, ref_exists, ref, input_hint, balance, magic, day):
    if not own_exists:
        if input_hint > 0:
            return input_hint, True
        if magic != 990011 and ref_exists and ref > 0:
            return ref, True
        return balance, True
    if magic != 990011 and adopt_reference(own, day, ref, ref_exists):
        return ref, True
    return own, False


class DdLiveSyncTest(unittest.TestCase):
    def test_reference_initbal_adoption_rules(self):
        """Q-016: adopt reference initbal only when clone key is auto-seeded to day balance."""
        self.assertTrue(adopt_reference(19.24, 19.24, 1090.0, True))
        self.assertFalse(adopt_reference(1090.0, 19.24, 1090.0, True))
        self.assertFalse(adopt_reference(15.0, 19.24, 1090.0, True))
        self.assertFalse(adopt_reference(19.24, 19.24, 1090.0, False))
        self.assertFalse(adopt_reference(19.24, 19.24, 0.0, True))
        self.assertFalse(adopt_reference(0.0, 19.24, 1090.0, True))
        self.assertFalse(adopt_reference(19.24, 0.0, 1090.0, True))

    def test_seed_and_resolve_priority(self):
        """Q-016: missing key seeds input/ref/balance; existing manual or migrated value is kept."""
        self.assertEqual(resolve(False, 0, True, 1090.0, 500.0, 20.0, 990012, 19.24),
                         (500.0, True))
        self.assertEqual(resolve(False, 0, True, 1090.0, 0.0, 20.0, 990012, 19.24),
                         (1090.0, True))
        self.assertEqual(resolve(False, 0, False, 0.0, 0.0, 20.0, 990012, 19.24),
                         (20.0, True))
        self.assertEqual(resolve(True, 19.24, True, 1090.0, 0.0, 20.0, 990012, 19.24),
                         (1090.0, True))
        self.assertEqual(resolve(True, 1090.0, True, 1090.0, 0.0, 20.0, 990012, 19.24),
                         (1090.0, False))
        self.assertEqual(resolve(True, 15.0, True, 1090.0, 0.0, 20.0, 990012, 19.24),
                         (15.0, False))
        self.assertEqual(resolve(True, 19.24, True, 1090.0, 0.0, 20.0, 990011, 19.24),
                         (19.24, False))
        self.assertEqual(resolve(True, 19.24, False, 0.0, 0.0, 20.0, 990012, 19.24),
                         (19.24, False))

    def test_mql5_live_dd_refresh_and_readonly_reference_contract(self):
        """FR-029/Q-016: DD recalculates on tick+timer; reference initbal key is read-only."""
        dd = DD.read_text(encoding="utf-8")
        for token in ("DdShouldAdoptReferenceInitBal", "DdSeedInitialBalance",
                      "DdResolveInitialBalance", "StateAccountInitBalanceKey(account, 990011)",
                      "StateSetDouble(ownKey, own)", "GlobalVariableGet(refKey)",
                      "if(magic != 990011)", "return MathAbs(ownInitBal - dayBalance) < 0.005;"):
            self.assertIn(token, dd)
        self.assertNotIn("StateSetDouble(refKey", dd)
        self.assertLessEqual(len(dd.splitlines()), 300)
        rt = RT.read_text(encoding="utf-8")
        for token in ("datetime RtServerNow()", "TimeTradeServer()", "double RtRefreshDdState()",
                      "DdUpdateDayBalance(account, dayKey, balance, dayBal, storedKey);",
                      "DdResolveInitialBalance(account, InpMagic, dayBal, initChanged);",
                      'RtSetTextIfPresent("PPUI_EDIT_INITBAL", DoubleToString(initBal, 2));',
                      "double total = TotalDdPercent(equity, initBal);",
                      "double daily = DailyDdPercent(equity, dayBal);"):
            self.assertIn(token, rt)
        tick = rt[rt.index("void RtRuntimeTick()"):rt.index("void RtRuntimeTimer()")]
        self.assertIn("double daily = RtRefreshDdState();", tick)
        timer = rt[rt.index("void RtRuntimeTimer()"):rt.index("void RtHandleTradeTransaction")]
        self.assertIn("RtRefreshDdState();", timer)
        self.assertIn("RtTradeUiSync();", timer)
        self.assertLessEqual(len(rt.splitlines()), 300)
        persist = PERSIST.read_text(encoding="utf-8")
        self.assertIn("DdSeedInitialBalance(account, InpMagic, AccountInfoDouble(ACCOUNT_BALANCE))", persist)


if __name__ == "__main__":
    unittest.main()
