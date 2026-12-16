# Tasks 006 — Live R:R label, lock, quick-RR buttons and scalp drag

**Spec:** `specs/006-live-rr-and-scalp/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?05 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-006-01 - Implement live R:R label formula and lock toggle
- **Status**: done 2026-12-16
- **Goal**: Add BUY/SELL live RR computation and `PP_RRLOCK` green/gray toggle with persistence across new setups and exact clear behavior.
- **Files**: `src/entry/RrControls.mqh`, `src/core/MoneyMath.mqh`, `tests/pure/test_rr_controls.py`
- **Acceptance**: Formula matches BUY/SELL live price cases; lock persists across P.BUY off/on and clearing returns next setup to input defaults.
- **Test**: `python -m unittest tests.pure.test_rr_controls` + fixture trace C134/C135/C139/R-02/R-03/R-11
- **Requirements**: FR-018
- **Depends**: none
- **Parallel**: no

### T-006-02 - Implement quick-RR 1..5 buttons and retarget/clear behavior
- **Status**: done 2026-12-16
- **Goal**: Add `PP_RR_1..5` buttons setting TP so live label becomes n.00, highlight purple, retarget while locked and clear on lock off.
- **Files**: `src/entry/RrControls.mqh`, `tests/pure/test_quick_rr.py`
- **Acceptance**: Five buttons set labels 1.00..5.00 and TP distances match observed 142-point steps at SL100/spread42; lock interactions match R-11; no orders sent.
- **Test**: `python -m unittest tests.pure.test_quick_rr` + fixture trace C134/C135/C139/R-11
- **Requirements**: FR-018
- **Depends**: T-006-01
- **Parallel**: no

### T-006-03 - Respect InpShowLiveRR visibility rules
- **Status**: done 2026-12-16
- **Goal**: Hide only `PP_RTXT_RR_<ticket>` when `InpShowLiveRR=false`, leaving SL/TP and `_H` labels visible.
- **Files**: `src/entry/RrControls.mqh`, `tests/pure/test_live_rr_visibility.py`
- **Acceptance**: true draws live RR label; false omits only PP_RTXT_RR per C112/C113/R-32.
- **Test**: `python -m unittest tests.pure.test_live_rr_visibility` + fixture trace C112/C113/R-32
- **Requirements**: FR-019
- **Depends**: T-006-01
- **Parallel**: no

### T-006-04 - Implement SCALP DRAG thresholds, spread-cost TP and one-shot order
- **Status**: done 2026-12-16
- **Goal**: Handle toggle/hotkey/arm/drag/release, ignore <InpQuickMinPx, snap/release rules, TP formula with spread cost, comment `ABF-Quick#` and auto-off.
- **Files**: `src/entry/ScalpDrag.mqh`, `src/core/MoneyMath.mqh`, `src/entry/OrderGateway.mqh`, `tests/pure/test_scalp_tp.py`
- **Acceptance**: C162 two resting buy-limit orders match exact prices/TP/comment; C186 formula matches; dy thresholds match R-32; drag <min keeps SCALP ON.
- **Test**: `python -m unittest tests.pure.test_scalp_tp` + fixture trace C162/C186/R-02/R-03/R-32
- **Requirements**: FR-020
- **Depends**: T-006-01
- **Parallel**: no

### T-006-05 - Implement resting scalp pending line modification semantics
- **Status**: done 2026-12-16
- **Goal**: Drag entry line shifts entry/SL/TP together; drag SL line changes only SL; preserve `ABF-Quick#` comment through broker modify calls.
- **Files**: `src/entry/ScalpDrag.mqh`, `src/entry/OrderGateway.mqh`, `tests/pure/test_resting_pending.py`
- **Acceptance**: C189 entry drag +0.56 shifts all three and comment suffix preserved; SL-only drag leaves entry/TP unchanged; no-op prevents unnecessary modify.
- **Test**: `python -m unittest tests.pure.test_resting_pending` + fixture trace C162/C189/R-32
- **Requirements**: FR-021
- **Depends**: T-006-04
- **Parallel**: no
