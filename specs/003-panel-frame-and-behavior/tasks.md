# Tasks 003 — Panel frame, sections, zoom, visibility, drag, persistence and free scroll

**Spec:** `specs/003-panel-frame-and-behavior/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01–08 closed 2026-12-16; runtime MT5 fixture diff/contact sheet pending as noted in verification)

### T-003-01 - Encode R-36 post-license panel object table
- **Status**: done 2026-12-16
- **Goal**: Create layout data for the 139-object post-license panel fixture and verify object counts/transforms against R-36 TSV.
- **Files**: `src/panel/PanelLayout.mqh`, `tests/pure/test_panel_layout.py`, `tests/fixtures/panel/R-36-layout.tsv`
- **Acceptance**: Table omits three license objects, resizes PPUI_BG to 312×785, shifts PPUI_* y>42 up 15px, keeps header/DDH unchanged.
- **Test**: `python -m unittest tests.pure.test_panel_layout`
- **Requirements**: FR-001
- **Depends**: none
- **Parallel**: no

### T-003-02 - Render panel frame, header and controls with exact tooltips
- **Status**: done 2026-12-16
- **Goal**: Draw and update panel background/title/zoom/OBJECTS/HIDE PANEL/shiftmark/Telegram objects from layout data with captured tooltips.
- **Files**: `src/panel/PanelFrame.mqh`, `src/panel/PanelControls.mqh`, `docs/verification/phase1.md`
- **Acceptance**: Object names/types/positions/colors/texts/tooltips match Appendix B/R-36 at zoom 1.0.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 003 --golden C001-R36`
- **Requirements**: FR-001
- **Depends**: none
- **Parallel**: no

### T-003-03 - Implement section collapse/expand and ALL buttons
- **Status**: done 2026-12-16
- **Goal**: Delete section objects on collapse, shift lower controls up, record 193px all-collapsed height; + ALL restores captured geometry.
- **Files**: `src/panel/PanelSections.mqh`, `src/panel/PanelFrame.mqh`, `tests/pure/test_panel_sections.py`
- **Acceptance**: C004/C006 collapse diffs and C007 restore behavior match; collapse deletes objects rather than hiding.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 003 --golden C004,C006,C007`
- **Requirements**: FR-002
- **Depends**: T-003-02
- **Parallel**: no

### T-003-04 - Implement six-level zoom ladder and restore
- **Status**: done 2026-12-16
- **Goal**: Apply whole-panel scale steps `-`/`+` with minimum no-op at 170×436 and exact restore after five `+` clicks.
- **Files**: `src/panel/PanelFrame.mqh`, `tests/pure/test_panel_zoom.py`, `tests/fixtures/panel/R-17-zoom-levels.tsv`
- **Acceptance**: Dumps match 312×800→284×727→256×654→227×582→199×509→170×436; further `-` no-op; restore exact.
- **Test**: `python -m unittest tests.pure.test_panel_zoom && python tests/parity/run_fixture_diff.py --feature 003 --golden C008-C011,R-17`
- **Requirements**: FR-003
- **Depends**: T-003-02
- **Parallel**: no

### T-003-05 - Implement HIDE PANEL / show with DD overlay preserved
- **Status**: done 2026-12-16
- **Goal**: Remove all panel objects except four on hide, leave four DDH objects untouched, restore panel exactly on show.
- **Files**: `src/panel/PanelFrame.mqh`, `tests/pure/test_panel_visibility.py`
- **Acceptance**: Hide leaves exactly ABF_OBJ_BTN, ABF_SHIFTMARK, ABF_TELEGRAM_TAG, ABF_TOGGLE_BTN; show restores objects; DD overlay unchanged.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 003 --golden C012,C013`
- **Requirements**: FR-004
- **Depends**: T-003-02
- **Parallel**: no

