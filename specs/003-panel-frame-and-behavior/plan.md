# Plan 003 — Panel frame, sections, zoom, visibility, drag, persistence and free scroll

**Spec:** `specs/003-panel-frame-and-behavior/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Represent Appendix B/R-36 layout as data, render chart label objects from a geometry model, keep zoom/section/hide/drag transforms pure where possible, and persist state in `src/core/State.mqh` using D-10 keys.

## Interfaces and contracts
- `PanelLayout.mqh` exposes the 137-row clone table derived from R-36 minus owner Q-014 exclusions (`PPUI_SPREAD`/`PPUI_BTN_SOUND`) plus Q-015 x/width justification (R-40 fixture; content x=10..300) + tooltip/text metadata; `PanelFrame.mqh` applies zoom/hide/drag/section transforms.
- `State.mqh`: `ReadGlobal/WriteGlobal` keyed `ABF_<symbol>_<account>_<state>` and `ABF_ACC_<account>_<magic>_initbal`.
- `FreeScroll`: toggles chart Scale fix (Fixed max/min from `InpFreeScrollMax/Min`) and auto-scroll-off-in-past per `InpAutoScrollOffInPast`.

## Files and modules
- `src/panel/PanelLayout.mqh` — Appendix B/R-36 object definitions and geometry
- `src/panel/PanelFrame.mqh`, `PanelSections.mqh`, `PanelControls.mqh` — frame/zoom/hide/drag/sections/controls
- `src/panel/FreeScroll.mqh` — FREE button and auto-scroll-off-in-past
- `src/core/State.mqh` — terminal-global persistence keys
- `tests/pure/test_panel_*.py`, `tests/fixtures/panel/` — layout/zoom/geometry/state tests and fixtures

## Data and persistence notes
- State globals keyed by symbol+account+state, no chart id (D-10); panel restore takes precedence over compiled defaults; OBJECTS visibility session-only.

## Fixture tolerances
- Default FR-TST-001 tolerances; panel geometry/colors/fonts/texts/tooltips exact against Appendix B/R-36 fixture at zoom 1.0.
- R-36 139-object fixture is historical owner-derived exception for license removal: omit PPUI_LIC/LIC_BIG/LIC_DIM, PPUI_BG 312×785, PPUI_* y>42 shift up 15px, PPUI_SPREAD y42 in R-36 history, DDH/header unchanged; clone omits `PPUI_SPREAD`/`PPUI_BTN_SOUND` per Q-014 and justifies x/width per Q-015 (R-40 137 rows: x=10..300 symmetric margins, per-row right edge 300, equal column grids, widened tight text labels); contact-sheet release gate remains.
- Zoom ladder exact: 312×800→284×727→256×654→227×582→199×509→170×436; no-op at 170×436; five `+` restore exact (R-17).

## Risks and mitigations
- Panel geometry drift or hidden controls → fixture diff on R-36 TSV and C001–C024; contact sheet at release.
- Synthetic click/drag misses steps (Persian layout/fast synthetic input) → slow staged drags/clipboard rules from FR-PRC-018; record automation artifact.
- State restore bug across restart → pure state-key tests + C098–C108/R-05 evidence.

## Test strategy
- `python -m unittest tests.pure.test_panel_layout tests.pure.test_panel_zoom tests.pure.test_panel_geometry tests.pure.test_state_keys`
- `python tests/parity/run_fixture_diff.py --feature 003 --golden C001/C004/C008/C012/C020/C098/C108`
- Contact sheet review at release (not Phase 0).

## Decisions and open items
- R-36 owner layout ADR is recorded in SRS D-03/D-13 and mirrored in `docs/verification/evidence/R-36-panel-post-license-layout-adr.md`; Q-014/`docs/adr/0003-owner-remove-spread-and-sound-controls.md` records the owner removal of spread/sound controls (137-row clone layout); Q-015/`docs/adr/0004-owner-justify-panel-content-and-readable-labels.md` records owner justification and readable-label geometry (R-40 137-row clone fixture); no reference-proven claim post-removal.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.

## Live parity correction plan (2026-12-22, release 1.0.1 candidate)
- Update `PanelLayout.mqh` and R-36 fixture/evidence with live Unicode glyphs/tooltip and dynamic SHIFTMARK x formula; update `RuntimeSetupUi.mqh` lock glyphs.
- Update `PanelControls.mqh`/`RuntimePanelSync.mqh`/`RuntimePointer.mqh` to synchronize OBJPROP_STATE + colors for active modes/toggles/OBJECTS/HIDE and keep the shift marker mapped to chart width/shift on chart changes; expand `PanelSections.mqh`/`PanelFrame.mqh` shifts, signed collapse geometry, header arrow text and section3 TV/FREE membership.
- Extend `PanelFrame.mqh` zoom ladder with enlarge levels -1..-3 while preserving baseline 0..5 and persistence; update pure contract tests and sanitized evidence.
- Verify live against the two open MT5 charts (no orders), reload clone, compare object dumps/screenshots, restore reference/clone states; record result in live remediation/readiness docs and release 1.0.1 after independent/gates per workflow.
- Flat control borders (2026-12-23, owner report): set `OBJPROP_BORDER_COLOR = 4997180` on all `OBJ_BUTTON`/`OBJ_EDIT` creations (`PanelControls.mqh`, `RuntimeSetupUi.mqh`, `ToolEngineEma.mqh`) and `OBJPROP_BORDER_TYPE = BORDER_FLAT` on `OBJ_RECTANGLE_LABEL` backgrounds (`PanelControls.mqh`, `ToolEngineEma.mqh`, `DrawdownOverlay.mqh`); sync active EMA chip state 1; add contract tests, live-compare clone border pixels against reference and record sanitized evidence.
- Owner Q-014 removals (2026-12-23): remove `PPUI_SPREAD` ("42 pts") and `PPUI_BTN_SOUND` from clone layout with no coordinate shifts; derive 137-row tests from historical R-36 minus those two; remove sound handler/sync/persist/state/input/module; live reload confirms both absent and remaining panel works.
- Owner top-layer request (2026-12-23): set panel/DDH/EMA-box/setup-control objects to zorder 100000 (edits 100001, header 100050; ABF_SHIFTMARK 100000) so chart/indicator lines (zorder 0) cannot cover the expert; add contract tests and live pixel/zorder verification with an indicator drawn.
- Owner justification request (2026-12-23, Q-015/ADR-0004): justify clone panel content to x=10..300 (symmetric 11px margins in BG), right-align every interactive row to 300, equalize column grids across rows, widen tight text buttons (`HIDE PANEL`, `TRAIL STOP`, `PROFIT TRAIL`, `RISK GUARD`, `PROFIT LIMIT`, `AUTO CLOSE`), widen chart-tool sub-buttons and footer/TFStyle rows; derive R-40 clone fixture preserving R-36 history, add layout tests, live reload and screenshot evidence.
