# Verification — Phase 3 chart tools (features 009–010…)

- Date: 2026-12-16 · Tier: T3 · Source: `docs/source/SRS.md` v3.13

## Feature 009 — chart-tools common rules (T-009-01…04)

- Added `src/tools/ToolBase.mqh` (ToolBar struct, active/inactive button colors 7457838/4471351, H1 sub-button labels `H4/D1/W1/-`, strict fractal/ATR helpers), `src/tools/ToolNaming.mqh` (EMA/FIB/POC slots 0..4, TFC slots 0..3 no current slot, TF names), `src/objects/ObjectVisibility.mqh` (exact 17-prefix R-15 list, visibility toggle via OBJPROP_TIMEFRAMES), `src/tools/ToolRegistry.mqh` (17 built-in registrations, prefix cleanup, synchronous button click, new-bar refresh check); `PanelControls.mqh` adds active button color apply.
- Added `tests/pure/test_tool_naming.py`, `tests/pure/test_tool_registry.py`; total pure tests now 90 pass.
- MetaEditor temp-wrapper compile: `Result: 0 errors, 0 warnings`; source policy scans 34 MQL5 files clean (no `ABFKA`; panel/DDH non-tool objects excluded from OBJECTS).
- FR-038 immediate toggling applied (no timer/deferred handler in registry); synthetic-click lag documented as harness artifact. Runtime MT5 fixture diff pairs C025–C108/C001–C003/C014/C130 remain pending release-gate capture evidence.

## Feature 010 — core chart tools (T-010-01…05)

- Added `TrendlineFit.mqh`/`Trendlines.mqh` (strict ±3 pivot helpers, age<140, ATR tolerance factors .20/.16/.15, touch window 220, row-label formatting, InpTLShowTouches), `Ema.mqh` (5 periods, 5*bars+5 objects, 7-object box, names), `FibonacciLevels.mqh`/`Fibonacci.mqh` (7 ratios high->low, golden zone .618–.786, 16 objects/slot, swing wing InpFibSwing), `PocBins.mqh`/`Poc.mqh` (equal volume-bin attribution, exact price formula, slot labels/colors), `HigherTfCandles.mqh` (3 objects/candle triplets, slots 0..3, label no-op, gap/opacity inputs).
- Added 5 pure contract test files (`test_trendlines_fit/ema_names/fib_swing/poc_bins/tfc_objects.py`); total pure tests now 100 pass; compile wrapper 0 errors/0 warnings; source policy 42 MQL5 files clean.
- Evidence discrepancy Q-006 recorded: R-25 TSV has 49/50 exact anchors (C003 race explained) and 50 non-empty labels vs SRS 50/50 & 48/48 wording; tests assert actual TSV and SRS archive stays immutable.
- Evidence limit: contract/compile only; runtime MT5 fixture traces C025–C074/C109–C118/R-18/R-25/R-26 remain pending owner-present MT5 parity capture (available per owner).

## Feature 011 — FVG / IFVG (T-011-01…04)

- Added `src/tools/Fvg.mqh` (M1 3-bar bull/bear gap detection/bounds/time1/time2, fill ratio/state cutoffs Fresh<=0/Tested<=0.8616/Partially at bounded 0.9 cutoff/removed>=1, zone/label/DASH names, build 6380/6410 label spacing, tooltip template), `src/tools/FvgScore.mqh` (exact R-27b V formula 20-bar ratio/base/bonus capped25, grade A iff C>=12 & S>=15, total sum, explicit bounded D/C/S proxies/residual declaration), `src/tools/Ifvg.mqh` (opposite FVG inversion first close crossing far side, bounds unchanged, invalidation close back beyond original side, contiguous retest episodes excluding forming bar, 4 object names/label text/time2).
- Added `tests/parity/bounded_residuals.json` (FVG D/C/S/filter/DASH + OB/trendline/RSI/R-36 residuals tracked as bounded/non-parity) and 4 pure test files (`test_fvg_rules/fvg_score/fvg_display/ifvg_rules.py`); total pure tests now 107 pass.
- MetaEditor temp-wrapper compile: `Result: 0 errors, 0 warnings`; source policy scans 45 MQL5 files clean; redaction tree 253 files clean.
- Evidence limit: contract/compile only; exact D/C/S formulas, residual display filter and DASH numeric value stay bounded per R-27/R-28; runtime MT5 fixture traces C075–C078/C077/R-27/R-27b/R-28 remain pending.

## Features 012–015 — price-action tools (T-012-01…T-015-03)

- Added `StructureMath.mqh`/`Structure.mqh` (strict ±5 pivot first-close break, BOS continues/CHoCH flips running trend, initial pool bearish, exact line/text names/styles/colors 4536050/8493320 and text case).
- Added `OrderBlock.mqh`/`OrderBlockScore.mqh` (FM_OB_MT5 ZONE/MID/TEXT, MID=(top+bottom)/2, FRESH/TOUCHED xN/BROKEN, member invariants fractal/gap>=11/anchor->break<=24, combined union/earliest/additive touches, bounded score/grade/selection residual).
- Added `SupplyDemandMath.mqh`/`SupplyDemand.mqh` (strong-mother gates, grade A/B bounds/out tolerance, confirmation .45 ATR, 8 TF slots, ABFZ_O/R/T names, exact label/tooltip patterns).
- Added `RsiMath.mqh`/`RsiDivergence.mqh` (Wilder RSI14, strict ±5 pivots, bear/bull triplets, 3 base + optional 5 window objects, exact names/text/colors, bounded recency window).
- Added 5 pure test files (`test_structure_rules/ob_rules/sd_rules/rsi_math` plus existing names); total pure tests now 115 pass; compile wrapper 0/0; source policy 53 MQL5 files clean.
- Evidence limit: contract/compile only + bounded residual register; runtime fixture parity R-20/R-22/R-29/R-30/R-35 and captures C079–C088/C106/C107 remain pending owner-present MT5 evidence.

## Features 016–017 — overlays: timer, key levels, sessions, Ichimoku (T-016-01…T-017-03)

- Added `CandleTimer.mqh` (`DDH_CTIMER`, `Candle MM:SS`, x1456/y800, per-second text helper, create/delete toggle), `KeyLevelsData.mqh`/`KeyLevels.mqh` (M1 0; H1 5+5; H4 8+6 merged; D1 8+5 merged; styles/colors 31671/8222311/9456261/11564591; ABFKL names, no ABFKA), `Sessions.mqh` + `TimeMath.mqh` (39 bands offsets -3..+9, 3 colors, December offsets -420/+120/+420, DST close -60, Tokyo open shift, countdown threshold/format).
- Added `IchimokuMath.mqh`/`Ichimoku.mqh` (Ichimoku mid/span A/chikou, per-channel rounded cloud color blend, base 652 / spans 176/76 / chikou 124/24 counts, exact object names, hide/option inputs, malformed C102 CB exclusion note).
- Added 5 pure test files (`test_candle_timer/key_levels/sessions/session_countdown/ichimoku.py`); total pure tests now 123 pass; compile wrapper 0/0; source policy scans 59 MQL5 files clean.
- Evidence limit: contract/compile only; runtime fixture parity R-19/R-23/R-24 and captures C089–C105/C119–C122/C130/C131 remain pending owner-present MT5 evidence.
