# Independent patch verification audit - 2026-12-22 (PR #134 / T-003-09)

- Status: **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE (with non-blocking minor findings)** on audited merge commit `9e2ab94` (PR #134; branch commit `d10e46f`) on top of the released `1.0.0` baseline `d2d41da` / tag `v1.0.0` -> `ec6e26b`.
- Verifier role: fresh independent non-implementer, read-only audit. No source, test, state, spec or release file was edited; no commits, branches, tags, pushes, merges or live MT5 operations/terminal clicks were performed. The only created tracked file is this report (the local compile gate refreshed ignored build output). Tracked working tree was clean before and after the audit except this report.
- Audited scope: PR #134 diff `d2d41da..9e2ab94` (20 files): `src/panel/PanelFrame.mqh`, `PanelControls.mqh`, `PanelLayout.mqh`, `PanelSections.mqh`, `src/engine/RuntimePanelSync.mqh`, `RuntimePointer.mqh`, `RuntimeSetupUi.mqh`, the five changed `tests/pure/test_panel_*.py` files, R-36 fixture/evidence, new R-37 evidence, `live-panel-parity-2026-12-22.md`, feature 003 spec/plan/tasks and `specs/traceability.md`.

## Verifier role and graph evidence

- Project `abf-expert` confirmed in `list_projects` (root matches the audited checkout, branch `main`, 3659 nodes / 8115 edges).
- `index_status`: `ready`; generation/indexed_at `2026-12-22T07:21:49Z`; 3659 nodes / 8115 edges; `generation_matches=true`, `recording_status=complete`; hash records complete.
- Limitations: docs/scripts/tools excluded by design; non-MQL5 `parse_partial` `.specify/scripts/powershell/common.ps1` lines 421/425 remains recorded; MQL5 parser limitation applies. `check_index_coverage` on the seven changed MQL5 paths plus unchanged context `RuntimePanel.mqh` returned `no_recorded_issue` / `freshness=not_tracked` / `read_source_and_reindex`; the five changed pure-test paths returned `no_recorded_issue` / `freshness=metadata_changed`. `search_graph` returned 0 MQL5 panel symbols (known parser limitation), so all changed source, tests, fixture/evidence and specs were inspected directly (FR-PRC-006 source fallback).

## Gates reproduced on `9e2ab94`

- MetaEditor compile (`scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5`): **0 errors, 0 warnings**.
- Pure tests (`python -m unittest discover -s tests/pure -p "test_*.py"`): **167 passed**, exit 0.
- Process tests (`python -m unittest discover -s tests/process -p "test_*.py"`): **23 passed**, exit 0.
- Fixture parity: `run_fixture_diff.py --self-test` **OK**; `--all` **14 pair(s), 0 diff(s)**.
- Source policy: **OK (92 MQL5 files scanned)**.
- Constitution mirror: **OK**; traceability: **OK**; state/release consistency: **OK**; redaction tree: **402 files scanned, clean**.
- History redaction scan (read-only): only the previously owner-accepted findings remain — Q-004 machine-path old commits (`422e94e`, `61a665f`, `52a8625`), Q-005 license-row text (`1b1c4e5`), Q-009 historical image blobs (`fd2759d`); no new findings, no history rewrite.
- `git diff --check`: clean.
- Line limits: changed spec artifacts max 93 lines (`specs/003-panel-frame-and-behavior/tasks.md`, <150); all spec artifacts <150. Source: **one violation** — `src/panel/PanelFrame.mqh` is exactly 300 lines (limit `<300`, see Minor M-1).
- R-36 fixture and evidence files are byte-identical (139 data rows, 17,530 bytes).
- Geometry cross-check (source-faithful simulation of `PanelComputeObject` over all 16 collapse masks at zoom 0, 1, -1, -2, -3): all surviving objects stay inside `PPUI_BG`, collapsed header bars land at expected y positions, arrows switch U+25B6/U+25BC, and `PPUI_BG` heights match `785 - collapsed shifts` and scaled clone values (856/927/999 for zoom -1/-2/-3).

## Findings

No blocking or major findings were found.

### Minor M-1 - `PanelFrame.mqh` exceeds the `<300` source line rule
`src/panel/PanelFrame.mqh` is 300 lines after the change (297 on `d2d41da`), one over the constitution/AGENTS limit `<300`. `tests/pure/test_panel_render.py` uses `assertLessEqual(..., 300)`, which explicitly allows 300 and masks the violation. **Remediation:** compact one comment/blank line (or split) to <=299 lines and tighten the test to `<300` in the closure/cleanup commit.

### Minor M-2 - New zoom "behavioral mirror" is tautological; new assertions are mostly static tokens
`tests/pure/test_panel_zoom.py` builds `sizes` by indexing the same `enlarged = [341, 369, 398]` literal it then asserts and checks Python `max(-3, ...)`, so it cannot fail if MQL5 `PanelZoomStep/PanelClampZoom/PanelZoomWidth/PanelZoomHeight` behavior changes. Other new test additions are largely source-token presence checks (e.g., mode-button function names and `OBJPROP_STATE` fragments) rather than branch/formula checks; there is no direct test of the clone BG height transform `785 * zoomHeight / 800` (856/927/999) or active/inactive mode-color selection. Static token tests are partly constrained by the known MQL5-in-Python limitation, and source inspection confirms the current implementation is correct, so this is non-blocking. **Remediation:** replace the self-referential loop with independent expected-value/formula assertions and add source-branch or mirror checks for the negative zoom geometry and mode-button states/colors.

### Minor M-3 - Sanitized evidence precision gaps (non-blocking)
- Extending `PanelSectionOf` upper bound from `<738` to `<764` places `PPUI_BTN_FREE` (y=738, same row as TV DARK/LIGHT) in CHART TOOLS, so it is deleted/restored with section 3. R-37 and the live record explicitly state only that TV DARK/LIGHT disappear; FREE membership is not explicitly recorded for reference or clone. Likely consistent with the row layout, but the evidence should state it or verify it.
- R-36 fixture/evidence retains the captured active `PPUI_BTN_MARKET` colors (16750848/16777215), while runtime `RtSyncPanelButtons` now forces inactive gray (4471351/12828350) whenever no setup is active, matching the live reference. This is correct runtime behavior, but the fixture/evidence note should make explicit that R-36 is the static layout table and that mode buttons are overridden at runtime (or update the baseline row if the fixture is intended as a runtime dump).
- Wording nit: the live record says HIDE PANEL removed all `PPUI_*` panel objects "except 4 headers"; the four retained header controls are `ABF_*`, not `PPUI_*`. No functional impact.

### Minor M-4 - Patch-release metadata/docs are not yet synchronized for `1.0.1`
`specs/state.json` still records release `1.0.0`/`released`, `feature_003.done_tasks` ends at `T-003-08`, `merged_prs` ends at PR #132, and `environment` cites Codebase Memory `2026-12-21T23:01:03Z` / 3643 nodes / 8081 edges (live index is `2026-12-22T07:21:49Z` / 3659 / 8115). `VERSION`, `CHANGELOG.md`, `README.md` and `BOARD.md` still describe `1.0.0`/`v1.0.0`. This is expected before the post-audit closure PR, not a panel defect. Also, plan/tasks list `src/engine/RuntimePanel.mqh` among files while the commit does not modify it, and T-003-09 spans 20 files versus the <=5-file task guideline; record the closure metadata and (optionally) the scope note. **Required before tagging 1.0.1:** sync state (T-003-09 done, PR #133/#134 merges, CI runs, graph generation/counts, patch release decision), `VERSION` `1.0.1`, `CHANGELOG [1.0.1]`, README/BOARD/matrix, and tag only after green CI on the release commit per FR-PRC-017.

## Live evidence honesty and residuals

- `docs/verification/live-panel-parity-2026-12-22.md` and `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv` are internally consistent with the source formulas/constants: collapse shifts 148/97/96/266 sum 607, reference 800-607=193 and clone 785-607=178, clone collapsed header bars 49/77/104/132 and footer 159, enlarge widths/heights 341x872 / 369x945 / 398x1018 and clone BG heights 856/927/999, shift-marker formula `round(1704*(1-0.2023))=1359`, and the documented state/color tables match `RuntimePanelSync.mqh`/`PanelFrame.mqh`.
- The record labels itself implementer live verification and explicitly requires independent verification before release closure; it does not self-certify release. Disclosed residuals are honest and bounded: reference `.ex5` unsupported by REA/no decompilation; owner D-03/D-13 post-license derived layout (not reference-observed post-removal); clone enlarged BG heights 16-19 px shorter than licensed reference; font metrics at enlarge levels visual-equivalent not reference-measured exact; raw screenshots/captures local-only. The 1-px live-reference baseline offset versus C001-derived coordinates is visible in R-37 and not hidden.
- No account numbers, balances, initial-balance values, tickets, license text/countdowns, credentials, machine paths or raw logs were found in the changed files; redaction gates pass.
- Raw screenshots and captures (`UI-DIAG-20261222`, C001/C057/C108 etc.) are local-only and untracked; this verifier did not inspect them and performed no live MT5/UI operations. Live clone-result claims are therefore consistent with source/sanitized evidence but remain implementer-observed, not independently re-executed in MT5.

## Verdict

**PASS / QUALIFIED FOR PATCH RELEASE CLOSURE (with non-blocking minor findings)** for `9e2ab94` / PR #134. The panel parity fix is logically consistent, compiles 0/0, passes all automated gates, and is supported by sanitized implementer live evidence with honest residuals. Before tagging `1.0.1`, complete closure metadata/status sync (M-4), preferably include the one-line source-limit fix (M-1), replace the tautological zoom mirror (M-2), clarify the minor evidence notes (M-3), and obtain green CI on the final release commit.