### T-003-06 - Implement panel drag geometry shift
- **Status**: done 2026-12-16
- **Goal**: Shift every panel object by drag delta while keeping top-left anchor; support slow staged drags for automation.
- **Files**: `src/panel/PanelFrame.mqh`, `tests/pure/test_panel_geometry.py`, `docs/verification/phase1.md`
- **Acceptance**: Staged drag delta shifts all panel objects; drag crossing header obeys C020 semantics.
- **Test**: `python -m unittest tests.pure.test_panel_geometry && python tests/parity/run_fixture_diff.py --feature 003 --golden C020-C024`
- **Requirements**: FR-005
- **Depends**: T-003-02
- **Parallel**: no

### T-003-07 - Persist panel state and values in terminal globals
- **Status**: done 2026-12-16
- **Goal**: Implement D-10 global read/write keys for panel values, armed toggles, zoom, position, collapsed sections and account init balance.
- **Files**: `src/core/State.mqh`, `src/panel/PanelFrame.mqh`, `tests/pure/test_state_keys.py`
- **Acceptance**: Re-attach/restart restores captured state; missing global follows observed fresh-attach/restore rule; account init balance key matches D-10.
- **Test**: `python -m unittest tests.pure.test_state_keys` + evidence C098/C108/R-05
- **Requirements**: FR-006
- **Depends**: T-003-02
- **Parallel**: no

### T-003-08 - Implement FREE button and auto-scroll-off-in-past
- **Status**: done 2026-12-16
- **Goal**: Toggle chart scale fix with `InpFreeScrollMax/Min`; turn auto-scroll off into past only when `InpAutoScrollOffInPast=true`.
- **Files**: `src/panel/FreeScroll.mqh`, `src/panel/PanelFrame.mqh`, `tests/pure/test_free_scroll.py`
- **Acceptance**: Button state/color matches C016/C017; PageUp into past clears auto-scroll when true and keeps window; false stays current; values match R-31/R-32.
- **Test**: `python -m unittest tests.pure.test_free_scroll && python tests/parity/run_fixture_diff.py --feature 003 --golden C016,C017`
- **Requirements**: FR-061
- **Depends**: T-003-02
- **Parallel**: no

### T-003-09 - Correct live panel glyphs, pressed states, section behavior and enlarge zoom
- **Status**: done 2026-12-22
- **Goal**: Match live reference panel appearance/behavior reported by owner: Unicode icons/arrows, flat pressed active buttons and mode colors, correct collapse/expand geometry/arrows, dynamic shift marker and enlarge zoom levels.
- **Files**: `src/panel/PanelLayout.mqh`, `src/panel/PanelControls.mqh`, `src/panel/PanelSections.mqh`, `src/panel/PanelFrame.mqh`, `src/engine/RuntimePanelSync.mqh`, `src/engine/RuntimePointer.mqh`, `src/engine/RuntimeSetupUi.mqh`, `tests/pure/test_panel_*.py`, `tests/fixtures/panel/R-36-layout.tsv`, `docs/verification/evidence/R-36-panel-post-license-layout.tsv`, `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`, `docs/verification/live-panel-parity-2026-12-22.md`
- **Scope note**: one coherent live UI defect chain (panel layout/state/sections/zoom) required coordinated source, fixture/evidence and test updates beyond the <=5-file guideline; no unrelated behavioral changes.
- **Acceptance**: live reference glyphs/codepoints, button state/colors, collapse shifts/arrows and observed enlarge scale levels reproduced on clone; pure tests and compile 0/0; live pair screenshot/dump comparison recorded.
- **Test**: `python -m unittest tests.pure.test_panel_layout tests.pure.test_panel_render tests.pure.test_panel_sections tests.pure.test_panel_zoom tests.pure.test_panel_geometry tests.pure.test_panel_input_options`
- **Requirements**: FR-001, FR-002, FR-003, FR-004
- **Depends**: T-003-02, T-003-03, T-003-04
- **Parallel**: no

