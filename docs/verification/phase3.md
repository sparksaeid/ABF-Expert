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
