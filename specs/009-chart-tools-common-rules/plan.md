# Plan 009 — Chart tools common rules: buttons, draw/cleanup, naming and toggling

**Spec:** `specs/009-chart-tools-common-rules/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Central tool registry/base abstraction owns toggle state, lifecycle hooks (enable/disable/new-bar refresh), immediate redraw dispatch and prefix cleanup; individual tools register under exact prefixes and naming slots.

## Interfaces and contracts
- `ToolRegistry.Register(toolId, prefixes, onEnable, onDisable, onNewBar)`; `Toggle(toolId, on)` runs synchronously and deletes only its prefixes on off.
- `ToolNaming` encodes slot/tf naming contracts: EMA/FIB/POC 0..4, Trendlines `ABFTL_<TF>_*`, ABFTFC slots 0..3, all mapped from a floor chart-TF index over the standard ladder `M1/M5/M15/M30/H1/H4/D1/W1`.
- `PanelControls` renders active/inactive color states per button and dynamic sub-button text (`-` beyond W1).
- Live 2026-12-22/23: `PanelLayout.PanelApplySubButtonLabels` and `RtSyncSubButtonLabels` derive sub-button texts from `ToolSubButtonLabels(Period())` and update `g_rtPanelBase`; `ToolNaming` floors any chart TF to the ladder (M2-M4->M1, M6/M10/M12->M5, M20->M15, H2/H3->H1, H6/H8/H12->H4, MN1->W1) and rejects out-of-range slots; `RtToggleMultiToolButton`/draw/sync guards reject invalid slots.

## Files and modules
- `src/tools/ToolRegistry.mqh` — registry, lifecycle, prefix cleanup
- `src/tools/ToolBase.mqh` — shared button/prefix helpers and dynamic sub-button labels
- `src/tools/ToolNaming.mqh` — chart-TF ladder floor, timeframe-slot naming/validity contract
- `src/panel/PanelControls.mqh` — button states/sub-button labels
- `src/engine/RuntimePanelSync.mqh` — runtime label sync and base-array refresh
- `tests/pure/test_tool_naming.py`, `test_tool_registry.py`, `test_tf_subbuttons.py` — naming/ladder/lifecycle tests

## Data and persistence notes
- Tool states persist via `ABF_<symbol>_<account>_<state>` keys (FR-058); OBJECTS visibility is session-only and resets visible on restart (FR-056).

## Fixture tolerances
- Default FR-TST-001 tolerances; active/inactive colors exact 7457838/4471351; object name prefixes exact; ON/OFF diffs must return baseline.

## Risks and mitigations
- Prefix overlap deletes another tool's objects → prefix ownership uniqueness tests and exact cleanup registry.
- Button/sub-button mismatch across chart TFs → R-39 ladder table + C001–C003/C014/C130 fixtures and live probes; floor buckets tested for all 21 chart timeframes.
- Synthetic click lag hides toggle bugs → immediate synchronous toggle + slow-click test protocol; lag recorded as artifact only.

## Test strategy
- `python -m unittest tests.pure.test_tool_naming tests.pure.test_tool_registry tests.pure.test_tf_subbuttons`
- Fixture diff toggle pairs C025–C108 + C001–C003/C014/C130/R-15; live R-39 table and `live-dynamic-tf-subbuttons-2026-12-23.md`.

## Decisions and open items
- FR-038 assumption recorded in `docs/open-questions.md` Q-003; immediate toggling is the safe default.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
