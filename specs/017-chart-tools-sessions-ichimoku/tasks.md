# Tasks 017 — Sessions bands/countdown and Ichimoku overlays

**Spec:** `specs/017-chart-tools-sessions-ichimoku/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-017-01 - Implement server-time session bands, DST and input shifts
- **Status**: done 2026-12-16
- **Goal**: Compute session day offsets -3..+9 and windows with `InpSessionLocalDST`/open-close inputs; render 39 via PP_SESS_<day>_<0..2> colors; handle Tokyo open shift.
- **Files**: `src/core/TimeMath.mqh`, `src/tools/Sessions.mqh`, `tests/pure/test_sessions.py`
- **Acceptance**: 39 bands/colors and DST false close shifts match R-23/C119/C120; Tokyo 9→7 shifts open 02:00→00:00; SESSIONS OFF removes all.
- **Test**: `python -m unittest tests.pure.test_sessions` + R-23 TSV / C119/C120 fixture
- **Requirements**: FR-051
- **Depends**: none
- **Parallel**: no

### T-017-02 - Implement session countdown DDH_SESS rules
- **Status**: done 2026-12-16
- **Goal**: Show `DDH_SESS` only when enabled and remaining minutes <= threshold; exact `<Session> closes in  MM:SS` format, two spaces, uncapped minutes, per-second updates.
- **Files**: `src/tools/Sessions.mqh`, `src/core/TimeMath.mqh`, `tests/pure/test_session_countdown.py`
- **Acceptance**: R-23 47-row threshold/format/per-second cases pass; min5 hides ~73min, min600 shows, min70/80 boundaries match; countdown false removes only DDH_SESS.
- **Test**: `python -m unittest tests.pure.test_session_countdown` + R-23 TSV
- **Requirements**: FR-051
- **Depends**: T-017-01
- **Parallel**: no

### T-017-03 - Implement full Ichimoku formulas, cloud displacement/opacity and options
- **Status**: done 2026-12-16
- **Goal**: Implement Tenkan/Kijun/SenkouB/cloud A/B displacement by Kijun, blend rounding, spans/chikou layers, period/bar/color inputs, hide flags and exact object families/counts.
- **Files**: `src/tools/Ichimoku.mqh`, `src/tools/IchimokuMath.mqh`, `tests/pure/test_ichimoku.py`, `tests/fixtures/overlays/`
- **Acceptance**: Default 652 objects and R-24 74 variant rows match; spans true adds 176/76 objects; chikou 124/24; custom colors/blends exact; C102 malformed CB rows excluded note present.
- **Test**: `python -m unittest tests.pure.test_ichimoku` + fixture diff C102/C103/C121/C122/C032–C035/R-24 TSV
- **Requirements**: FR-052
- **Depends**: none
- **Parallel**: no

### T-017-04 - Match live Ichimoku bar-index cloud displacement
- **Status**: done 2026-12-22
- **Goal**: Displace Ichimoku cloud timestamps by Kijun bars along the loaded bar timeline, extrapolating future bars from the last bar; use actual segment duration for CB crossing split.
- **Files**: `src/engine/ToolEngineIchimoku.mqh`, `tests/pure/test_ichimoku.py`, `specs/017-chart-tools-sessions-ichimoku/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone ICHIMOKU matches reference 652/652 objects across daily/weekend gaps and future tail (names/times/prices/colors/tooltips); compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_ichimoku`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-052
- **Depends**: T-017-03
- **Parallel**: no

### T-017-05 - Make session countdown seconds live and hide outside final window
- **Status**: done 2026-12-23
- **Goal**: Owner Q-016/ADR-0005: compute session remaining from full server seconds, show DDH_SESS only when enabled and 0<remaining<=InpSessionCountdownMin*60, update text every 1s timer second, delete DDH_SESS when not visible so it hides at 0/outside window and reappears for next session end.
- **Files**: `src/tools/Sessions.mqh`, `src/engine/Runtime.mqh`, `tests/pure/test_session_countdown.py`, `docs/adr/0005-live-dd-overlay-and-session-countdown-sync.md`, `docs/open-questions.md`, `specs/017-chart-tools-sessions-ichimoku/{spec,plan,tasks}.md`, `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`
- **Acceptance**: remaining seconds tick 05:00->00:01 in final threshold window, hidden/deleted at 0 and outside window, recreated next window; format `<Session> closes in  MM:SS` preserved; live stale DDH_SESS removed while reference untouched.
- **Test**: `python -m unittest tests.pure.test_session_countdown tests.pure.test_sessions tests.pure.test_runtime_integration`
- **Evidence**: `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`
- **Requirements**: FR-051
- **Depends**: T-017-01, T-017-02
- **Parallel**: no