### T-003-10 - Match reference flat control borders (no 3D bevel)
- **Status**: done 2026-12-23
- **Goal**: Owner reported reference buttons appear flat while clone buttons look 3D; match reference flat borders on all buttons/edits (`OBJPROP_BORDER_COLOR=4997180`: panel, setup lock controls, EMA box chips) and rectangle labels (`OBJPROP_BORDER_TYPE=BORDER_FLAT`: panel background/headers/separators, EMA box, DDH box), fix observed active EMA chip `OBJPROP_STATE=1` pressed state, and verify live.
- **Files**: `src/panel/PanelControls.mqh`, `src/engine/RuntimeSetupUi.mqh`, `src/engine/ToolEngineEma.mqh`, `src/risk/DrawdownOverlay.mqh`, `tests/pure/test_panel_render.py`, `specs/003-panel-frame-and-behavior/{spec,plan,tasks}.md`, `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`, `docs/verification/live-panel-flat-controls-2026-12-23.md`
- **Acceptance**: Reference pixel border uniform RGB 60,64,76 (4997180); clone border pixels/UI match on panel buttons/edits and rectangle labels with no 3D light/dark bevel; EMA chip active state/pressed interior matches reference; compile 0/0, tests/gates green; final live state clean flat 0 positions / 0 orders.
- **Test**: `python -m unittest tests.pure.test_panel_render tests.pure.test_setup_style tests.pure.test_ema_names`
- **Evidence**: `docs/verification/live-panel-flat-controls-2026-12-23.md`
- **Requirements**: FR-001
- **Depends**: T-003-02, T-003-09
- **Parallel**: no

### T-003-11 - Remove owner-excluded spread label and sound button
- **Status**: done 2026-12-23
- **Goal**: Owner directed removing the "42 pts" label (`PPUI_SPREAD`) and robot sound on/off button (`PPUI_BTN_SOUND`) from the clone because no robot sound is wanted; remove sound input/state/subsystem too, keep all other panel geometry unchanged (137-row clone layout derived from historical R-36 139 rows), and verify live.
- **Files**: `src/panel/PanelLayout.mqh`, `src/core/Inputs.mqh`, `src/engine/RuntimePanel.mqh`, `src/engine/RuntimePanelSync.mqh`, `src/engine/RuntimePersist.mqh`, `src/engine/RuntimeState.mqh`, `src/ABFExpert.mq5`, `src/diag/Sound.mqh` (removed), `tests/pure/test_panel_layout.py`, `test_panel_render.py`, `test_panel_visibility.py`, `test_panel_input_options.py`, `test_runtime_integration.py`, `test_inputs_contract.py`, `test_sound_state.py`, `specs/003-panel-frame-and-behavior/{spec,plan,tasks}.md`, `specs/020-diagnostics-hotkeys-persistence-sound/{spec,plan,tasks}.md`, `docs/adr/0003-owner-remove-spread-and-sound-controls.md`, `docs/open-questions.md`, `docs/verification/live-panel-owner-removals-2026-12-23.md`
- **Acceptance**: Live clone has no `PPUI_SPREAD`/`PPUI_BTN_SOUND`, no sound input/state/module, panel renders remaining controls with geometry unchanged and object count reduced by 2; historical R-36 fixture/evidence/R-37 remain untouched 139-row history; clone 87 inputs referenced; compile 0/0, tests/gates green; final live state tools off, 0 positions / 0 orders.
- **Test**: `python -m unittest tests.pure.test_panel_layout tests.pure.test_panel_render tests.pure.test_panel_visibility tests.pure.test_panel_input_options tests.pure.test_inputs_contract tests.pure.test_sound_state tests.pure.test_runtime_integration`
- **Evidence**: `docs/verification/live-panel-owner-removals-2026-12-23.md`
- **Requirements**: FR-001, FR-060
- **Depends**: T-003-02, T-020-05
- **Parallel**: no

