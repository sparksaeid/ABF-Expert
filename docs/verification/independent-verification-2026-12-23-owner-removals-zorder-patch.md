# Independent patch verification audit - 2026-12-23 (PR #168 / T-003-11, T-003-12, T-020-06)

- Status: **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE (with non-blocking notes)** on audited merge revision `5ca2b29` (PR #168; feature commit `1db60cc`, merge tree identical to PR head) on top of `6ebfc6a` (pre-change main).
- Verifier role: fresh independent non-implementer, read-only audit. No source, test, spec, state, `VERSION`, `CHANGELOG`, `BOARD`, `README`, tag, branch or terminal state was changed; no commits, pushes, merges or live MT5/UI operations were performed. The only created file is this report (compile refreshed ignored build output).
- Audited scope: `6ebfc6a..5ca2b29` (36 files, +292/-216): owner-excluded layout/input/sound removal (`src/panel/PanelLayout.mqh`, `src/core/Inputs.mqh`, `src/ABFExpert.mq5`, runtime handler/sync/persist/state files, deleted `src/diag/Sound.mqh`, 7 pure-test files), z-order/background changes (`PanelControls.mqh`, `DrawdownOverlay.mqh`, `RuntimeSetupUi.mqh`, `Runtime.mqh`, `ToolEngine*.mqh`, `FfNews.mqh`, `Ema.mqh`, `CandleTimer.mqh`), ADR-0003, Q-014, feature 003/020 spec/plan/tasks, `specs/traceability.md` and the live verification record.
- Method note: Codebase Memory/MCP tools were not called per audit instruction; all changed source/tests/specs were read directly and searched locally (MQL5 parser limitation applies). This is a patch-closure audit, not a fresh SRS 16.3 release qualification.

## What was verified

- **Owner exclusions and layout derivation (FR-001, Q-014, ADR-0003):** `PanelLayoutCount()=137` and `BuildPanelLayout` resizes 137 objects. An independent parse confirmed 137 contiguous `AddPanelObject` rows matching the historical R-36 fixture minus `PPUI_SPREAD` and `PPUI_BTN_SOUND` with **0 field differences** and retained order: no coordinate, size, text, tooltip, font, color or style shifts. Only later row indices changed; `PPUI_BTN_KEYS` remains index 36 for the `InpIconButtons=false` fallback, and section y-ranges are unaffected. `PPUI` count drops 131 -> 129; static `ABF_*`/`DDH_*` remain 4/4 (runtime adds `DDH_SESS`, giving the recorded live 5 `DDH_*`).
- **Sound removal and inputs (FR-060 override):** `src/diag/Sound.mqh` is deleted; `InpSoundOnSessions`, `g_rtSoundOn`, sound state/persistence/handler/sync and include are gone. Source search found no sound API/state/module tokens left in `src/`. `Inputs.mqh` declares 87 inputs matching the archived 88-input fixture minus `InpSoundOnSessions` in type/name/order/default (0 mismatches; `InpMagic=990012`, archived fixture/tests retain the 88-input SRS baseline). Historical R-36/R-37 evidence, SRS and input fixture are untouched.
- **Top-layer z-order and background coverage:** `PanelObjectZOrder` assigns 100050 to `ABF_OBJ_BTN`/`ABF_TOGGLE_BTN`, 100001 to `OBJ_EDIT`, and 100000 to all other panel objects (including `ABF_SHIFTMARK` and `ABF_TELEGRAM_TAG`), applied on every `PanelApplyObject`. DDH overlay objects (including `DDH_OPEN`/`DDH_FLOAT`), `DDH_SESS`, `DDH_CTIMER`, EMA box background/chips/grip, setup buttons and `PP_RRLBL` receive 100000; setup lines/text/zones remain `OBJPROP_BACK=true` chart drawings. All **24 direct `ObjectCreate` sites in 15 source files** were enumerated: every chart-tool drawing path is `OBJPROP_BACK=true` at default zorder 0 (generic trend/text/rect helpers, EMA lines/labels, FVG dash, trendlines label, Ichimoku triangles/sessions, news text/lines, setup lines/text/zones, trade labels, TF close lines, scalp lines; remaining tool families use those helpers), while expert panel/overlay/controls remain foreground high-zorder objects. No uncovered foreground chart drawing site remains.
- **Tests/specs/evidence:** Changed tests preserve the historical 139-row R-36 fixture/evidence equality and Appendix B transform checks and the archived 88-input fixture checks, while adding owner-exclusion assertions (137 clone rows, 87 inputs, absent sound module/input/state/control tokens, z-order/background tokens). No test weakening was found. T-003-11, T-003-12 and T-020-06 are recorded with FR-001/FR-060 in feature specs/tasks and traceability; T-020-05 is marked superseded. Source/spec limits hold (all MQL5 files <300 lines, max 299; all spec artifacts <150 lines, max 143).
- **Live record consistency:** `docs/verification/live-panel-owner-removals-2026-12-23.md` is internally consistent with source/fixture: PPUI 131 -> 129 equals two row removals; live 138 = 129 `PPUI` + 4 `ABF` + 5 `DDH` and 123+13+2 = 138 (13 edits, 2 header buttons at 100050, 123 at 100000); EMA arithmetic 1505 lines/labels (5*300+5) + 7 box controls = 1512 and 690 + 1512 = 2202; reference 126+13+2 plus `ABF_SHIFTMARK` at 0 is consistent with the 142-object static reference inventory; reference `PPUI` 134 = clone 129 + 3 historical license rows + the 2 owner-excluded rows. Final tools-off/0 positions/0 orders, pixel-diff and reload statements are implementer-recorded live claims, not independently re-executed (raw captures local-only and uninspected).

## Gates reproduced on `5ca2b29`

| Gate | Command | Result |
|---|---|---|
| MetaEditor compile | `scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5` | 0 errors, 0 warnings |
| Pure tests | `python -m unittest discover -s tests/pure -p "test_*.py"` | 170 passed |
| Process tests | `python -m unittest discover -s tests/process -p "test_*.py"` | 23 passed |
| Fixture parity self-test | `python tests/parity/run_fixture_diff.py --self-test` | self-test OK |
| Fixture parity all | `python tests/parity/run_fixture_diff.py --all` | 14 pairs, 0 diffs |
| Source policy | `python scripts/check_source_policy.py` | OK (91 MQL5 files; one fewer after Sound.mqh removal) |
| Constitution mirror | `python scripts/sync_constitution.py --check` | OK |
| Traceability | `python scripts/check_traceability.py --check` | OK |
| State/release consistency | `python scripts/check_state.py` | OK (self-consistent at released 1.0.7; 1.0.8 sync pending) |
| Redaction tree | `python scripts/check_redaction.py --tree` | clean (420 files) |
| Diff whitespace | `git diff --check 6ebfc6a..5ca2b29` | clean |
| Redaction history (read-only, optional) | `python scripts/check_redaction.py --history` | only previously owner-accepted historical findings (old docs paths/license text and historical images); none on target commits |

Privacy: tree redaction scan passed; manual review of changed files and added diff lines found no account numbers, balances/initial-balance values, tickets, license text, credentials, machine paths or raw capture paths. Only sanitized symbols, counts, colors, coordinates and Magic 990012 appear.

## Findings

No blocking or major findings.

- **Non-blocking N-1 - Expected post-audit 1.0.8 closure metadata sync:** `VERSION`, `specs/state.json` (`release: 1.0.7`, `current_feature: release-1.0.7`, released), `CHANGELOG.md`, `README.md`, `BOARD.md` and tag `v1.0.7` still record released 1.0.7; HEAD is two commits past `6ebfc6a` with no `v1.0.8` tag. Before tagging 1.0.8, sync release/feature closure metadata and the still-old `sound_emulation` decision wording to Q-014/ADR-0003 per FR-PRC-017, then confirm green CI on the release commit.
- **Non-blocking N-2 - Stale count/transcription comments:** `src/core/Inputs.mqh:1` still says "88 expert inputs" while the clone declares 87 (archived reference is 88); `tests/pure/test_panel_layout.py:1-6` module docstring still says the `PanelLayout` table encodes all 139 rows exactly while the test body correctly checks 137 clone rows against the historical 139-row fixture; `docs/verification/live-panel-owner-removals-2026-12-23.md:22` transcribes the footer with single spaces instead of the exact `XAUUSD_l  |  Magic 990012` fixture/source text. Cosmetic documentation precision only; no runtime or test effect.
- **Non-blocking N-3 - Static-contract test boundary and implementer-recorded live evidence:** MQL5 tests are source-token/model checks, so behavioral claims rest on source inspection, compile 0/0 and the live record. Reload, pixel diffs, zorder dump counts, `tools off` and final 0 positions/0 orders were not re-executed; raw captures remain local-only and were not inspected. Recorded arithmetic is internally consistent; live pixel testing covered the active EMA tool only, with all 21 chart-tool families not individually re-swept as disclosed.

## Residual notes

- Codebase Memory/MCP verification was not called per audit instruction, and the implementer's graph-coverage statement in the live record was not re-executed; MQL5 parser limitation applies. Direct source search and independent layout/input/parser checks were used instead.
- Source coverage is complete for all EA-created chart objects; external MT5/third-party chart objects and native indicator plots are outside this source patch. Reference `.ex5` remains unsupported; no decompilation claim.
- Historic R-36/R-37/SRS/88-input artifacts remain archived reference/owner-layout history; clone-only exclusions are authorized by Q-014/ADR-0003. Prior 1.0.0-1.0.7 bounded disclosures remain in force and are not re-certified here.

## Verdict

**PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** for `5ca2b29` (PR #168 / T-003-11, T-003-12, T-020-06). Before tagging `1.0.8`: synchronize `specs/state.json`, `VERSION`, `CHANGELOG.md`, `README.md`, `BOARD.md`, feature-003/020 closure metadata and tag target per FR-PRC-017, then confirm green CI on the release commit. Deployment remains a separate gate.
