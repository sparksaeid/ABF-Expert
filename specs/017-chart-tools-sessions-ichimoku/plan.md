# Plan 017 — Sessions bands/countdown and Ichimoku overlays

**Spec:** `specs/017-chart-tools-sessions-ichimoku/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Pure server-time/DST/countdown math in `TimeMath.mqh`; session bands/countdown rendering in `Sessions.mqh`; Ichimoku pure formulas/blending in `IchimokuMath.mqh` with rendering/option gating in `Ichimoku.mqh`.

## Interfaces and contracts
- `TimeMath.SessionWindow(session, inputs, serverTime)` returns start/end for day offsets and countdown seconds; DST/local flag shifts closes one hour earlier.
- `Sessions.Draw()` renders `PP_SESS_<dayOffset>_<0..2>` 39 bands + `DDH_SESS` when remaining minutes <= InpSessionCountdownMin and enabled.
- `IchimokuMath` computes T/K/A/B displacement and blend; `Ichimoku.Draw()` renders `ABFICH_T/K/CA/CB/...` with spans/chikou/hide flags and exact custom colors.

## Files and modules
- `src/core/TimeMath.mqh` — server/DST day-boundary/countdown pure math
- `src/tools/Sessions.mqh` — 39 bands, DST/input shifts, countdown
- `src/tools/Ichimoku.mqh`, `IchimokuMath.mqh` — Ichimoku formulas/displacement/blend/render
- `tests/pure/test_sessions.py`, `test_session_countdown.py`, `test_ichimoku.py` — pure R-23/R-24 tests
- `tests/fixtures/overlays/` — sanitized R-23/R-24 fixtures

## Data and persistence notes
- Server time drives day boundaries and sessions; session countdown updates per second; prefixes `PP_SESS` and `ABFICH`; theme role colors via R-21.

## Fixture tolerances
- Default FR-TST-001 tolerances; R-23 47 rows and R-24 74 rows exact; default Ichimoku 652 objects; cloud blend exact per channel; malformed C102 CB rows excluded as documented.

## Risks and mitigations
- Day-offset boundary/precision off-by-one → table-driven R-23 tests for offsets -3..+9 and DST true/false.
- Cloud color rounding mismatch → exact integer blend formula per channel with `round`; equality exclusion tested.
- Object count drift across spans/chikou/hide → count assertions per R-24 rows (176/124/76 etc.).

## Test strategy
- `python -m unittest tests.pure.test_sessions tests.pure.test_ichimoku`
- Fixture diff C102–C105/C119–C122/C032–C044 + R-23/R-24 TSVs.

## Decisions and open items
- Live 2026-12-22 Ichimoku displacement: use `RtIchimokuShiftedTime` bar-index displacement for cloud A/B times and CB crossing split span; live H1 reference spans daily/weekend gaps exactly.
- Live 2026-12-23 session countdown (owner Q-016/ADR-0005): full server seconds, visible in final threshold window only, updated every timer second, `DDH_SESS` deleted when outside window/disabled; format and R-23 rules unchanged.
- Malformed C102 CB rows with seconds excluded per R-24; no invented fix to imported fixture.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
