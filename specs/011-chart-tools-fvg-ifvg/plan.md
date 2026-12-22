# Plan 011 — FVG and IFVG chart tools

**Spec:** `specs/011-chart-tools-fvg-ifvg/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Split FVG and IFVG into separate small tools; isolate pure detection/state/score math from drawing; encode bounded residuals as explicit config/report so fixture harness flags them as known deviations rather than failures hidden.

## Interfaces and contracts
- `Fvg.Detect(bars)` scans PERIOD_CURRENT bars, finds 3-bar bull/bear gaps, assigns suffix id among last 200 raw candidates, computes state fill cutoffs and bounds/time1/time2 scaled by PeriodSeconds(PERIOD_CURRENT).
- `FvgScore` computes total = D+V+C+S (V exact per R-27b, D/C/S bounded proxies), grade A iff C>=12 AND S>=15 else B; labels/DASH/tooltip formatted exactly.
- `Ifvg.Detect(bars)` consumes current-TF original FVG opposite direction, inversion first close cross, invalidation later close beyond original side, retest episodes, time2/label scaled by PeriodSeconds(PERIOD_CURRENT), 4 objects per zone; old M1 original-candidate age<=260 filter removed in 1.0.3 (bounded display-filter residual remains).

## Files and modules
- `src/tools/Fvg.mqh` — FVG detection/state/objects/labels/DASH
- `src/tools/FvgScore.mqh` — V/grade/total + bounded D/C/S proxies
- `src/tools/Ifvg.mqh` — IFVG inversion/retests/4-object zones
- `tests/pure/test_fvg_rules.py`, `test_fvg_score.py`, `test_ifvg_rules.py` — pure rule/score tests
- `tests/parity/bounded_residuals.json` — declared known deviations for D/C/S/filter/DASH

## Data and persistence notes
- M1 source only; tools redraw on new bar/toggle-on; object names `FVGQS_MT5_R/S/DASH`, `ABFIFVG_F/L/M/O_<i>` are contract.

## Fixture tolerances
- Default FR-TST-001 tolerances; names/types/styles/colors/texts/geometry exact for proven parts.
- Bounded residuals (D/C/S formulas, residual FVG display filter, DASH numeric value) are recorded deviations per FR-044/R-27; never upgraded to exact parity without new direct evidence.

## Risks and mitigations
- Proxy score looks exact accidentally → status stays bounded; fixture report separates proven vs bounded fields.
- Residual filter mismatch excludes/includes zones → test 103/103 shown and document 15 excluded candidates; no hidden filter claim.
- Build label spacing differences → parameterize label format per captured build values.

## Test strategy
- `python -m unittest tests.pure.test_fvg_rules tests.pure.test_fvg_score tests.pure.test_ifvg_rules`
- Fixture diff C075–C078 + R-27/R-27b/R-28 TSVs with bounded residual report.

## Decisions and open items
- No exact D/C/S/filter/DASH formulas are claimed; deviations tracked in `tests/parity/bounded_residuals.json` and verification record.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
- Live 2026-12-22: FVG/IFVG scan PERIOD_CURRENT bars; time2/label extensions scale with PeriodSeconds(PERIOD_CURRENT) (20/40/36); D/C/S, display filter and DASH numeric remain bounded residuals.
