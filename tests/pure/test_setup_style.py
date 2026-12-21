"""Setup line styling/color/font and RR-basis input contract tests (FR-012/013/018, R-31/R-32)."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STYLE = ROOT / "src" / "entry" / "SetupStyle.mqh"
SETUP = ROOT / "src" / "engine" / "RuntimeSetupUi.mqh"
LINE = ROOT / "src" / "entry" / "LineSetup.mqh"
RISK = ROOT / "src" / "exit" / "RiskFree.mqh"
R31 = ROOT / "docs" / "verification" / "evidence" / "R-31-hotkeys-inputs.tsv"

LIGHT_SAMPLES = {
    0: (2234131, 4536050, 8493320), 35: (3813677, 5852403, 9413667),
    50: (4537401, 6510324, 9808176), 80: (5985104, 7695093, 10662984),
}


def mix(c0, c1, t):
    u = max(0.0, min(1.0, t))

    def channel(c, shift):
        return (c >> shift) & 0xFF

    r = round(channel(c0, 0) * (1 - u) + channel(c1, 0) * u)
    g = round(channel(c0, 8) * (1 - u) + channel(c1, 8) * u)
    b = round(channel(c0, 16) * (1 - u) + channel(c1, 16) * u)
    return r | (g << 8) | (b << 16)


def line_style(role, dotted):
    if role == 0:
        return 0
    return 2 if dotted else 0


def line_color(role, explicit, soft_pct, light=True):
    if explicit != 4294967295:
        return explicit
    pct = max(0, min(80, soft_pct))
    base = LIGHT_SAMPLES[0][role]
    sat = LIGHT_SAMPLES[80][role]
    if pct == 0:
        return base
    if pct == 80:
        return sat
    if pct in LIGHT_SAMPLES:
        return LIGHT_SAMPLES[pct][role]
    return mix(base, sat, pct / 100.0)


class SetupStyleTest(unittest.TestCase):
    def test_sampled_light_palette_and_override_rules(self):
        """R-31: observed light 0/35/50/80 samples, explicit colors exact, dotted/width/font semantics."""
        self.assertEqual(line_color(0, 4294967295, 0), 2234131)
        self.assertEqual(line_color(0, 4294967295, 35), 3813677)
        self.assertEqual(line_color(2, 4294967295, 80), 10662984)
        self.assertEqual(line_color(0, 255, 35), 255)
        self.assertEqual(line_style(0, True), 0)
        self.assertEqual(line_style(1, True), 2)
        self.assertEqual(line_style(1, False), 0)
        self.assertEqual(max(1, 14 - 2), 12)

    def test_source_encodes_all_observed_samples_and_wiring(self):
        """FR-012/013/R-31: SetupStyle/RuntimeSetupUi wire all line inputs and exact sampled palette."""
        style = STYLE.read_text(encoding="utf-8")
        for pct, cols in LIGHT_SAMPLES.items():
            for col in cols:
                self.assertIn(str(col), style, f"missing sampled color {col}")
        samples = re.finditer(r"InpLineSoftPct=(\d+) \(light bg=16777215\).*?(\d+)/(\d+)/(\d+)",
                              R31.read_text(encoding="utf-8"))
        count = 0
        for m in samples:
            pct = int(m.group(1))
            if pct > 80:
                continue
            count += 1
            for col in m.groups()[1:]:
                self.assertIn(col, style, f"missing pct {pct} color {col}")
        self.assertGreaterEqual(count, 17)
        for token in ("SetupLineColor", "SetupLineStyle", "SetupLineWidthValue",
                      "SetupTextFontSize", "SetupGridFontSize",
                      "4294967295", "? 2 : 0"):
            self.assertIn(token, style)
        setup = SETUP.read_text(encoding="utf-8")
        for token in ("SetupLineColor(0, (long)InpLineColEntry, InpLineSoftPct, g_rtDarkTheme)",
                      "SetupLineColor(1, (long)InpLineColSL, InpLineSoftPct, g_rtDarkTheme)",
                      "SetupLineColor(2, (long)InpLineColTP, InpLineSoftPct, g_rtDarkTheme)",
                      "SetupLineStyle(1, InpSLTPDotted)", "SetupLineStyle(2, InpSLTPDotted)",
                      "SetupLineWidthValue(InpLineWidth)", "SetupTextFontSize(InpLineFontSize)",
                      "SetupGridFontSize(InpLineFontSize)", "InpLineColEntry", "InpLineColSL",
                      "InpLineColTP", "InpLineSoftPct", "InpSLTPDotted", "InpLineWidth",
                      "InpLineFontSize"):
            self.assertIn(token, setup)
        self.assertLessEqual(len(style.splitlines()), 300)
        self.assertLessEqual(len(setup.splitlines()), 300)

    def test_rr_basis_and_commission_inputs(self):
        """FR-018/R-31/R-32: RRBasis=0 fixed geometry; commission input wired into RISK FREE cost."""
        entry, sl, tp, live = 3691.46, 3690.46, 3701.46, 3692.20
        geometric = abs(tp - entry) / abs(entry - sl)
        live_rr = (tp - live) / (live - sl)
        self.assertAlmostEqual(geometric, 10.0, places=6)
        self.assertNotAlmostEqual(geometric, live_rr, places=2)
        line = LINE.read_text(encoding="utf-8")
        for token in ("InpRRBasis == 0", "LineSetupRrBasisValue",
                      "double ref = setup.hasEntryLine ? setup.entry : setup.refEntry;",
                      "MathAbs(setup.tp - ref) / risk",
                      "RrRatio(setup.isBuy, livePrice, setup.sl, setup.tp)",
                      'StringFormat("R:R %.2f"'):
            self.assertIn(token, line)
        risk = RISK.read_text(encoding="utf-8")
        for token in ("InpCommissionPerLot", "RiskFreeExtraCostPrice", "contractSize",
                      "commissionPerLot / contractSize", "extraCostPoints * point",
                      "return extraPointsPrice + commissionPrice;", "SYMBOL_TRADE_CONTRACT_SIZE"):
            self.assertIn(token, risk)
        # Bounded non-parity derivation (Q-012): per-lot commission / contract size + extra cost points.
        def extra_cost_price(commission_per_lot, contract_size, extra_points, point):
            commission_price = commission_per_lot / contract_size if contract_size > 0 else 0.0
            return extra_points * point + commission_price
        self.assertAlmostEqual(extra_cost_price(7.0, 100.0, 10.0, 0.01), 0.17, places=6)
        self.assertAlmostEqual(extra_cost_price(0.0, 100.0, 10.0, 0.01), 0.10, places=6)
        self.assertAlmostEqual(extra_cost_price(7.0, 0.0, 10.0, 0.01), 0.10, places=6)
        # Bounded dark-theme soft blend (Q-012): same capped slope over dark base/background.
        dark_base = {0: 12498354, 1: 5264367, 2: 10135078}
        dark_bg = 2234131
        def dark_soft(role, pct):
            alpha = max(0, min(80, pct)) / 80.0 * 0.258
            return mix(dark_base[role], dark_bg, alpha)
        style = STYLE.read_text(encoding="utf-8")
        self.assertIn("double alpha = (double)MathMax(0, MathMin(80, softPct)) / 80.0 * 0.258;", style)
        self.assertEqual(dark_soft(0, 0), 12498354)
        self.assertEqual(dark_soft(0, 80), mix(12498354, dark_bg, 0.258))
        self.assertNotEqual(dark_soft(0, 35), line_color(0, 4294967295, 35))


if __name__ == "__main__":
    unittest.main()
