# Tasks 010 — Core chart tools: Trendlines, EMA, Fibonacci, POC and higher-TF candles

**Spec:** `specs/010-chart-tools-levels/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?05 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-010-01 - Implement strict ±3 pivot trendlines and ATR tolerance selection
- **Status**: done 2026-12-16
- **Goal**: Fit resistance/support lines with closed bars, pivot age/anchors, bar-index linear evaluation, wick/close overshoot bounds, ATR14 touch counting and selection/tie rules; render rays and optional row labels.
- **Files**: `src/tools/Trendlines.mqh`, `src/tools/TrendlineFit.mqh`, `tests/pure/test_trendlines_fit.py`, `docs/verification/evidence/R-25-trendlines-fit.tsv`
- **Acceptance**: R-25 50/50 touch counts/anchors (C003 race noted), 48/48 labels; InpTLShowTouches=false omits row labels (C117/C118); styles TF names exact.
- **Test**: `python -m unittest tests.pure.test_trendlines_fit` + fixture diff C025–C034/C117/C118
- **Requirements**: FR-039
- **Depends**: none
- **Parallel**: no

### T-010-02 - Implement EMA group/sub-button segments, labels and movable box
- **Status**: done 2026-12-16
- **Goal**: Draw five EMA segment series + labels + 7-object movable box on current TF; sub-button draws all five EMAs of chosen TF; honor EMA1 changes and bar count.
- **Files**: `src/tools/Ema.mqh`, `tests/pure/test_ema_names.py`, `tests/fixtures/levels/`
- **Acceptance**: C035 1505 objects and C037 M5 all-five series match; C109/C110 EMA1 20→50 label update; colors from fixtures.
- **Test**: `python -m unittest tests.pure.test_ema_names` + fixture diff C035–C044/C109/C110
- **Requirements**: FR-040
- **Depends**: none
- **Parallel**: no

### T-010-03 - Implement Fibonacci levels, golden zone and ±8-bar swing
- **Status**: done 2026-12-16
- **Goal**: Select last confirmed opposite strict ±8-bar fractal pair, interpolate seven levels, golden zone .618–.786, legend and extend-bars behavior.
- **Files**: `src/tools/Fibonacci.mqh`, `src/tools/FibonacciLevels.mqh`, `tests/pure/test_fib_swing.py`
- **Acceptance**: 16 objects per slot; endpoints match R-18 across M1/M5/M15/M30/H1; C111 extend 25→100 changes extension only.
- **Test**: `python -m unittest tests.pure.test_fib_swing` + fixture diff C045–C054/C111/C112 + R-18 TSV
- **Requirements**: FR-041
- **Depends**: none
- **Parallel**: no

### T-010-04 - Implement POC volume-bin attribution and rendering
- **Status**: done 2026-12-16
- **Goal**: Compute window min/max/step, equal tick-volume split among covered integer bins, argmax POC price rounded to 2 decimals; render line+label per slot with exact styles/colors.
- **Files**: `src/tools/Poc.mqh`, `src/tools/PocBins.mqh`, `tests/pure/test_poc_bins.py`
- **Acceptance**: R-26 30/30 prices/objects/geometry/colors match; C115/C116 bars/bins variation changes POC correctly; slots 0..4 names/colors exact.
- **Test**: `python -m unittest tests.pure.test_poc_bins` + fixture diff C055–C064/C115/C116 + R-26 TSV
- **Requirements**: FR-042
- **Depends**: none
- **Parallel**: no

### T-010-05 - Implement higher-TF candle triplets overlays
- **Status**: done 2026-12-16
- **Goal**: Render last `InpTFCandleCount` candles of selected TF as B/L/U triplets with gap/opacity from inputs; keep group row label a no-op; no current-TF slot.
- **Files**: `src/tools/HigherTfCandles.mqh`, `tests/pure/test_tfc_objects.py`
- **Acceptance**: C065–C074 objects match; C113 count 30→10 yields 30 objects; slots 0..3 map M5/M15/M30/H1; label click no-op.
- **Test**: `python -m unittest tests.pure.test_tfc_objects` + fixture diff C065–C074/C113/C114
- **Requirements**: FR-043
- **Depends**: none
- **Parallel**: no

### T-010-06 - Match live higher-TF EMA window, labels and slot colors
- **Status**: done 2026-12-22
- **Goal**: Clip higher-TF EMA segments to target bars at/after the current-TF `InpEMABars` window, append live tail to current chart bar time, prefix higher-slot labels `<TF> <period>`, and color EMA/Trendlines by slot role like reference.
- **Files**: `src/tools/Ema.mqh`, `src/engine/ToolEngineEma.mqh`, `src/engine/ToolEngineTrendlines.mqh`, `tests/pure/test_ema_names.py`, `tests/pure/test_tool_engine.py`, `specs/010-chart-tools-levels/spec.md`, `specs/010-chart-tools-levels/plan.md`, `specs/010-chart-tools-levels/tasks.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone EMAH0 H4 draws 78 segments from Dec3 20:00 to live tail 18:00, labels `H4 20/60/100/200/400`, color 24535; EMAH1 D1 labels `D1 ...`, color 13107360; main EMA group H1 remains 300 segments/labels 20..400 color 14440985; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_ema_names tests.pure.test_tool_engine tests.pure.test_panel_input_options`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-040, FR-039
- **Depends**: T-010-02, T-009-05
- **Parallel**: no

### T-010-07 - Match live FIB/POC endpoints, colors, labels and golden zone
- **Status**: done 2026-12-22
- **Goal**: Match live reference FIB/POC time2=current chart bar + InpFibExtendBars*PeriodSeconds(PERIOD_CURRENT), FIB slot-role soft/legend/zone colors, higher-slot TF-prefixed labels, normal 0.618?0.786 golden zone and level6 soft color; keep leg prediction/levels.
- **Files**: `src/themes/Themes.mqh`, `src/tools/Fibonacci.mqh`, `src/engine/ToolEngine.mqh`, `tests/pure/test_fib_swing.py`, `tests/pure/test_tool_engine.py`, `specs/010-chart-tools-levels/spec.md`, `specs/010-chart-tools-levels/plan.md`, `specs/010-chart-tools-levels/tasks.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone FIBH0 H4 has 16 objects matching reference times/prices/colors (`H4 0.000..1.000`, soft 2521053 non-golden incl L6, 24535 golden L4/L5, legend 5871589, zone 13426679 between levels, time2 current chart bar +25 chart-TF bars), main FIBO H1 existing fixture times/colors match live; POCH0 H4 time2 current chart bar +25 chart-TF bars and label `H4 POC`; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_fib_swing tests.pure.test_tool_engine tests.pure.test_poc_bins tests.pure.test_theme_palettes`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-041, FR-042, FR-040
- **Depends**: T-010-02, T-010-03, T-010-04, T-009-05
- **Parallel**: no

### T-010-08 - Emit/clean trendline row labels for higher-TF slots
- **Status**: done 2026-12-22
- **Goal**: Draw `ABFTL_ROW_*` labels for higher trendline slots like live reference (H4 `H4 res  x3`, slot color) and delete row labels when any trendline slot turns off.
- **Files**: `src/engine/ToolEngineTrendlines.mqh`, `src/engine/ToolEngineSlots.mqh`, `tests/pure/test_tool_engine.py`, `specs/010-chart-tools-levels/spec.md`, `specs/010-chart-tools-levels/plan.md`, `specs/010-chart-tools-levels/tasks.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone TLH0 H4 produces `ABFTL_H4_R` + `ABFTL_ROW_0` matching reference text/color/font/position; toggling off removes both; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_tool_engine tests.pure.test_trendlines_fit`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-039
- **Depends**: T-010-01, T-009-05, T-010-06
- **Parallel**: no

### T-010-09 - Match live EMA higher-TF window, history warmup and main precision
- **Status**: done 2026-12-22
- **Goal**: Draw higher-slot EMA over `ceil(InpEMABars*PeriodSeconds(chartTF)/PeriodSeconds(tf))+3` target bars and seed custom EMA over `sourceBars+1609` bars so H1/H4/D1/W1 historical values and counts match live reference.
- **Files**: `src/tools/Ema.mqh`, `src/engine/ToolEngineEma.mqh`, `tests/pure/test_ema_names.py`, `specs/010-chart-tools-levels/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone EMAH0/1/2 draw 78/16/5 segments per line with exact label prefixes/colors and exact historical prices; main EMA historical prices exact; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_ema_names`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-040
- **Depends**: T-010-06
- **Parallel**: no

### T-010-10 - Match live trendline touch window, validity and tie-break
- **Status**: done 2026-12-22
- **Goal**: Match live reference trendline selection/counts: 198-bar touch window, wick overshoot validity <=1x tolerance, tie-break higher anchor1 price after touch count and anchor2 recency.
- **Files**: `src/tools/TrendlineFit.mqh`, `src/tools/Trendlines.mqh`, `src/engine/ToolEngineTrendlines.mqh`, `tests/pure/test_trendlines_fit.py`, `specs/010-chart-tools-levels/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone TLINES/TLH0/TLH1/TLH2 lines, row labels and tooltips match reference exactly (H1 R x3, H4 R x3, D1 R x3, W1 R x3 + W1 S x4 with Dec15 anchor); compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_trendlines_fit tests.pure.test_tool_engine`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-039
- **Depends**: T-010-08
- **Parallel**: no
