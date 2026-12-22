# Tasks 011 — FVG and IFVG chart tools

**Spec:** `specs/011-chart-tools-fvg-ifvg/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?04 closed 2026-12-16; bounded residuals/runtime MT5 parity capture pending as noted in verification)

### T-011-01 - Implement M1 3-bar FVG detection, bounds, state and objects
- **Status**: done 2026-12-16
- **Goal**: Detect bull/bear FVG on closed M1 bars, assign suffix indices, compute state fill cutoffs/FRESH/TESTED/PARTIALLY_FILLED and render R/S/DASH objects/styles/colors.
- **Files**: `src/tools/Fvg.mqh`, `tests/pure/test_fvg_rules.py`, `tests/fixtures/fvg/`
- **Acceptance**: R-27 41/41 detection/bounds/grade/state/103/103 state rows and 14R+14S+DASH objects match C075/C077; build 6380/6410 label spacing honored.
- **Test**: `python -m unittest tests.pure.test_fvg_rules` + fixture diff C075/C077 + R-27 TSV
- **Requirements**: FR-044
- **Depends**: none
- **Parallel**: no

### T-011-02 - Implement FVG V formula, grade rule and bounded D/C/S proxies
- **Status**: done 2026-12-16
- **Goal**: Implement exact R20 tick-volume ratio/bonus V (41/41) and grade A iff C>=12 & S>=15; provide documented bounded D/C/S proxies flagged as non-parity.
- **Files**: `src/tools/FvgScore.mqh`, `tests/pure/test_fvg_score.py`, `tests/parity/bounded_residuals.json`
- **Acceptance**: V 41/41 and grade 41/41 match R-27/R-27b; total=D+V+C+S; report marks D/C/S residuals bounded.
- **Test**: `python -m unittest tests.pure.test_fvg_score` + R-27/R-27b fixture comparison
- **Requirements**: FR-044
- **Depends**: T-011-01
- **Parallel**: no

### T-011-03 - Implement FVG label suffix, DASH format and residual filter tracking
- **Status**: done 2026-12-16
- **Goal**: Format `A/B` labels and DASH geometry/text exactly, implement candidate suffix indexing and declare residual display filter/numeric DASH deviations explicitly.
- **Files**: `src/tools/Fvg.mqh`, `tests/pure/test_fvg_display.py`, `tests/parity/bounded_residuals.json`
- **Acceptance**: DASH format/geometry and suffix index match R-27; known residual deviations appear in parity report rather than hidden.
- **Test**: `python -m unittest tests.pure.test_fvg_display` + fixture diff C075/C077 with residual report
- **Requirements**: FR-044
- **Depends**: T-011-02
- **Parallel**: no

### T-011-04 - Implement IFVG inversion, invalidation, retests and four-object zones
- **Status**: done 2026-12-16
- **Goal**: Derive IFVG from opposite M1 FVG, inversion first close through far side, later invalidation close, contiguous retest episodes, F/L/M/O objects, labels/time2/colors exact.
- **Files**: `src/tools/Ifvg.mqh`, `tests/pure/test_ifvg_rules.py`, `tests/fixtures/ifvg/`
- **Acceptance**: R-28 28/28 zones/retests/geometry/colors/labels match C077; 4 objects per zone with exact names/text/tooltips.
- **Test**: `python -m unittest tests.pure.test_ifvg_rules` + fixture diff C077 + R-28 TSV
- **Requirements**: FR-044
- **Depends**: none
- **Parallel**: no

### T-011-05 - Match live chart-TF FVG/IFVG scanning and time extensions
- **Status**: done 2026-12-22
- **Goal**: Scan chart timeframe for FVG/IFVG and scale time2/label extensions by PeriodSeconds(PERIOD_CURRENT); remove M1-only 260-bar pattern-age filter that excludes live H1 IFVG zones.
- **Files**: `src/tools/Fvg.mqh`, `src/tools/Ifvg.mqh`, `src/engine/ToolEngineFvg.mqh`, `tests/pure/test_fvg_rules.py`, `tests/pure/test_ifvg_rules.py`, `tests/pure/test_fvg_display.py`, `specs/011-chart-tools-fvg-ifvg/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 FVG common zones/time2/suffix ids match reference; IFVG common zone matches reference fields; residual D/C/S/display filter/DASH limits recorded honestly; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_fvg_rules tests.pure.test_ifvg_rules tests.pure.test_fvg_display`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-044
- **Depends**: T-011-04
- **Parallel**: no
