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

### T-014-03 - Match live H1 Supply/Demand slot filtering and right-edge time
- **Status**: done 2026-12-22
- **Goal**: Draw only TF slots >= chart TF and set zone/label time2 to current chart bar + 40 current-TF periods.
- **Files**: `src/engine/ToolEngineRsiSd.mqh`, `tests/pure/test_tool_engine.py`, `tests/pure/test_sd_rules.py`, `specs/014-chart-tools-supply-demand/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone SUPPLY/DEMAND produces 45/45 objects matching reference (H1 3, H4 4, D1 6, W1 2 zones; geometry, tooltips, styles, colors, labels, time2 Dec24 11:00); compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_sd_rules tests.pure.test_tool_engine`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-047
- **Depends**: T-014-02
- **Parallel**: no
