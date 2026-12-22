# Plan 009 — Chart tools common rules: buttons, draw/cleanup, naming and toggling

**Spec:** `specs/009-chart-tools-common-rules/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Central tool registry/base abstraction owns toggle state, lifecycle hooks (enable/disable/new-bar refresh), immediate redraw dispatch and prefix cleanup; individual tools register under exact prefixes and naming slots.

## Interfaces and contracts
- `ToolRegistry.Register(toolId, prefixes, onEnable, onDisable, onNewBar)`; `Toggle(toolId, on)` runs synchronously and deletes only its prefixes on off.
- `ToolNaming` encodes slot/tf naming contracts: EMA/FIB/POC 0..4, Trendlines `ABFTL_<TF>_*`, ABFTFC slots 0..3.
- `PanelControls` renders active/inactive color states per button and sub-button text including H1 `H4/D1/W1/-`.
- Live 2026-12-22: `PanelLayout.PanelApplySubButtonLabels` and `RtSyncSubButtonLabels` derive sub-button texts from `ToolSubButtonLabels(Period())`; `ToolNaming` maps H1 sub-slots to H4/D1/W1 and rejects `-` slots; `RtToggleMultiToolButton`/draw/sync guards reject invalid slots.

## Files and modules
- `src/tools/ToolRegistry.mqh` — registry, lifecycle, prefix cleanup
- `src/tools/ToolBase.mqh` — shared button/prefix helpers
- `src/tools/ToolNaming.mqh` — timeframe-slot naming contract
- `src/panel/PanelControls.mqh` — button states/sub-button labels
- `tests/pure/test_tool_naming.py`, `test_tool_registry.py` — naming/lifecycle tests

## Data and persistence notes
- Tool states persist via `ABF_<symbol>_<account>_<state>` keys (FR-058); OBJECTS visibility is session-only and resets visible on restart (FR-056).

## Fixture tolerances
- Default FR-TST-001 tolerances; active/inactive colors exact 7457838/4471351; object name prefixes exact; ON/OFF diffs must return baseline.

## Risks and mitigations
- Prefix overlap deletes another tool's objects → prefix ownership uniqueness tests and exact cleanup registry.
- Button label/H1 sub-button mismatch → capture C001–C003/C014/C130 fixtures.
- Synthetic click lag hides toggle bugs → immediate synchronous toggle + slow-click test protocol; lag recorded as artifact only.

## Test strategy
- `python -m unittest tests.pure.test_tool_naming tests.pure.test_tool_registry`
- Fixture diff toggle pairs C025–C108 + C001–C003/C014/C130/R-15.

## Decisions and open items
- FR-038 assumption recorded in `docs/open-questions.md` Q-003; immediate toggling is the safe default.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
