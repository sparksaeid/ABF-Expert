# Plan 014 — Supply / Demand mother-candle zones

**Spec:** `specs/014-chart-tools-supply-demand/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Implement pure mother/opposite/confirmation and touch engine in helper; module renders `ABFZ_O/R/T_<i>` objects for slots with target TF >= current chart TF (live H1: H1/H4/D1/W1); historical fixture tests decode all-eight-TF R-30 rows directly.

## Interfaces and contracts
- `SupplyDemand.Detect(slotBars, tf)` applies lookback/age bound, strong-mother gates (body/range/ATR14/avgbody20/avgvol20/volume) and confirmation body gate, grade A/B bounds rules.
- `SupplyDemand.Render()` emits `ABFZ_O_<i>` mother zone, `ABFZ_R_<i>` rectangle, `ABFZ_T_<i>` label/tooltip text; colors/styles per fixtures.

## Files and modules
- `src/tools/SupplyDemand.mqh` — detection/state/touches/render
- `src/tools/SupplyDemandMath.mqh` — pure gates/grade/touch helpers
- `tests/pure/test_sd_rules.py` — R-30 142-row rule tests
- `tests/fixtures/supply-demand/` — sanitized evidence fixtures

## Data and persistence notes
- Detection supports all 8 TF slots M1/M5/M15/M30/H1/H4/D1/W1; live renderer selects slots >= current chart TF (H1: H1/H4/D1/W1); prefix `ABFZ`; tool state persists via FR-058.

## Fixture tolerances
- Default FR-TST-001 tolerances; all 142 captured instances bounds/grade/state/touch/geometry/colors exact; touch checks 90/90 M1..H1; lookback bounded interval recorded.

## Risks and mitigations
- ATR/SMA window off-by-one → pure tests on R-30 rows; include mother bar in simple averages per spec.
- Touch episode counting wrong → test contiguous overlap episodes before snapshot bar.
- Too many/few slots drawn → explicit target-TF >= chart-TF filter (historical 8-TF fixture) + label/tooltip exact fixture.

## Test strategy
- `python -m unittest tests.pure.test_sd_rules`
- Fixture diff C087/C088 + R-30 142-row TSV.

## Decisions and open items
- Lookback boundary recorded as bounded; implementation parameter recorded in verification, not presented as exact proven constant.
- Live 2026-12-22 Supply/Demand: render only TF slots >= current chart TF; zone/label time2 = current chart bar + 40 * PeriodSeconds(PERIOD_CURRENT) (H1 19:00 -> Dec24 11:00).
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
