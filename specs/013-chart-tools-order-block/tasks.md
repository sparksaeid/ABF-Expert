# Tasks 013 — Order Block tool

**Spec:** `specs/013-chart-tools-order-block/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; bounded internal residuals/runtime MT5 parity pending as noted in verification)

### T-013-01 - Implement Order Block zone geometry, states and member invariants
- **Status**: done 2026-12-16
- **Goal**: Build strict w=5 BOS candidate zones with bounds/MID/TEXT/time2/state FRESH/TOUCHED xN/BROKEN and enforce member invariants.
- **Files**: `src/tools/OrderBlock.mqh`, `tests/pure/test_ob_rules.py`, `tests/fixtures/orderblock/`
- **Acceptance**: R-29/R-35 27/27 geometry/bounds/MID/TEXT/time/state (24/24 non-combined) and 18/18 member invariants match; objects/styles/colors exact.
- **Test**: `python -m unittest tests.pure.test_ob_rules` + fixture diff C083/C084/R-29/R-35
- **Requirements**: FR-046
- **Depends**: none
- **Parallel**: no

### T-013-02 - Implement combined-zone aggregation and touch sums
- **Status**: done 2026-12-16
- **Goal**: Union combined member bounds with earliest time1, additive member touch sum, appended last and score consistent with member sums.
- **Files**: `src/tools/OrderBlock.mqh`, `tests/pure/test_ob_combine.py`
- **Acceptance**: C083/C003 combined zones match union bounds/ordering/touch additivity and label `| COMBINED` behavior.
- **Test**: `python -m unittest tests.pure.test_ob_combine` + fixture trace C083/C003
- **Requirements**: FR-046
- **Depends**: T-013-01
- **Parallel**: no

### T-013-03 - Implement bounded score/grade/selection candidate with deviation report
- **Status**: done 2026-12-16
- **Goal**: Add documented bounded scoring/grade/selection candidate and report deviations against R-29/R-35 without parity claim.
- **Files**: `src/tools/OrderBlockScore.mqh`, `tests/pure/test_ob_score.py`, `tests/parity/bounded_residuals.json`, `docs/verification/phase3.md`
- **Acceptance**: Score/grade/selection residual report lists mismatches vs fixture; no exact formula claimed; proven fields unaffected.
- **Test**: `python -m unittest tests.pure.test_ob_score` + bounded residual report in verification
- **Requirements**: FR-046
- **Depends**: T-013-02
- **Parallel**: no
