# Plan 010 — Core chart tools: Trendlines, EMA, Fibonacci, POC and higher-TF candles

**Spec:** `specs/010-chart-tools-levels/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
One small module per tool plus tiny pure math helpers for trendline/pivot, Fibonacci swing and POC bins; reuse ToolRegistry/Base lifecycle and naming. No cross-tool shared state.

## Interfaces and contracts
- `Trendlines.Draw(enabledTfs)` uses closed bars (drop forming), strict ±3 pivots, age<140, linear bar-index evaluation, ATR14 tolerance, max-touch selection (ties recent anchor2/oldest anchor1).
- `Ema.Draw(tf,slot)` builds per-bar segments + end labels + movable `ABFEMB_*` box; group draws current TF, sub-button draws all five EMAs of that TF.
- `Fibonacci.Draw(tf,slot)` strict ±8 pivots, latest confirmed opposite pair, seven level lines/texts/legend/zone, `InpFibExtendBars` extension.
- `Poc.Draw(tf,slot)` window `InpPOCBins`/bars, volume-bin split, exact colors/labels; `HigherTfCandles.Draw(slot)` triplets B/L/U.

## Files and modules
- `src/tools/Trendlines.mqh`, `TrendlineFit.mqh` — trendline detection/fit/render
- `src/tools/Ema.mqh` — EMA segments/labels/movable box
- `src/tools/Fibonacci.mqh`, `FibonacciLevels.mqh` — swing/levels/zone/render
- `src/tools/Poc.mqh`, `PocBins.mqh` — POC bins/attribution/render
- `src/tools/HigherTfCandles.mqh` — higher-TF candle triplets

## Data and persistence notes
- Tools redraw on new chart bar and toggle-on; tool state persists via FR-058 keys; fixtures use sanitized evidence TSVs/bars.

## Fixture tolerances
- Default FR-TST-001 tolerances; colors/fonts/styles/names/counts exact against fixture TSVs.
- Trendlines R-25: exact touches 50/50, anchors 50/50 allowing C003 closed-bar race, labels 48/48; ATR tolerance factors bounded intervals recorded, not exact extrapolation.
- Fibonacci R-18: endpoints equal last confirmed ±8-bar opposite fractal pair on M1/M5/M15/M30/H1; 16 objects/slot; extend changes line length only.
- POC R-26: exact 30/30 prices/objects/colors; `InpPOCBins`/bars variation matches C115/C116. EMA/TFC counts match 1505/320/30→10 object evidence.

## Risks and mitigations
- Closed-bar race (forming bar included) → explicitly exclude forming bar; record C003 49/50 snapshot artifact tolerance.
- Bins/rounding drift → pure Python tests on R-26 fixture rows before MQL5 mapping.
- Slot naming drift → reuse ToolNaming tests; count/name exact fixture diff per tool.
- Scope sprawl in large tool files → split pure math/render per module under 300 lines.

## Test strategy
- `python -m unittest tests.pure.test_trendlines_fit tests.pure.test_fib_swing tests.pure.test_poc_bins`
- Fixture diff per tool C025–C074/C109–C118 + evidence TSVs R-25/R-18/R-26.

## Decisions and open items
- Trendline feasibility bounds kept as documented tolerance intervals; no exactness claim beyond cited fixtures.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.

- Live 2026-12-22 H1 trendlines: `ToolTrendlineTouchCount` uses the last 198 closed bars; `RtTrendlinePairValid` wick overshoot limit is 1x tolerance; `ToolTrendlineBetter` tie-breaks by most recent anchor2 then higher anchor1 price. Live H1 R/H4 R/D1 R/W1 R/W1 S anchors, touch counts and row labels match reference exactly.
- Live 2026-12-22 H1 EMA: `RtToolDrawEmaSlot` seeds custom EMA from oldest loaded close over `sourceBars + 1609` bars, draws last `InpEMABars` transitions on slot0, and for higher slots draws `ceil(InpEMABars * PeriodSeconds(chartTF)/PeriodSeconds(tf)) + 3` target bars with live tail, prefixes higher slot labels `<TF> <period>`, and indexes colors by slot; trendline colors/width also index by slot.

- Live 2026-12-22 FIB/POC: lines/labels/zone end at current chart bar + InpFibExtendBars*PeriodSeconds(PERIOD_CURRENT); FIB role-based soft/legend/zone colors via `ThemeBlendColor` (light 15/35/80%, dark 55/60/86%); zone is the 0.618?0.786 level rectangle; higher-slot labels prefix TF; POC time2 uses current chart bar + InpFibExtendBars chart-TF periods.
- Live 2026-12-22 trendlines: row labels are emitted for every active trendline slot (not only slot0) and removed when any trendline slot is disabled.