### T-003-12 - Raise expert panel and overlays above chart/indicator lines
- **Status**: done 2026-12-23
- **Goal**: Owner requested the expert be on the highest layer so indicator/chart lines cannot cover it; set panel/DDH/EMA-box/setup controls zorder 100000, edits 100001, header controls 100050, ABF_SHIFTMARK 100000; keep chart tools at zorder 0 below the panel and verify live pixels/zorder.
- **Files**: `src/panel/PanelControls.mqh`, `src/risk/DrawdownOverlay.mqh`, `src/engine/ToolEngineEma.mqh`, `src/engine/RuntimeSetupUi.mqh`, `src/engine/Runtime.mqh`, `src/tools/CandleTimer.mqh`, `tests/pure/test_panel_render.py`, `specs/003-panel-frame-and-behavior/{spec,plan,tasks}.md`, `docs/verification/live-panel-owner-removals-2026-12-23.md`
- **Acceptance**: Live clone panel/DD/header/EMA/setup controls carry zorder 100000/100001/100050 (shiftmark 100000), chart tool objects remain zorder 0, and with an indicator/tool drawn across the chart panel pixels remain uncovered/clickable; compile 0/0, tests/gates green; final clean state 0 positions / 0 orders.
- **Test**: `python -m unittest tests.pure.test_panel_render tests.pure.test_ema_names tests.pure.test_runtime_integration`
- **Evidence**: `docs/verification/live-panel-owner-removals-2026-12-23.md`
- **Requirements**: FR-001
- **Depends**: T-003-02, T-003-10
- **Parallel**: no

### T-003-13 - Justify owner panel content and widen tight labels
- **Status**: done 2026-12-23
- **Goal**: Owner requested both-side justification of expert UI content and fully visible button labels (right side had recessed edges while left buttons aligned). Set clone panel content bounds x=10..300 (width 290, symmetric 11px margins in PPUI_BG), right-align every interactive row to x=300 with equal column grids/gaps, widen tight text buttons (HIDE PANEL w76, TRAIL STOP w74, PROFIT TRAIL w78, RISK GUARD w75, PROFIT LIMIT w77, AUTO CLOSE w80), chart-tool sub-buttons 45px, TFStyle alternate row 5x54px, footer 44px buttons; preserve all 137 names/order/y/heights/texts/fonts/colors and historical R-36/R-37/R-31/SRS; derive R-40 clone fixture.
- **Files**: `src/panel/PanelLayout.mqh`, `tests/pure/test_panel_layout.py`, `test_line_setup.py`, `test_panel_input_options.py`, `tests/fixtures/panel/R-40-owner-justified-clone-layout.tsv`, `docs/verification/evidence/R-40-owner-justified-clone-layout.tsv`, `docs/adr/0004-owner-justify-panel-content-and-readable-labels.md`, `docs/open-questions.md`, `specs/003-panel-frame-and-behavior/{spec,plan,tasks}.md`, `docs/verification/live-panel-owner-justify-2026-12-23.md`
- **Acceptance**: clone table matches R-40 owner-justified fixture exactly; every button/edit row ends at x=300 and section backgrounds/separators span x=10..300; tight labels have widened buttons/minimum padding; historical fixtures unchanged; live reload dump/screenshot shows even right edge and full button texts with debug off; compile 0/0, tests/gates green; final state tools off 0 positions / 0 orders.
- **Test**: `python -m unittest tests.pure.test_panel_layout tests.pure.test_line_setup tests.pure.test_panel_input_options tests.pure.test_panel_render tests.pure.test_panel_visibility tests.pure.test_panel_sections tests.pure.test_panel_geometry tests.pure.test_panel_zoom`
- **Evidence**: `docs/verification/live-panel-owner-justify-2026-12-23.md`
- **Requirements**: FR-001
- **Depends**: T-003-12
- **Parallel**: no
