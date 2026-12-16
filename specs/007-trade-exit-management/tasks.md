# Tasks 007 — Trade exit management: partials, selective closes, risk-free, trailing and auto-close

**Spec:** `specs/007-trade-exit-management/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?08 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-007-01 - Implement pure partial-volume rounding and skip rule
- **Status**: done 2026-12-16
- **Goal**: Add floor-to-step/fraction calculations for partial closes with minimum-volume skip behavior.
- **Files**: `src/core/MoneyMath.mqh`, `src/exit/PartialClose.mqh`, `tests/pure/test_partial_volume.py`
- **Acceptance**: 0.04×25%→0.01; 0.03×75%→0.02; 0.01×25%→skip; 100% closes remainder; all floor to broker step.
- **Test**: `python -m unittest tests.pure.test_partial_volume`
- **Requirements**: FR-022
- **Depends**: none
- **Parallel**: no

### T-007-02 - Implement 25/50/75/100 partial close controls and logs
- **Status**: done 2026-12-16
- **Goal**: Wire four buttons/hotkeys to close share of each owned position's current volume and emit exact count/skip templates.
- **Files**: `src/exit/PartialClose.mqh`, `src/core/Log.mqh`, `docs/verification/phase2.md`
- **Acceptance**: Live 0.04 sequence and C152/C153 match; exact templates for 25/50/75/100 and below-minimum skip; foreign positions skipped.
- **Test**: `python -m unittest tests.pure.test_partial_volume` + fixture trace C152/C153/R-01/R-10
- **Requirements**: FR-022
- **Depends**: T-007-01
- **Parallel**: no

### T-007-03 - Implement CLOSE PROFIT and CLOSE LOSS selective closes
- **Status**: done 2026-12-16
- **Goal**: Close only EA positions currently in profit or loss, log exact closed/left-open templates, leave opposite positions open.
- **Files**: `src/exit/SelectiveClose.mqh`, `src/core/Log.mqh`, `tests/pure/test_selective_close.py`
- **Acceptance**: Hedged pair C157–C159 closes expected side only; exact templates `closed <n> position(s) in profit/loss, <m> left open`.
- **Test**: `python -m unittest tests.pure.test_selective_close` + fixture trace C155–C159/R-01
- **Requirements**: FR-023
- **Depends**: none
- **Parallel**: no

### T-007-04 - Implement RISK FREE spread-safe break-even
- **Status**: done 2026-12-16
- **Goal**: Move owned positions' SL to spread-safe break-even with cost inputs, skip too-close/not-owned and log exact templates.
- **Files**: `src/exit/RiskFree.mqh`, `src/core/MoneyMath.mqh`, `tests/pure/test_risk_free.py`
- **Acceptance**: C149 no-op after SL close; runtime success/skip templates match; no foreign position modified; cost defaults 0 respected.
- **Test**: `python -m unittest tests.pure.test_risk_free` + fixture trace C149/C160/C161/R-01/R-02
- **Requirements**: FR-024
- **Depends**: none
- **Parallel**: no

### T-007-05 - Implement TRAIL STOP favourable-tick trailing and close reset
- **Status**: done 2026-12-16
- **Goal**: Update SL behind favourable price by TRAIL box distance, skip no-op modifies, reset TRAIL/PROFIT TRAIL to OFF on close with exact log.
- **Files**: `src/exit/Trailing.mqh`, `src/core/Log.mqh`, `tests/pure/test_trailing.py`
- **Acceptance**: Distance 150/50 points matches evidence; updates on favourable ticks even at floating loss; close resets toggles and logs exact template.
- **Test**: `python -m unittest tests.pure.test_trailing` + fixture trace C138/C148/C151/C161/R-33
- **Requirements**: FR-025, FR-026
- **Depends**: none
- **Parallel**: no

### T-007-06 - Implement PROFIT TRAIL profit-threshold gate semantics
- **Status**: done 2026-12-16
- **Goal**: Gate trailing with PROFIT TRAIL alone until floating profit reaches PTRAIL box; both ON behaves as immediate TRAIL STOP; reset on close.
- **Files**: `src/exit/Trailing.mqh`, `tests/pure/test_profit_trail.py`
- **Acceptance**: C134 profit 90 < box300 no move; C150/C151 profit≥1 with box1 moves SL; both ON immediate; close resets toggles.
- **Test**: `python -m unittest tests.pure.test_profit_trail` + fixture trace C134/C138/C148/C150/C151/R-33
- **Requirements**: FR-026
- **Depends**: T-007-05
- **Parallel**: no

### T-007-07 - Implement AUTO CLOSE R-level partials and stop movement
- **Status**: done 2026-12-16
- **Goal**: Compute BE and nR stops, close floored percent of current remaining volume at each R level, move stop to previous level and log exact templates.
- **Files**: `src/exit/AutoClose.mqh`, `src/core/MoneyMath.mqh`, `src/core/Log.mqh`, `tests/pure/test_auto_close.py`
- **Acceptance**: C260/C261 level1/level2+ sequence matches (BE/spread, 0.04→0.03→0.02, stop 3709.08, exact logs); TP unchanged; sub-minimum partials skip while stop moves.
- **Test**: `python -m unittest tests.pure.test_auto_close` + fixture trace C260/C261/R-33
- **Requirements**: FR-027
- **Depends**: none
- **Parallel**: no

### T-007-08 - Preserve AutoPartialPct default and persisted panel precedence
- **Status**: done 2026-12-16
- **Goal**: Keep input default 50.0; restore persisted panel value (captured 45) on re-attach; accept raw typed edit and use its action value floored for partials.
- **Files**: `src/exit/AutoClose.mqh`, `src/core/State.mqh`, `tests/pure/test_auto_close_pct.py`
- **Acceptance**: Compiled default 50.0; re-attach restores persisted 45; raw edit accepted; action value floored to volume step; preset apply does not overwrite displayed value.
- **Test**: `python -m unittest tests.pure.test_auto_close_pct` + evidence R-05/R-10/R-32/C108
- **Requirements**: FR-028
- **Depends**: T-007-07
- **Parallel**: no
