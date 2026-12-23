# Plan 008 — Drawdown overlay and risk protection controls

**Spec:** `specs/008-drawdown-and-risk-protection/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Pure DD/risk math in `MoneyMath`; `DrawdownOverlay` renders/drags DDH objects; lock controllers (`ProfitLimit`, `RiskGuard`, `AutoCloseDD`) share `RiskLocks` state queried by order gateway; `DdLimits` owns persisted non-enforcing edits.

## Interfaces and contracts
- `MoneyMath.DailyDD(equity, dayBal)`, `TotalDD(equity, initBal)`; `DrawdownOverlay` uses D-10 keys and formats `Daily DD:  +0.00%` / `Total DD:  -9.97%` with two spaces. `RtRefreshDdState()` computes live values on tick and 1s timer; missing/auto-seeded clone initbal adopts documented reference initbal read-only for Total DD sync (Q-016/ADR-0005).
- `RiskLocks.IsEntryBlocked()` + exact refusal templates for profit/daily-loss locks; `OrderGateway` calls it before any order send.
- `ProfitLimit`, `RiskGuard`, `AutoCloseDD` evaluate on tick and invoke close-all/log templates; `DdLimits` persists `ddd`/`ddm` per symbol+magic.

## Files and modules
- `src/core/MoneyMath.mqh` — pure DD/risk percentage math
- `src/risk/DrawdownOverlay.mqh` — DDH objects/text/colors/drag
- `src/risk/ProfitLimit.mqh`, `RiskGuard.mqh`, `AutoCloseDD.mqh` — locks/triggers/templates
- `src/risk/RiskLocks.mqh`, `DdLimits.mqh` — entry blocking and persisted daily/max edits
- `tests/pure/test_dd_math.py`, `test_dd_live_sync.py`, `test_dd_limits.py` — pure tests

## Data and persistence notes
- Persist per symbol+magic in terminal globals: panel states (`ABF_<symbol>_<account>_<state>`), daily DD limits `ddd`/`ddm`, DAYBAL/DAYKEY and account init balance (`ABF_ACC_<account>_<magic>_initbal`).

## Fixture tolerances
- Default FR-TST-001 tolerances; DD display values within 0.01% per FR-029; exact log/Alert templates; sign/color exact.

## Risks and mitigations
- Using balance instead of equity → C100 with open positions proves equity base; pure test locks it.
- Accidental enforcement of FR-034 → explicit test asserts no block/close/alert at exceeded Daily/Max values.
- Lock state lost on restart/rollover → persistence keys and day-key rule tested; entry gateway guard prevents bypass.

## Test strategy
- `python -m unittest tests.pure.test_dd_math tests.pure.test_dd_limits`
- Fixture trace C001/C100/C108/R-01/R-05/R-07/R-32.

## Decisions and open items
- FR-034 non-enforcement is final observed behavior; no blocking claim on Daily/Max controls.
- Live DD sync (owner Q-016/ADR-0005): recalc/redraw tick+timer; read-only reference initbal fallback only when clone key missing or still equals auto-seeded day balance; reference untouched.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
