# Plan 012 — BOS / CHoCH structure tool

**Spec:** `specs/012-chart-tools-structure/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Isolate pivot/break/state rule in pure helper, draw shared pool lines/texts in tool module; register under `ABFSTR` prefix for cleanup and OBJECTS.

## Interfaces and contracts
- `Structure.Detect(m1Bars, startTrend)` scans strict ±5 pivots (also ±3 tolerated per evidence), finds first close crossing pivot, assigns BOS if continuing trend else CHoCH and flips state on CHoCH.
- `Structure.Draw()` creates shared `ABFSTR_L_<i>`/`ABFSTR_T_<i>` objects with style 1 width1 color 4536050 for BOS and style0 width2 color 8493320 for CHoCH, trend `<line>.` labels exact case.

## Files and modules
- `src/tools/Structure.mqh` — detection/state/render/cleanup
- `src/tools/StructureMath.mqh` — pure pivot/break/trend-state helpers
- `tests/pure/test_structure_rules.py` — R-20 fixture rule tests
- `tests/fixtures/structure/` — sanitized C079/C081 golden dumps

## Data and persistence notes
- Shared pool indices chronological; toggle state persists via FR-058; ObjectVisibility prefix `ABFSTR`.

## Fixture tolerances
- Default FR-TST-001 tolerances; line endpoints bar-exact (time1/time2), colors/styles exact, label text exact case; indices/order exact.

## Risks and mitigations
- Trend-state initialization wrong → assert bearish initial state at observed pool start and chronological type sequence R-20.
- Parity/index partition assumption → test chronological 0..17 across mixed styles, not parity.
- Deleting other tools' objects → prefix cleanup only ABFSTR.

## Test strategy
- `python -m unittest tests.pure.test_structure_rules`
- Fixture diff C079–C082 + R-20 TSV.

## Decisions and open items
- Initial trend boundary kept as an explicit `startTrend` input; observed pool starts bearish.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
