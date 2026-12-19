# Tasks 015 — RSI 3-push divergence tool

**Spec:** `specs/015-chart-tools-rsi-divergence/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; bounded internal residuals/runtime MT5 parity pending as noted in verification)

### T-015-01 - Implement Wilder RSI(14) and strict ±5 pivot extraction
- **Status**: done 2026-12-16
- **Goal**: Add pure Wilder RSI(14) on M1 closes and strict ±5-bar fractal pivot high/low detection matching R-22/C025 values.
- **Files**: `src/tools/RsiMath.mqh`, `tests/pure/test_rsi_math.py`
- **Acceptance**: RSI values match C025/R-22 rows exactly; pivots match fixture pivot lists; other periods fail as evidence states.
- **Test**: `python -m unittest tests.pure.test_rsi_math`
- **Requirements**: FR-048
- **Depends**: none
- **Parallel**: no

### T-015-02 - Detect latest 3-push divergence and render base objects
- **Status**: done 2026-12-16
- **Goal**: Identify latest qualifying bull/bear triplet (higher highs/lower RSI or lower lows/higher RSI) within bounded recency window and render exact segments/label/colors.
- **Files**: `src/tools/RsiDivergence.mqh`, `tests/pure/test_rsi_divergence.py`, `tests/fixtures/rsi/`
- **Acceptance**: C106 bull and C025/C003 bear anchors/objects match; C085 draws nothing; style0 width2 colors/text `3-PUSH BULLISH/BEARISH DIV` exact.
- **Test**: `python -m unittest tests.pure.test_rsi_divergence` + fixture diff C085/C086/C106/C107
- **Requirements**: FR-048
- **Depends**: T-015-01
- **Parallel**: no

### T-015-03 - Add optional RSI sub-window five-object rendering
- **Status**: done 2026-12-16
- **Goal**: When InpShowRSIWindow=true add `_R0/_R1/_R2` labels at RSI+3 and `_RL1/_RL2` segments; default false omits all five.
- **Files**: `src/tools/RsiDivergence.mqh`, `tests/pure/test_rsi_window.py`
- **Acceptance**: True case adds exactly five objects matching R-22; false case leaves only base 3 objects; no artifacts when no triplet.
- **Test**: `python -m unittest tests.pure.test_rsi_window` + fixture trace C025/C106/R-22
- **Requirements**: FR-048
- **Depends**: T-015-02
- **Parallel**: no

### T-015-04 - Add scoped R12 RSI segment fixture pair
- **Status**: done 2026-12-19
- **Goal**: Freeze reference/clone `_L1/_L2` segment objects for the R12 bear triplet as a scoped parity fixture while keeping chart-scale label/recency residuals bounded.
- **Files**: `tests/fixtures/parity/015/rsi_segments_m1_live_r12.{expected,actual}.json`, `tests/process/test_fixture_scope.py`
- **Acceptance**: Both files have exactly L1/L2 segment names, no `_LBL`/aged-7 objects; feature 015 diff passes 1 pair / 0 diffs.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 015 && python -m unittest tests.process.test_fixture_scope`
- **Requirements**: FR-048, FR-TST-001, FR-TST-004
- **Depends**: T-015-02
- **Parallel**: no
