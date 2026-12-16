# Tasks 014 — Supply / Demand mother-candle zones

**Spec:** `specs/014-chart-tools-supply-demand/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; bounded internal residuals/runtime MT5 parity pending as noted in verification)

### T-014-01 - Implement Supply/Demand detection gates, bounds and grade rules
- **Status**: done 2026-12-16
- **Goal**: Implement 8-TF mother/opposite/confirmation detection, lookback bound, ATR/body/volume/range gates, grade A/B bounds/out and active mitigation.
- **Files**: `src/tools/SupplyDemand.mqh`, `src/tools/SupplyDemandMath.mqh`, `tests/pure/test_sd_rules.py`
- **Acceptance**: R-30 142/142 instances across 6 captures/TFs match bounds/grade/state; all strong-mother/confirmation gates reproduce evidence rows.
- **Test**: `python -m unittest tests.pure.test_sd_rules`
- **Requirements**: FR-047
- **Depends**: none
- **Parallel**: no

### T-014-02 - Render Supply/Demand zones, touches and labels for all eight slots
- **Status**: done 2026-12-16
- **Goal**: Compute touch episodes/time2 and render ABFZ_O/R/T objects with exact names/styles/colors/labels/tooltips; handle cleanup per prefix.
- **Files**: `src/tools/SupplyDemand.mqh`, `tests/fixtures/supply-demand/`, `docs/verification/phase3.md`
- **Acceptance**: C087/C088 51 output objects match (17 zones×3); 142 instances and 90/90 touch checks match R-30; toggle-off restores baseline.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 014 --golden C087,C088` + R-30 TSV
- **Requirements**: FR-047
- **Depends**: T-014-01
- **Parallel**: no
