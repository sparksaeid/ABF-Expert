# Independent patch verification audit - 2026-12-23 (PR #162 / T-018-06)

- Status: **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE (with non-blocking notes)** on audited merge revision `ed74f77` (PR #162; feature commit `ad7abb0`) on top of `153dc93` (post-1.0.5 current main).
- Verifier role: fresh independent non-implementer, read-only audit. No source, test, spec, state or release file was edited; no commits, branches, tags, pushes, merges or live MT5/UI operations were performed. The only created tracked file is this report (local compile refreshed ignored build output).
- Audited scope: `153dc93..ed74f77` (11 files, +144/-18): `src/themes/Themes.mqh`, `src/engine/RuntimePanelSync.mqh`, `tests/pure/test_theme_palettes.py`, R-21/R-37/R-38 TSVs, `docs/verification/live-theme-parity-2026-12-23.md`, feature 018 spec/plan/tasks and `specs/traceability.md`.
- Method note: Codebase Memory/MCP tools were not called per audit instruction; all changed source/tests/specs were read directly and searched locally (MQL5 parser limitation applies). This is a patch-closure audit, not a fresh SRS 16.3 release qualification.

## What was verified

- **Theme palette and chart display (FR-053):** `ThemeChartColor` adds `candle_bull`/`candle_bear` equal to `up`/`down` in dark and light; `ThemeChartPropertyCount()` returns 13. `ThemeApplyChart` sets `CHART_COLOR_CANDLE_BULL`/`CHART_COLOR_CANDLE_BEAR` alongside the prior 11 color properties plus `CHART_SHOW_GRID=false`, `CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`, `CHART_SHOW_BID_LINE=true`, `CHART_SHOW_ASK_LINE=true` (existing color values unchanged).
- **Selected theme button state:** `RtSyncPanelButtons` sets `PPUI_BTN_TVDARK` border `16777215` when dark and `4997180` otherwise, and `PPUI_BTN_TVLIGHT` the inverse. `RtApplyTheme` sets `g_rtDarkTheme`, applies chart, refreshes tools, then calls `RtSyncPanelButtons`; the click handler routes both TV buttons to `RtApplyTheme`. No code in the change touches these buttons' `STATE`, `COLOR` or `BGCOLOR` (creation keeps `0/16777215/11544476`), so the prior appearance is preserved; both buttons staying `state=0` with a white selected border matches the recorded reference observation.
- **No test weakening:** `tests/pure/test_theme_palettes.py` only tightens/extends assertions (11 -> 13 colors, candle equality to up/down, `return 13;`, R-21 >= 13 rows, display-flag tokens, selected-border assignments, R-21 candle rows). Role palette and cloud-blend assertions are intact; 3 targeted tests pass.
- **Spec/docs/evidence consistency and sanitization:** T-018-06 is `done 2026-12-23` in tasks with FR-053/FR-053 acceptance updated in spec and plan; traceability maps FR-053 to T-018-01/T-018-02/T-018-06. R-21 has candle rows, R-37 records the selected-border row, R-38 records the 15 light/dark display flag values, all matching source constants and `live-theme-parity-2026-12-23.md`. The narrative records final live state light theme, tools off, clone 689 / reference 691 objects (intentional license-row removal), 0 tool/test objects, `0 positions / 0 orders`, and sanitized pixel counts (identical button rows, candle color families, 0 grid/volume/default-candle pixels), with bounded wording for archived-fixture limits and unchanged persistence. Changed files contain no account numbers, balances, tickets, license text, credentials or machine paths; raw captures stay local-only.

## Gates reproduced on `ed74f77`

| Gate | Command | Result |
|---|---|---|
| MetaEditor compile | `scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5` | 0 errors, 0 warnings |
| Pure tests | `python -m unittest discover -s tests/pure -p "test_*.py"` | 168 passed |
| Process tests | `python -m unittest discover -s tests/process -p "test_*.py"` | 23 passed |
| Targeted theme tests | `python -m unittest tests.pure.test_theme_palettes` | 3 passed |
| Fixture parity | `run_fixture_diff.py --self-test`; `--all` | self-test OK; 14 pairs, 0 diffs |
| Source policy | `python scripts/check_source_policy.py` | OK (92 MQL5 files) |
| Traceability | `python scripts/check_traceability.py --check` | OK |
| State/release consistency | `python scripts/check_state.py` | OK |
| Constitution mirror | `python scripts/sync_constitution.py --check` | OK |
| Redaction tree | `python scripts/check_redaction.py --tree` | clean (414 files) |
| Diff whitespace | `git diff --check 153dc93..ed74f77` | clean |

## Findings

No blocking or major findings.

- **Non-blocking N-1 - Expected post-audit 1.0.6 closure metadata sync:** `specs/state.json` still records `1.0.5`/released (`current_feature: release-1.0.5`), `VERSION` is `1.0.5`, `HEAD` is 5 commits past `v1.0.5` with no `v1.0.6` tag, and `CHANGELOG.md`/`README.md`/`BOARD.md` were untouched by the patch. Expected before tagging `1.0.6`; must be completed with green CI on the release commit per FR-PRC-017.
- **Non-blocking N-2 - Static-contract test boundary:** new assertions in `test_theme_palettes.py` are source-token checks (e.g. matching exact `ChartSetInteger` call text and R-21 substrings) consistent with the MQL5-in-Python test boundary; live property values rest on sanitized implementer evidence. Not a weakening.
- **Non-blocking N-3 - Implementer graph evidence not re-run:** the Codebase Memory graph line in the verification record was produced by the implementer and was not re-executed here per audit instruction; source/grep inspection independently confirmed the code claims.

## Residual notes

- Live MT5 property probes, screenshots and pixel counts remain implementer-observed; raw captures are local-only and were not inspected, and no live terminal/UI operations were re-executed by this auditor.
- Candle-body and display flags are recorded as live reference-observed baseline properties, not derived from archived fixtures; theme persistence across reload and role-palette recoloring remain covered by prior R-21 evidence as documented. Prior 1.0.0-1.0.5 bounded disclosures and residuals remain in force and are not re-certified here.

## Verdict

**PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** for `ed74f77` (PR #162 / T-018-06). Before tagging `1.0.6`: synchronize `specs/state.json`, `VERSION`, `CHANGELOG.md`, `README.md`, `BOARD.md`, feature-018 closure metadata and tag target per FR-PRC-017, then confirm green CI on the release commit. Deployment remains a separate gate.
