# Tasks 012 — BOS / CHoCH structure tool

**Spec:** `specs/012-chart-tools-structure/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; bounded internal residuals/runtime MT5 parity pending as noted in verification)

### T-012-01 - Implement BOS/CHoCH pivot, break and trend-state rules
- **Status**: done 2026-12-16
- **Goal**: Detect strict ±5 pivots, first M1 close crossing pivot, direction and running BOS/CHoCH trend state with chronological shared indices.
- **Files**: `src/tools/Structure.mqh`, `src/tools/StructureMath.mqh`, `tests/pure/test_structure_rules.py`
- **Acceptance**: R-20 18/18 rows match: pivot start, first-close break bar, direction, BOS/CHoCH type and chronological indices; initial trend bearish.
- **Test**: `python -m unittest tests.pure.test_structure_rules`
- **Requirements**: FR-045
- **Depends**: none
- **Parallel**: no

### T-012-02 - Render structure objects with exact styles, colors and labels
- **Status**: done 2026-12-16
- **Goal**: Create shared `ABFSTR_L_<i>`/`ABFSTR_T_<i>` objects with exact BOS/CHoCH styles, widths, colors, mixed-case text and cleanup.
- **Files**: `src/tools/Structure.mqh`, `tests/fixtures/structure/`, `docs/verification/phase3.md`
- **Acceptance**: C079/C081/C082 object counts/styles/widths/colors/text match; toggle-off deletes only ABFSTR objects and baseline returns.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 012 --golden C079,C081,C082`
- **Requirements**: FR-045
- **Depends**: T-012-01
- **Parallel**: no
