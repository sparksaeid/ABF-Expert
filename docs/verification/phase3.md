# Verification — Phase 3 chart tools (features 009–010…)

- Date: 2026-12-16 · Tier: T3 · Source: `docs/source/SRS.md` v3.13

## Feature 009 — chart-tools common rules (T-009-01…04)

- Added `src/tools/ToolBase.mqh` (ToolBar struct, active/inactive button colors 7457838/4471351, H1 sub-button labels `H4/D1/W1/-`, strict fractal/ATR helpers), `src/tools/ToolNaming.mqh` (EMA/FIB/POC slots 0..4, TFC slots 0..3 no current slot, TF names), `src/objects/ObjectVisibility.mqh` (exact 17-prefix R-15 list, visibility toggle via OBJPROP_TIMEFRAMES), `src/tools/ToolRegistry.mqh` (17 built-in registrations, prefix cleanup, synchronous button click, new-bar refresh check); `PanelControls.mqh` adds active button color apply.
- Added `tests/pure/test_tool_naming.py`, `tests/pure/test_tool_registry.py`; total pure tests now 90 pass.
- MetaEditor temp-wrapper compile: `Result: 0 errors, 0 warnings`; source policy scans 34 MQL5 files clean (no `ABFKA`; panel/DDH non-tool objects excluded from OBJECTS).
- FR-038 immediate toggling applied (no timer/deferred handler in registry); synthetic-click lag documented as harness artifact. Runtime MT5 fixture diff pairs C025–C108/C001–C003/C014/C130 remain pending release-gate capture evidence.
