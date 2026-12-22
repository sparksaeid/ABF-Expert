# Plan 004 — Order sizing modes and SL/TP/RR inputs

**Spec:** `specs/004-order-sizing-and-inputs/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Put pure sizing/RR/risk-threshold calculations in `MoneyMath.mqh`; keep input UI/state in `Sizing.mqh` and `InputBoxes.mqh`; isolate modal warning text/flow in `RiskWarning.mqh` and comment/magic creation in `OrderMeta.mqh`.

## Interfaces and contracts
- `MoneyMath.LotForMode(mode, editValue, equity, slPoints, valuePerPointPerLot, brokerLimits)` returns floored lots and riskUSD/TP text.
- `InputBoxes` exposes SL/TP/RR values and edit events without mutating already-drawn setup lines; steppers apply +10 points (SL/TP) and ±0.5 (RR); fallbacks `InpDefaultSL/TP=500`, `InpQuickDefaultR=2.0`.
- `RiskWarning.Confirm(riskPct, riskUSD, thresholdPct)` shows exact four-line modal; boolean Yes/No.
- `OrderMeta.Build(kind, suffix, magic)` emits `ABF-Market#`, `ABF-PendBuy#`, `ABF-Quick#` with configured `InpMagic` (clone default 990012; reference preset 990011).

## Files and modules
- `src/core/MoneyMath.mqh` — pure sizing/RR/risk formulas
- `src/entry/Sizing.mqh`, `src/entry/InputBoxes.mqh` — sizing mode and numeric input behaviors
- `src/entry/RiskWarning.mqh` — high-risk modal exact text/flow
- `src/entry/OrderMeta.mqh` — magic/comment builder
- `tests/pure/test_sizing.py`, `test_sl_tp_inputs.py`, `test_rr_input.py`, `test_risk_warning.py`, `test_order_meta.py` — pure contract tests

## Data and persistence notes
- No persistent state introduced here beyond panel input values already handled by FR-006; edited values persist where panel state persists.

## Fixture tolerances
- Setup texts/prices/quantities exact against captures; risk dollar display uses floored lot size; raw typed text displayed verbatim at entry.

## Risks and mitigations
- Float rounding drift in lot sizing → floor-to-step with broker limits, pure tests for boundary cases (0.01 floor, 100.00 clamp).
- Dialog/journal duplication → assert no separate Alert/journal on dialog; exact four lines with placeholders rendered from values.
- Wrong suffix generalization → isolate suffix builder and mark ASSUMED; test with sanitized mock account only.

## Test strategy
- `python -m unittest discover -s tests/pure -p 'test_sizing.py'` patterns per file
- Fixture scenario traces C134/C136/C138/C150/C160 + R-08/R-13/R-16/R-32.

## Decisions and open items
- FR-011 suffix rule recorded as proven-on-one-account / ASSUMED-generalize in spec and plan; no extra account data stored.
- Clone default magic 990012 per owner decision 2026-12-22 separates clone orders from the reference expert (990011); fixture/SRS baseline remains reference preset 990011.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
