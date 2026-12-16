# Plan 013 — Order Block tool

**Spec:** `specs/013-chart-tools-order-block/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Separate member/zone geometry and combination from bounded scoring; use pure helper for candidate/pivot/invariant tests and module renderer; report bounded residuals through parity config.

## Interfaces and contracts
- `OrderBlock.Detect(bars)` finds strict w=5 BOS candidates (member invariants: anchor extreme over pivot..break, pivot width>=6, gap>=11, anchor->break<=24), builds zones/bounds/states/touches/labels.
- `OrderBlock.Combine()` unions combined zones (earliest time1, additive touches, appended last, score consistent with member sums).
- `OrderBlockScore` computes bounded candidate score/grade and exposes residual report; exact parity not claimed.

## Files and modules
- `src/tools/OrderBlock.mqh` — zone detection/geometry/state/combine/render
- `src/tools/OrderBlockScore.mqh` — bounded score/grade/selection candidate
- `tests/pure/test_ob_rules.py`, `test_ob_combine.py` — geometry/invariant/combine tests
- `tests/fixtures/orderblock/` — sanitized R-29/R-35/C083 fixture data
- `tests/parity/bounded_residuals.json` — declared score/grade/selection deviations

## Data and persistence notes
- M1 source; names `FM_OB_MT5_<i>_ZONE/MID/TEXT`; prefix `FM_OB` for cleanup/OBJECTS.

## Fixture tolerances
- Default FR-TST-001 tolerances; proven geometry/bounds/MID/TEXT/time/state and member invariants exact (27/27, 24/24, 18/18).
- Score formula (volume proxy r=.970), dynamic grade thresholds/percentile and residual selection filter bounded — recorded deviations per R-29/R-35.

## Risks and mitigations
- Bounded proxy accidentally treated as parity → explicit residual config and verification status.
- Feature interface drift across evaluated snapshots → enforce invariant test rows from R-35.
- Combined zone ordering/touch sums wrong → unit tests on C083/C003 union cases.

## Test strategy
- `python -m unittest tests.pure.test_ob_rules tests.pure.test_ob_combine`
- Fixture diff C083/C084/R-29/R-35 with bounded residual report.

## Decisions and open items
- Exact score/grade/selection not claimed; tracked as bounded residuals.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
