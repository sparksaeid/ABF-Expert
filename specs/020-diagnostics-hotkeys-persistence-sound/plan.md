# Plan 020 — Diagnostics: hotkeys, state persistence, journal templates and sound

**Spec:** `specs/020-diagnostics-hotkeys-persistence-sound/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Central `Hotkeys` handler reads KEYS toggle and modifier config; `State` module owns all global-key helpers; `Log` owns an exhaustive template registry; robot sound button/state/input/subsystem removed per owner Q-014 (no sound module).

## Interfaces and contracts
- `Hotkeys.OnKeyDown(key, modifiers, repeatCount, state)` implements mapping B,S,M,D,E,1..4,R,T,P,A,Q,C,W,L; activates on each KEYDOWN regardless of repeat count when KEYS ON and modifier rule matches.
- `State.Get/Set(symbol,account,state)` uses `ABF_<symbol>_<account>_<state>`; `State.AccountInitBal(account,magic)` uses `ABF_ACC_<account>_<magic>_initbal`; typed readers/writers per state.
- `Log` exposes exact templates from FR-059 + FR-015/016/017/030–033/054/055; no sound UI/input/state/module exists in clone (Q-014/ADR-0003).

## Files and modules
- `src/diag/Hotkeys.mqh` — KEYS toggle, mapping, modifiers, repeat behavior
- `src/core/State.mqh` — global key read/write and restore
- `src/core/Log.mqh` — verbatim journal/alert template registry
- `src/diag/Sound.mqh` — removed by owner Q-014 (no robot sound button/input/state/subsystem)
- `tests/pure/test_hotkey_map.py`, `test_state_persistence.py`, `test_journal_templates.py`, `test_sound_state.py` (removal contract) — pure tests

## Data and persistence notes
- State suffix taxonomy from R-05 global dump; no chart id; persistence precedence: persisted panel/tool state overrides compiled defaults on re-attach (FR-006/FR-028/FR-058).

## Fixture tolerances
- Default FR-TST-001 tolerances; hotkey behavior/tooltip text exact for tested matrix; journal/alert templates exact; state restore values exact.

## Risks and mitigations
- Hotkey modifier matching overbroad → table tests for 0/1/2/>=3 tested values; unmodified keys ignored when KEYS OFF.
- Missing state suffix/restore drift → key taxonomy test with R-05 suffix list; update at every new persisted control.
- Journal template typo → central template registry tested against every verbatim line in FR-059 and sibling specs.
- Accidentally shipping or re-adding sound UI/audio → removal contract test asserts absent button/input/module/code; owner Q-014/ADR-0003 documented.

## Test strategy
- `python -m unittest tests.pure.test_hotkey_map tests.pure.test_state_persistence tests.pure.test_journal_templates`
- Evidence traces R-14/R-31/R-05/R-01/R-02/R-04/R-10; C014/C015/C018/C019/C098/C108.

## Decisions and open items
- Robot sound button/input/state/subsystem removed by owner Q-014 (2026-12-23); archived reference button/input/D-04 evidence retained as history. Untested InpHotkeyMod values explicitly unclaimed.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
