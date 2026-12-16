# Tasks 009 — Chart tools common rules: buttons, draw/cleanup, naming and toggling

**Spec:** `specs/009-chart-tools-common-rules/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?04 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-009-01 - Implement tool button states and sub-button labels
- **Status**: done 2026-12-16
- **Goal**: Render active/inactive colors and exact button/sub-button texts including H1 `H4/D1/W1/-`.
- **Files**: `src/tools/ToolBase.mqh`, `src/panel/PanelControls.mqh`, `tests/pure/test_tool_naming.py`
- **Acceptance**: Buttons match C001–C003/C014/C025/C130; active=7457838, inactive=4471351; H1 sub-button labels exact.
- **Test**: `python -m unittest tests.pure.test_tool_naming` + fixture trace C001–C003/C014/C025/C130
- **Requirements**: FR-035
- **Depends**: none
- **Parallel**: no

### T-009-02 - Implement tool draw/refresh/cleanup lifecycle by prefix
- **Status**: done 2026-12-16
- **Goal**: Register tools with exact prefixes; draw on toggle-on, refresh on new chart bar, delete only own objects on toggle-off.
- **Files**: `src/tools/ToolRegistry.mqh`, `src/tools/ToolBase.mqh`, `tests/pure/test_tool_registry.py`, `src/objects/ObjectVisibility.mqh`
- **Acceptance**: Each ON/OFF pair diff returns baseline; object names match per-tool prefix contracts; refresh occurs on new bar.
- **Test**: `python -m unittest tests.pure.test_tool_registry` + fixture diff pairs C025–C108
- **Requirements**: FR-036
- **Depends**: none
- **Parallel**: no

### T-009-03 - Implement timeframe-slot naming per family
- **Status**: done 2026-12-16
- **Goal**: Encode slot/TF naming for EMA/FIB/POC 0..4, Trendline `<TF>` names, higher-TF candles 0..3 with no current-TF slot.
- **Files**: `src/tools/ToolNaming.mqh`, `tests/pure/test_tool_naming.py`, `docs/verification/phase3.md`
- **Acceptance**: Slot mappings match C025/C027/C035/C037/C045/C047/C055/C057/C067/C073; names are contract for OBJECTS/cleanup.
- **Test**: `python -m unittest tests.pure.test_tool_naming` + fixture spot checks
- **Requirements**: FR-037
- **Depends**: T-009-02
- **Parallel**: no

### T-009-04 - Make toggles immediate and document synthetic-click lag artifact
- **Status**: done 2026-12-16
- **Goal**: Process panel button clicks synchronously in OnChartEvent without deferred/laggy state; record synthetic lag limitation in verification.
- **Files**: `src/tools/ToolRegistry.mqh`, `src/panel/PanelControls.mqh`, `docs/verification/phase3.md`
- **Acceptance**: Every synthetic/real click toggles immediately; no missed click; lag artifact documented as harness-only assumption FR-038.
- **Test**: Automation click verification with slow holds + code review of synchronous event handler
- **Requirements**: FR-038
- **Depends**: T-009-02
- **Parallel**: no
