# Plan 006 — Live R:R label, lock, quick-RR buttons and scalp drag

**Spec:** `specs/006-live-rr-and-scalp/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Extend entry controls with pure RR math and lock state; keep scalp drag gesture handling separate from pending order gateway; translate resting pending line edits to order modify calls.

## Interfaces and contracts
- `RrControls`: `LiveRR(entry, sl, tp, price, dir)`, quick-RR `SetTarget(n)` moves TP to make live label n.00, lock toggle stores/clears locked ratio.
- `ScalpDrag`: arm/disarm state, pixel thresholds `InpQuickSnapPx/MinPx`, TP math `entry ± (R*|entry-SL| + (R+1)*spread_price)`, one-shot order via `OrderGateway`.
- `RestingPending`: drag entry line translates entry/SL/TP; drag SL line modifies only SL; preserves `ABF-Quick#` comment.

## Files and modules
- `src/entry/RrControls.mqh` — live RR label, lock, quick-RR controls
- `src/entry/ScalpDrag.mqh` — gesture thresholds, TP formula, resting pending drag
- `src/core/MoneyMath.mqh` — pure RR/scalp TP math
- `src/entry/OrderGateway.mqh` — pending modify/place with EA comment preservation
- `tests/pure/test_rr_controls.py`, `test_scalp_tp.py` — pure math/state tests

## Data and persistence notes
- Lock state is armed control state; persists across setups per FR-018; no extra persistent state invented beyond observed behavior.

## Fixture tolerances
- Default FR-TST-001 tolerances; label text/numbers/colors exact; TP/SL/entry prices within 1 tick; drag thresholds exact pixel values.

## Risks and mitigations
- Quick-RR math mismatch due to using static price → use click-time live price per R-02/R-03 and test all five n values.
- Resting line modify loses comment suffix → explicit modify payload test preserving `ABF-Quick#` suffix.
- Synthetic mouse/gesture loss → use slow verified drags; record harness limits.

## Test strategy
- `python -m unittest tests.pure.test_rr_controls tests.pure.test_scalp_tp`
- `python tests/parity/run_fixture_diff.py --feature 006 --golden C134,C135,C139,C162,C163,C186,C189`

## Decisions and open items
- Lock/quick-RR behavior follows R-11 evidence exactly; no order sent by lock/quick-RR/arming.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
