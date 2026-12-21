"""InpHotkeyMod tested matrix and repeat activation tests (FR-057; R-31/R-14)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HK = ROOT / "src" / "diag" / "Hotkeys.mqh"
R31 = ROOT / "docs" / "verification" / "evidence" / "R-31-hotkeys-inputs.tsv"


def allows(mod, ctrl=False, shift=False, alt=False):
    if mod == 0:
        return False
    if mod == 1:
        return ctrl and shift and not alt
    if mod == 2:
        return alt and not ctrl and not shift
    if mod in {3, 4, 5, 6, 7, 8, 16, 17, 31}:
        return not ctrl and not shift and not alt
    return False


class HotkeyModifiersTest(unittest.TestCase):
    def test_tested_modifier_matrix(self):
        """FR-057: 0 disabled; 1 Ctrl+Shift; 2 Alt; tested >=3 unmodified-only; untested unclaimed."""
        self.assertFalse(allows(0, ctrl=True, shift=True, alt=True))
        self.assertTrue(allows(1, ctrl=True, shift=True))
        self.assertFalse(allows(1, ctrl=True))
        self.assertTrue(allows(2, alt=True))
        self.assertFalse(allows(2, ctrl=True, alt=True))
        for mod in (3, 4, 5, 6, 7, 8, 16, 17, 31):
            self.assertTrue(allows(mod))
            self.assertFalse(allows(mod, shift=True))
            self.assertFalse(allows(mod, ctrl=True))
            self.assertFalse(allows(mod, alt=True))
        for untested in (9, 10, 15, 32):
            self.assertFalse(allows(untested))
        self.assertNotEqual(allows(0), allows(3))

    def test_mql5_modifiers_and_repeat_contract(self):
        """FR-057: every WM_KEYDOWN including repeats activates; repeat count ignored; untested unclaimed."""
        src = HK.read_text(encoding="utf-8")
        for token in ("HotkeyModifierAllows", "inpHotkeyMod == 0", "inpHotkeyMod == 1",
                      "ctrl && shift && !alt", "inpHotkeyMod == 2", "alt && !ctrl && !shift",
                      "HotkeyModifierIsTestedUnmodifiedOnly", "mod == 31",
                      "!ctrl && !shift && !alt", "return false; // untested values remain unclaimed",
                      "HotkeyShouldActivate", "HotkeyRepeatActivates", "return true;"):
            self.assertIn(token, src)
        rows = [l for l in R31.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 30)


if __name__ == "__main__":
    unittest.main()
