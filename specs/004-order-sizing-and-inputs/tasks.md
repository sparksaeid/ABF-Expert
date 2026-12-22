# Tasks 004 — Order sizing modes and SL/TP/RR inputs

**Spec:** `specs/004-order-sizing-and-inputs/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?06 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-004-01 - Implement pure sizing formulas and broker volume limits
- **Status**: done 2026-12-16
- **Goal**: Add pure floor-to-step/clamp functions and LOT/%RISK/$RISK formulas with observed example tests.
- **Files**: `src/core/MoneyMath.mqh`, `src/entry/Sizing.mqh`, `tests/pure/test_sizing.py`
- **Acceptance**: Examples 0.50%→0.04 lots, $10→0.10 lots at SL=100; LOT 0/-1→0.01; 1000→100.00 clamp; broker min/max/step respected.
- **Test**: `python -m unittest tests.pure.test_sizing`
- **Requirements**: FR-007
- **Depends**: none
- **Parallel**: no

### T-004-02 - Wire sizing mode UI, raw text edits and steppers
- **Status**: done 2026-12-16
- **Goal**: Implement LOT/%RISK/$RISK buttons, `PPUI_EDIT_SIZE`, ±0.01 LOT stepper floor, raw unfiltered text display and armed-setup non-redraw behavior.
- **Files**: `src/entry/Sizing.mqh`, `src/entry/InputBoxes.mqh`, `tests/pure/test_sizing_inputs.py`
- **Acceptance**: Raw 0/-1/1000/non-numeric displayed verbatim with no journal/Alert at entry; action-time fallback/clamp matches C001/R-13/R-16/R-32; editing armed setup does not redraw lines.
- **Test**: `python -m unittest tests.pure.test_sizing_inputs` + fixture trace R-16/R-32
- **Requirements**: FR-007
- **Depends**: T-004-01
- **Parallel**: no

### T-004-03 - Implement SL/TP boxes, 10-point steppers and fallback rules
- **Status**: done 2026-12-16
- **Goal**: Add SL/TP point inputs with +10/-10 steppers, armed-edit freeze of lines, and next-setup fallback to InpDefaultSL/TP=500 for nonpositive values.
- **Files**: `src/entry/InputBoxes.mqh`, `tests/pure/test_sl_tp_inputs.py`, `docs/verification/phase1.md`
- **Acceptance**: SL 100→110, TP 1000→1010 and back; SL 100→200 leaves lines unchanged (C136), persists after setup removal (C138), next setup uses fallback for 0/-5.
- **Test**: `python -m unittest tests.pure.test_sl_tp_inputs` + fixture trace C135/C136/C138/R-13/R-32
- **Requirements**: FR-008
- **Depends**: T-004-03
- **Parallel**: no

### T-004-04 - Implement independent RR box and quick-default fallback
- **Status**: done 2026-12-16
- **Goal**: Add `PPUI_EDIT_QR` default 2.0 with ±0.5 stepper, independent from lines, raw text accepted, and QR=0 fallback to `InpQuickDefaultR` for scalp TP.
- **Files**: `src/entry/InputBoxes.mqh`, `tests/pure/test_rr_input.py`
- **Acceptance**: RR box does not resize SL/TP lines; 2.0→2.5→2.0 stepper; raw 0/-1 verbatim; QR=0 falls back to 2.0 on scalp TP per C206.
- **Test**: `python -m unittest tests.pure.test_rr_input` + fixture trace C135/R-13/R-32
- **Requirements**: FR-009
- **Depends**: T-004-03
- **Parallel**: no

### T-004-05 - Implement exact high-risk warning dialog flow
- **Status**: done 2026-12-16
- **Goal**: Create modal dialog with exact four-line text, threshold check at/above `InpRiskWarnPct`, Yes proceeds, No/dismiss aborts with no order/Alert/journal line.
- **Files**: `src/entry/RiskWarning.mqh`, `tests/pure/test_risk_warning.py`, `docs/verification/phase1.md`
- **Acceptance**: Threshold boundary behavior matches observed 2.00%; placeholder formatting exact; Yes/No paths verified against C150/C160/R-01.
- **Test**: `python -m unittest tests.pure.test_risk_warning` + manual trace C150/C160/R-01
- **Requirements**: FR-010
- **Depends**: T-004-01
- **Parallel**: no

### T-004-06 - Implement magic number and order comment builder
- **Status**: done 2026-12-16
- **Goal**: Build configured `InpMagic` (initial default 990011; changed to clone default 990012 by T-004-07) and exact comments `ABF-Market#<suffix>`, `ABF-PendBuy#<suffix>`, `ABF-Quick#<suffix>`; keep close-order comments empty.
- **Files**: `src/entry/OrderMeta.mqh`, `tests/pure/test_order_meta.py`, `src/core/Inputs.mqh`
- **Acceptance**: History entries match three observed patterns; suffix is account-last4 on evidence account; close orders have empty EA comment; assumption documented.
- **Test**: `python -m unittest tests.pure.test_order_meta` + fixture trace R-03/C001
- **Requirements**: FR-011
- **Depends**: T-001-01
- **Parallel**: no

### T-004-07 - Separate clone default magic from reference expert (990012)
- **Status**: done 2026-12-22
- **Goal**: Change clone default `InpMagic` and panel footer to `990012` so clone orders/state never collide with the licensed reference expert preset magic `990011`; keep reference/SRS input fixture baseline unchanged and treat `990011` as foreign in clone filters.
- **Files**: `src/core/Inputs.mqh`, `src/panel/PanelLayout.mqh`, `tests/fixtures/panel/R-36-layout.tsv`, `docs/verification/evidence/R-36-panel-post-license-layout.tsv`, `tests/pure/test_order_meta.py`, `tests/pure/test_cancel_filter.py`, `tests/pure/test_inputs_contract.py`, `tests/pure/test_state_keys.py`, `tests/pure/test_state_persistence.py`, `tests/pure/test_panel_layout.py`, `specs/004-order-sizing-and-inputs/spec.md`, `specs/005-order-entry-modes/spec.md`, `specs/007-trade-exit-management/spec.md`
- **Scope note**: two semantic source lines plus coordinated fixture, focused tests, specs, ADR/open-questions and verification docs (24 files) were required to keep contract/evidence consistent beyond the <=5-file guideline; no unrelated behavior changed.
- **Acceptance**: clone input default and panel footer show `990012`; reference preset fixture still matches archived SRS `990011`; clone cancel/position filters select only `990012` and never `990011`/magic-0/foreign; state/account-init key tests use `990012`; compile 0/0, tests and gates green; live clone reload shows `Magic 990012` and account flat.
- **Test**: `python -m unittest tests.pure.test_order_meta tests.pure.test_cancel_filter tests.pure.test_inputs_contract tests.pure.test_state_keys tests.pure.test_state_persistence tests.pure.test_panel_layout`
- **Evidence**: `docs/verification/clone-magic-990012-2026-12-22.md`
- **Requirements**: FR-011, FR-016, FR-ENV-002, SEC-004
- **Depends**: T-004-06, T-005-06
- **Parallel**: no
