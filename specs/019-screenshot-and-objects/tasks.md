# Tasks 019 — Screenshot journal and OBJECTS visibility

**Spec:** `specs/019-screenshot-and-objects/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-019-01 - Implement SCREENSHOT toggle and delayed entry/exit journal capture
- **Status**: done 2026-12-16
- **Goal**: Save chart PNG at trade ENTRY/EXIT (including partial/full exits) after InpShotDelayMs with exact filename/log; toggle itself creates no file.
- **Files**: `src/shots/ScreenshotJournal.mqh`, `src/core/Log.mqh`, `tests/pure/test_screenshot_names.py`, `tests/fixtures/screenshots/`
- **Acceptance**: C129 toggle produces no file; C145/C152/C153/C165-style events create files with observed naming/log; no extra file I/O paths.
- **Test**: `python -m unittest tests.pure.test_screenshot_names` + manifest/log traces C129/C145/C152/C153/C165/R-01/R-04
- **Requirements**: FR-055
- **Depends**: none
- **Parallel**: no

### T-019-02 - Implement OBJECTS visibility over exact tool prefixes with session reset
- **Status**: done 2026-12-16
- **Goal**: Toggle visibility of all objects matching the 17-prefix allowlist; exclude panel controls, DD overlay and setup controls; reset visible on restart; button state/color transitions.
- **Files**: `src/objects/ObjectVisibility.mqh`, `src/tools/ToolRegistry.mqh`, `tests/pure/test_tool_prefixes.py`
- **Acceptance**: C098/C099/C100 sequence matches; live all-tools dump contains only listed prefixes and no ABFKA; M1 Key Levels none, H1 ABFKL present; after restart button inactive/visible.
- **Test**: `python -m unittest tests.pure.test_tool_prefixes` + fixture/manifest traces C098–C100/C130/R-15
- **Requirements**: FR-056
- **Depends**: none
- **Parallel**: no
