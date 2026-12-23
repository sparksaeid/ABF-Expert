# Tasks 008 — Drawdown overlay and risk protection controls

**Spec:** `specs/008-drawdown-and-risk-protection/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?07 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-008-01 - Implement pure DD percentage formulas and DAYBAL rollover
- **Status**: done 2026-12-16
- **Goal**: Add TotalDD/DailyDD math using Equity/InitBal/DayBal and first-evaluation-after-day-change rollover assumption.
- **Files**: `src/core/MoneyMath.mqh`, `src/risk/DrawdownOverlay.mqh`, `tests/pure/test_dd_math.py`
- **Acceptance**: C001/C100/C108 values match within 0.01%; C100 equity base proven; rollover key handles server date change.
- **Test**: `python -m unittest tests.pure.test_dd_math` + fixture trace C001/C100/C108/R-07
- **Requirements**: FR-029
- **Depends**: none
- **Parallel**: no

### T-008-02 - Render draggable DD overlay with exact texts/colors
- **Status**: done 2026-12-16
- **Goal**: Create DDH_BOX/GRIP/DAILY/TOTAL objects anchored bottom-right, draggable with DDH tooltip, exact two-space text/sign colors.
- **Files**: `src/risk/DrawdownOverlay.mqh`, `src/core/State.mqh`, `tests/pure/test_dd_overlay_text.py`
- **Acceptance**: Geometry 170×62 at observed position, grip/text colors follow sign, texts `Daily DD:  +0.00%` / `Total DD:  -9.97%`, drag moves all four objects.
- **Test**: `python -m unittest tests.pure.test_dd_overlay_text` + fixture trace C001/C100/C108
- **Requirements**: FR-029
- **Depends**: T-008-01
- **Parallel**: no

### T-008-03 - Implement PROFIT LIMIT latch, close-all, alert and release
- **Status**: done 2026-12-16
- **Goal**: Add daily profit threshold monitor with LOCKED state, close-all, exact journal/Alert templates, re-alert on re-cross and release log.
- **Files**: `src/risk/ProfitLimit.mqh`, `src/core/Log.mqh`, `src/core/State.mqh`, `tests/pure/test_profit_limit.py`
- **Acceptance**: C108 LOCKED and R-01 live sequences match exact templates; no new entries while locked; state persists per day rules.
- **Test**: `python -m unittest tests.pure.test_profit_limit` + fixture trace C108/R-01
- **Requirements**: FR-030
- **Depends**: none
- **Parallel**: no

### T-008-04 - Implement RISK GUARD floating-loss all-trades close
- **Status**: done 2026-12-16
- **Goal**: Monitor total floating loss of owned trades vs `InpMaxLossPct` of balance; close all and log exact trigger template.
- **Files**: `src/risk/RiskGuard.mqh`, `src/core/Log.mqh`, `tests/pure/test_risk_guard.py`
- **Acceptance**: Default inactive state; trigger closes all owned trades and exact template matches three observed firings; foreign positions untouched.
- **Test**: `python -m unittest tests.pure.test_risk_guard` + fixture trace C001/R-01
- **Requirements**: FR-031
- **Depends**: none
- **Parallel**: no

### T-008-05 - Implement AUTO-CLOSE DD trigger, lock and release
- **Status**: done 2026-12-16
- **Goal**: Monitor daily loss vs `InpAutoCloseDailyPct`, close all owned trades, latch LOCKED, emit exact trigger/Alert/release templates.
- **Files**: `src/risk/AutoCloseDD.mqh`, `src/core/Log.mqh`, `tests/pure/test_auto_close_dd.py`
- **Acceptance**: Trigger/Alert/release logs match R-01; all owned trades close; LOCKED state blocks entries until next day.
- **Test**: `python -m unittest tests.pure.test_auto_close_dd` + fixture trace R-01/C001
- **Requirements**: FR-032
- **Depends**: none
- **Parallel**: no

### T-008-06 - Implement locked-state entry refusal across all entry paths
- **Status**: done 2026-12-16
- **Goal**: Check profit/daily-loss locks in order gateway and scalp drag; emit exact blocked templates and send no order.
- **Files**: `src/risk/RiskLocks.mqh`, `src/entry/OrderGateway.mqh`, `src/entry/ScalpDrag.mqh`, `tests/pure/test_risk_locks.py`
- **Acceptance**: SET and scalp drag blocked while locked with exact profit/daily-loss refusal templates; no order sent; C108 state respected.
- **Test**: `python -m unittest tests.pure.test_risk_locks` + fixture trace C108/R-01
- **Requirements**: FR-033
- **Depends**: T-008-03
- **Parallel**: no

### T-008-07 - Persist Daily/Max DD limit edits without enforcement
- **Status**: done 2026-12-16
- **Goal**: Add editable `PPUI_EDIT_DD_DAILY/MAX` with inputs defaults 5.0/12.0 and per symbol+magic persistence; implement no blocking/close/alert behavior.
- **Files**: `src/risk/DdLimits.mqh`, `src/core/State.mqh`, `tests/pure/test_dd_limits.py`
- **Acceptance**: Values editable/persisted as ddd/ddm; raw edit accepted; exceeding tested values produces no lock/alert/close and pending orders accepted (C174–C183/C230/R-05/R-32).
- **Test**: `python -m unittest tests.pure.test_dd_limits` + fixture trace C174–C183/R-32
- **Requirements**: FR-034
- **Depends**: none
- **Parallel**: no

### T-008-08 - Make Daily/Total DD overlay refresh live and sync Total DD baseline
- **Status**: done 2026-12-23
- **Goal**: Owner Q-016/ADR-0005: recompute/redraw DD overlay on tick and 1s timer (server clock) so Daily/Total DD stay live; seed/adopt documented reference initbal read-only when clone initbal key missing or still equals auto-seeded day balance so Total DD matches the main expert without touching reference key/state; refresh panel initial balance display when adopted.
- **Files**: `src/risk/DrawdownOverlay.mqh`, `src/engine/Runtime.mqh`, `src/engine/RuntimePersist.mqh`, `tests/pure/test_dd_live_sync.py`, `docs/adr/0005-live-dd-overlay-and-session-countdown-sync.md`, `docs/open-questions.md`, `specs/008-drawdown-and-risk-protection/{spec,plan,tasks}.md`, `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`
- **Acceptance**: DD recalculates on tick/timer; clone/ref Daily+Total DD match and update live; clone initbal migration read-only (reference key never written); absent ref/explicit override preserved; live 0 positions/0 orders clean.
- **Test**: `python -m unittest tests.pure.test_dd_live_sync tests.pure.test_dd_math tests.pure.test_dd_overlay_text tests.pure.test_runtime_integration`
- **Evidence**: `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`
- **Requirements**: FR-029
- **Depends**: T-008-01, T-008-02
- **Parallel**: no
