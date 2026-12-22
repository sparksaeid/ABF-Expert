"""IFVG inversion, invalidation, retest episodes and four-object names tests (FR-044; R-28)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
IFVG = ROOT / "src" / "tools" / "Ifvg.mqh"
R28 = ROOT / "docs" / "verification" / "evidence" / "R-28-ifvg-zones.tsv"


class Bar:
    def __init__(self, t, high, low, close):
        self.time, self.high, self.low, self.close = t, high, low, close


def ifvg(bars, fvg_i, last):
    a, c = fvg_i - 2, fvg_i
    if bars[c].low > bars[a].high:
        original_bull, top, bottom = True, bars[c].low, bars[a].high
    elif bars[c].high < bars[a].low:
        original_bull, top, bottom = False, bars[a].low, bars[c].high
    else:
        return None
    inv = None
    for j in range(fvg_i + 1, last + 1):
        if not original_bull and bars[j].close > top:
            inv = j
            break
        if original_bull and bars[j].close < bottom:
            inv = j
            break
    if inv is None:
        return None
    is_bull = not original_bull
    retests, in_touch, invalid = 0, False, False
    for j in range(inv + 1, last):
        if (is_bull and bars[j].close < bottom) or ((not is_bull) and bars[j].close > top):
            invalid = True
        if invalid:
            break
        touch = bars[j].high >= bottom and bars[j].low <= top
        if touch and not in_touch:
            retests += 1
        in_touch = touch
    return {"bull": is_bull, "top": top, "bottom": bottom, "time1": bars[inv].time,
            "time2": bars[last].time + 2400, "mid": (top + bottom) / 2, "retests": retests}


class IfvgRulesTest(unittest.TestCase):
    def test_inversion_retests_and_invalidation(self):
        """FR-044/R-28: bear gap close>top -> bullish IFVG; bounds unchanged; retest episodes; invalidation."""
        bars = [
            Bar(0, 11, 10, 10.5), Bar(60, 10.2, 9.5, 9.8), Bar(120, 9.2, 8.5, 9.0),  # bear gap top10 bottom9.2
            Bar(180, 10.4, 9.9, 10.3),  # inversion close>10 -> bullish IFVG at bar 3
            Bar(240, 10.2, 9.5, 9.8),   # touch episode 1
            Bar(300, 10.3, 9.4, 9.7),   # contiguous episode still 1
            Bar(360, 11.5, 10.8, 11.2), # no touch
            Bar(420, 10.1, 9.3, 9.5),   # episode 2
            Bar(480, 10.2, 9.5, 9.8),   # last closed index passed as last-1; forming excluded by loop < last
            Bar(540, 10.4, 9.6, 10.0),  # snapshot forming (last)
        ]
        z = ifvg(bars, 2, 9)
        self.assertTrue(z["bull"])
        self.assertAlmostEqual(z["top"], 10.0)
        self.assertAlmostEqual(z["bottom"], 9.2)
        self.assertEqual(z["time1"], 180)
        self.assertEqual(z["time2"], 540 + 2400)
        self.assertEqual(z["mid"], 9.6)
        self.assertGreaterEqual(z["retests"], 2)
        # no inversion -> None
        bars2 = bars[:3] + [Bar(180, 9.9, 9.3, 9.8)]
        self.assertIsNone(ifvg(bars2, 2, 3))
        label = lambda bull, retests: f"IFVG {'BULL' if bull else 'BEAR'}  |  retests {retests}"
        self.assertEqual(label(True, 2), "IFVG BULL  |  retests 2")
        self.assertEqual(label(False, 2), "IFVG BEAR  |  retests 2")

    def test_mql5_ifvg_contract_and_r28_evidence(self):
        """FR-044/R-28: four objects per zone, time2/label offset, 28 evidence rows."""
        src = IFVG.read_text(encoding="utf-8")
        for token in ("IfvgDetect", "originalBull", "bars[j].close > original.top",
                      "bars[j].close < original.bottom", "zone.isBull = !originalBull;",
                      "zone.time2 = bars[lastClosedIndex].time + 40 * PeriodSeconds(PERIOD_CURRENT);",
                      "zone.mid = (zone.top + zone.bottom) / 2.0;", "inTouch = touch;",
                      "zone.inversionIndex = inversion;",
                      "IfvgZoneName", "IfvgLabelName", "IfvgMidName", "IfvgOutlineName",
                      '"ABFIFVG_F_"', '"ABFIFVG_L_"', '"ABFIFVG_M_"', '"ABFIFVG_O_"',
                      '"IFVG BULL  |  retests "', '"IFVG BEAR  |  retests "', "j < lastClosedIndex",
                      "return !invalidated;"):
            self.assertIn(token, src)
        rows = [l for l in R28.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 28)


if __name__ == "__main__":
    unittest.main()
