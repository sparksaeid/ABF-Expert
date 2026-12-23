# Release board - ABF Expert

- Release status: `released`
- Target release: `1.0.10` (Tier 3; live Daily/Total DD sync and live seconds session countdown patch over `1.0.9`)
- Phase: 5 - parity closure and release complete (release `1.0.10`, annotated tag `v1.0.10`; prior releases `1.0.9`/`1.0.8`/`1.0.7`/`1.0.6`/`1.0.5`/`1.0.4`/`1.0.3`/`1.0.2`/`1.0.1`/`1.0.0` tags `v1.0.9`/`v1.0.8`/`v1.0.7`/`v1.0.6`/`v1.0.5`/`v1.0.4`/`v1.0.3`/`v1.0.2`/`v1.0.1`/`v1.0.0`; fresh independent dd-session-sync-patch audit PASS on `1134aa3`)
- Decision: **released 1.0.10**; all gates below are met with the recorded bounded/disclosed
  residuals (including prior live sweep probes, flattened controls, theme property/pixel comparison, 21-chart-TF dynamic sub-button labels, owner-excluded spread/sound/top-layer panel changes, owner-justified panel geometry/label padding and live DD/session countdown sync). `python scripts/check_state.py` enforces agreement between this board, `README.md`,
  `CHANGELOG.md`, `specs/state.json`, `VERSION` and the git tag.

## SRS 16.3 qualification gates

| Gate | Status | Evidence / remaining action |
|---|---|---|
| Requirements proven or bounded with owner acceptance | Pass with disclosures | All 97 traceability rows mapped; third fresh independent audit PASS on `a243ad0` (`docs/verification/independent-verification-2026-12-22-third.md`); Q-007 resolved 2026-12-18 then live 2026-12-22 build6416 0.618-0.786 override; Q-008 resolved 2026-12-18; Q-004/Q-005/Q-009 historical redaction deviations accepted without rewrite; Q-010 owner presence waived for clean 2026-12-21 smoke; Q-011 clone zoom key isolation recorded; Q-012 bounded input semantics recorded (`q012_bounded_r2_input_semantics`); bounded residuals and controlled-test disclosures remain non-parity and are not claimed exact parity |
| MetaEditor compile 0 errors / 0 warnings | Pass | `scripts/compile_mql5.ps1` result `0 errors, 0 warnings` on third-audited code `a243ad0` and re-run locally on release closure PR #131 |
| CI green on release commit | Pass on release closure PR #131 / main | PR #131 PR CI run `50920166558` succeeded on release commit `ec6e26b` (tag `v1.0.0`); post-merge main CI run `50920250495` succeeded on `88b1c3c`; all gates green (compile 0/0 verified locally on Windows) |
| Fixture suite / independent verification | PASS on `a243ad0` | 14 fixture pairs / 0 diffs (13 full + scoped R12 RSI segments); 167 pure + 23 process tests; source policy 92 MQL5 files; all 88 inputs referenced. Third fresh 2026-12-22 non-implementer audit on `a243ad0` returned **PASS / QUALIFIED FOR RELEASE CLOSURE** (`independent-verification-2026-12-22-third.md`); earlier audits remain REJECT as history and their R-1..R-4/B-1..B-3/M-1/M-2 findings were remediated in PR #121-#127/#129; Minor N-1/N-2 corrected in release closure PR #131 |
| Status consistency (FR-PRC-017) | Automated in released state | `README.md`, `BOARD.md`, `CHANGELOG.md` (`[1.0.10]`), `specs/state.json`, `VERSION` (`1.0.10`) and annotated tag `v1.0.10` agree `released`; `check_state.py` blocks contradictions |
| Redaction tree + history (SEC-001/003) | Tree clean; history accepted deviations | Tree scan clean (current remediation docs included); history scan reports only accepted findings: machine-path old commits (Q-004), license-row text `1b1c4e5` (Q-005), historical image blob `fd2759d` (Q-009), accepted 2026-12-21 without history rewrite; image manifest/metadata checks active |
| Visual contact sheet review | Pass with disclosed caveats (2026-12-21) | Masked sheets under `docs/verification/evidence/`; worksheet signed by independent non-implementer verifier: pass with disclosed caveats, scoped to visual/masking review only, not forensic/OCR proof and not release/tag approval; manifest updated |
| Live smoke (FR-TST-003/FR-PRC-019) | Clean isolated sequence + owner-directed live completion + remediation live verification recorded; third audit PASS | `docs/verification/live-smoke-2026-12-21-clean.md`: SELL 0.04, Magic 990011, SL/TP, 25/75/skip/100, 4 screenshots, cleanup 0/0, 48 PNG/51 restored. `docs/verification/live-completion-2026-12-21.md`: pending BUY/SELL STOP + CANCEL + fill/broker SL; high-risk modal Yes/No; selective profit/loss; RISK FREE success/skip; TRAIL/PROFIT TRAIL gate + close reset; AUTO CLOSE level-1 partial + break-even; RISK GUARD; AUTO-CLOSE DD + PROFIT LIMIT lock/block/release; FR-034 no-enforcement; FF News fetch/filter/cache; themes; multi-TF slots; OBJECTS visibility/reset; hotkeys + full KEYS tooltip; persistence across detach + graceful restart; drag/free-scroll; hide/show/zoom header fix #114/#116/#117. Controlled disclosures/residuals: ProfitLimit day-baseline setup script; AutoClose 0.02/60% with level-2 partial not re-exercised; earlier-build exits; Q-011 reference zoom trigger unproven; higher-TF trendline snapshot/label limits. `docs/verification/live-remediation-2026-12-22.md`: FR-019 labels/visibility/DD expanded, FR-020 scalp drag pending + one-shot off, FR-021 resting entry/SL modify + comment/CANCEL, InpLockSLAfterEntry restore/closer, InpRRBasis=0, line colors/dotted/width/font, TFStyle/icon presets; flat 0/0; 686 total chart objects = 674 baseline chart objects (140 EA + 534 pre-existing terminal autotrade-history objects) + 12 new terminal autotrade-history objects from sanitized test round-trips. Second-pass checks: B-1 live removal attempt blocked by market-closed retcode 10018 (no order placed; source/behavior tests added), MARKET `InpRRBasis=0` screenshot showed `R:R 10.00`, tracked `R-31-tfstyle-row.tsv` evidence, TF close-line draw/delete runtime, final 0/0 and default preset restored |
| No leftover test orders/positions/files | Pass for executed/cleanup sessions | Final MT5 API/log check: 0 positions / 0 orders; no alerts/dialogs; clone baseline restored with default preset (SCALP/EMA/tools off, setup empty, no `PP_RTXT_*`/`PP_QLINE_*`/`PP_TFLINE_*`/`PP_LINE_*`/`ABFEMA_*`/`ABFEMB_*`), BG 312x785, header controls visible/clickable, fields/colors restored, temporary test objects/scripts/files removed; journal 48 PNG/51 files from clean smoke; raw logs/captures stay local; final remediation capture 686 total chart objects = 674 baseline chart objects (140 EA + 534 pre-existing terminal autotrade-history objects) + 12 new terminal autotrade-history objects from own-magic test round-trips; zero EA test/tool leftovers |

## Patch release 1.0.10 closure status

1. **Owner-requested live DD and session countdown sync:** PR #174 (T-008-08/T-017-05, Q-016/ADR-0005) recomputes/redraws Daily/Total DD on tick and 1s timer, seeds/adopts documented reference initbal read-only when clone initbal is missing or equals the auto-seeded day balance so Total DD matches the main expert, and computes session countdown from full server seconds with per-second timer updates and `DDH_SESS` deletion when hidden/outside the final threshold window. Live evidence: `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `1134aa3` (`docs/verification/independent-verification-2026-12-23-dd-session-sync-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with non-blocking notes recorded.
3. **Release closure:** sets `VERSION` `1.0.10`, `CHANGELOG [1.0.10]`, README/BOARD/state released and annotated tag `v1.0.10` -> release commit `77d617f`; PR #175 merged as `1a6bfde`; PR CI `51360829121` and post-merge main CI `51361010074` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.9 closure status

1. **Owner-requested panel justification and readable labels:** PR #171 (T-003-13, Q-015/ADR-0004) keeps `PPUI_BG` (312x785) and all 137 names/order/y/heights/texts/fonts/colors, justifies clone content to x=10..300 with symmetric 11px margins, every interactive row ending at x=300 with equal column grids, widened tight buttons (`HIDE PANEL` 76, `TRAIL STOP` 74, `PROFIT TRAIL` 78, `RISK GUARD` 75, `PROFIT LIMIT` 77, `AUTO CLOSE` 80), chart-tool sub-buttons 45px, TFStyle alternate row 5x54px and footer buttons 44px; derived R-40 clone fixture/evidence; historical R-36/R-37/R-31/SRS untouched. Live evidence: `docs/verification/live-panel-owner-justify-2026-12-23.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `d667f75` (`docs/verification/independent-verification-2026-12-23-panel-justify-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with non-blocking notes recorded.
3. **Release closure:** sets `VERSION` `1.0.9`, `CHANGELOG [1.0.9]`, README/BOARD/state released and annotated tag `v1.0.9` -> release commit `d07058c`; PR #172 merged as `13dd423`; PR CI `51354429680` and post-merge main CI `51354547919` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.8 closure status

1. **Owner-requested clone panel removals + top-layer panel:** PR #168 (T-003-11/T-003-12/T-020-06, Q-014/ADR-0003) removes `PPUI_SPREAD` ("42 pts") and robot `PPUI_BTN_SOUND` (137-row clone layout/87 inputs derived from historical R-36 139 rows/88-input reference), removes sound input/state/persistence/subsystem (`src/diag/Sound.mqh` deleted), sets expert panel/DDH/EMA-box/setup controls to zorder 100000/100001/100050 (`ABF_SHIFTMARK` 100000) and renders chart tool drawings `OBJPROP_BACK=true` so indicator/tool lines stay behind the panel. Live evidence: `docs/verification/live-panel-owner-removals-2026-12-23.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `5ca2b29` (`docs/verification/independent-verification-2026-12-23-owner-removals-zorder-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with non-blocking notes (N-1 post-audit 1.0.8 metadata sync, N-2 stale comments/transcription, N-3 static-contract/live-evidence boundary).
3. **Release closure:** sets `VERSION` `1.0.8`, `CHANGELOG [1.0.8]`, README/BOARD/state released and annotated tag `v1.0.8` -> release commit `fe8c76b`; PR #169 merged as `2e9fe56`; PR CI `51348520882` and post-merge main CI `51348621801` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.7 closure status

1. **Owner-reported dynamic timeframe buttons fix:** PR #165 (T-009-06) floors the chart TF to standard ladder M1/M5/M15/M30/H1/H4/D1/W1 and shows the next four higher TFs on all five rows (`-` beyond W1); EMA/FIB/POC/TL slots 1..4 and TFC slots 0..3 map to displayed TFs with invalid slots no-op; base panel labels stay synced across render/collapse-expand. Live evidence: `docs/verification/live-dynamic-tf-subbuttons-2026-12-23.md` + `R-39-dynamic-tf-subbuttons.tsv`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `5b7ca05` (`docs/verification/independent-verification-2026-12-23-dynamic-tf-subbuttons-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with bounded residuals recorded.
3. **Release closure:** sets `VERSION` `1.0.7`, `CHANGELOG [1.0.7]`, README/BOARD/state released and annotated tag `v1.0.7` -> release commit `86c1076`; PR #166 merged as `2b89733`; PR CI `51303399401` and post-merge main CI `51303538998` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.6 closure status

1. **Owner-reported theme visual parity fix:** PR #162 (T-018-06) marks the selected TV DARK/LIGHT theme button border `16777215` (white) and the other `4997180`, sets `CHART_COLOR_CANDLE_BULL`/`CHART_COLOR_CANDLE_BEAR` to theme up/down colors (13 theme colors; solid candles), hides grid/volume (`CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`) and shows bid/ask lines; button state/color/bg stay unchanged. Live evidence: `docs/verification/live-theme-parity-2026-12-23.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `ed74f77` (`docs/verification/independent-verification-2026-12-23-theme-chart-display-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with bounded residuals recorded.
3. **Release closure:** sets `VERSION` `1.0.6`, `CHANGELOG [1.0.6]`, README/BOARD/state released and annotated tag `v1.0.6` -> release commit `c6801c3`; PR #163 merged as `5417c18`; PR CI `51280378913` and post-merge main CI `51280505513` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.5 closure status

1. **Owner-reported visual parity fix:** PR #159 (T-003-10) sets `OBJPROP_BORDER_COLOR=4997180` on all `OBJ_BUTTON`/`OBJ_EDIT` controls (panel, setup locks, EMA chips), `OBJPROP_BORDER_TYPE=BORDER_FLAT` on all `OBJ_RECTANGLE_LABEL` backgrounds (panel BG/headers/separators, EMA box, DDH box), and synchronizes active EMA chip `OBJPROP_STATE=1`. Live evidence: `docs/verification/live-panel-flat-controls-2026-12-23.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `a6cfc64` (`docs/verification/independent-verification-2026-12-23-flat-borders-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with bounded residuals recorded.
3. **Release closure:** sets `VERSION` `1.0.5`, `CHANGELOG [1.0.5]`, README/BOARD/state released and annotated tag `v1.0.5` -> release commit `a86e784`; PR #160 merged as `b2344b6`; PR CI `51264600843` and post-merge main CI `51264717352` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.4 closure status

1. **Follow-up live sweep fix and notes:** PR #155 (T-016-04) refines H1 Key Levels to the live dynamic rule (PDH + last completed NY/Asia/London highs + London low when below current bid, sorted by price descending; t2 from chart right margin `floor(CHART_WIDTH_IN_BARS*CHART_SHIFT_SIZE/100)-1`); PR #156 records theme/section-collapse/hotkey/OBJECTS probes and bounded residual analysis. Live evidence: `docs/verification/live-parity-sweep-2026-12-22.md`.
2. **Independent patch audit:** fresh non-implementer read-only audit on `2d7efad` (`docs/verification/independent-verification-2026-12-22-keylevels-live-patch.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with bounded residuals recorded.
3. **Release closure:** sets `VERSION` `1.0.4`, `CHANGELOG [1.0.4]`, README/BOARD/state released and annotated tag `v1.0.4` -> release commit `d5a0281`; PR #157 merged as `5d76b1b`; PR CI `51150307397` and post-merge main CI `51150508086` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.3 closure status

1. **Live parity sweep and fixes:** PRs #140-#152 (T-009-05, T-010-06..T-010-10, T-011-05, T-014-03, T-016-03, T-017-04, T-018-05) implement H1 sub-buttons/chart-aware slot mapping, FIB/POC live endpoints/colors/labels/zone, trendline higher-slot row labels and live touch/validity/tie-break rules, EMA higher-TF windows/warmup/labels, H1 Key Levels, Ichimoku bar-index cloud displacement, FF News timezone/prefix/styling/stacking, Supply/Demand current+higher TF filter/right edge, and FVG/IFVG chart-TF scanning/time extensions. Live evidence: `docs/verification/live-parity-sweep-2026-12-22.md`; bounded FVG/IFVG/OB internals and panel/theme untested areas remain disclosed and not parity-claimed.
2. **Independent patch audit:** first fresh non-implementer audit on `91d72ee` returned FAIL with blocking B-1/B-2 and N-1..N-6 (`docs/verification/independent-verification-2026-12-22-live-sweep-patch-first.md`); remediation PR #151/#152 addressed the findings and the first re-audit FAIL on `2dc0a1a` (`docs/verification/independent-verification-2026-12-22-live-sweep-patch-reaudit-first.md`); final re-audit on `b81358a` (`docs/verification/independent-verification-2026-12-22-live-sweep-patch-reaudit.md`) returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with bounded residuals recorded.
3. **Release closure:** sets `VERSION` `1.0.3`, `CHANGELOG [1.0.3]`, README/BOARD/state released and annotated tag `v1.0.3` -> release commit `ec74843`; PR #153 merged as `7e40100`; PR CI `51138664672` and post-merge main CI `51138787224` succeeded; `deployment_status` remains `not_deployed`.

## Patch release 1.0.2 closure status

1. **Fix and live verification:** PR #137 (branch `ce87858`, merge `4008ebd`) implements
   T-004-07 (FR-011/FR-016/SEC-004): clone default `InpMagic` and `PPUI_FOOT` are `990012` so
   clone orders/state cannot mix with the licensed reference preset magic `990011`; archived
   SRS/reference fixture baseline stays `990011`; clone filters treat `990011`, magic-0 and
   foreign orders as foreign. Live reload verification is recorded in
   `docs/verification/clone-magic-990012-2026-12-22.md`: properties showed `InpMagic = 990012`,
   clone footer showed `Magic 990012`, new `990012` init-balance global present, MT5 flat
   `0 positions / 0 orders`, reference untouched, raw dialogs local-only.
2. **Independent patch audit:** fresh non-implementer read-only audit on `4008ebd` returned
   **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE**
   (`docs/verification/independent-verification-2026-12-22-magic-patch.md`); non-blocking M-1
   graph/PR/CI metadata sync and M-2 scope note are addressed in this closure; O-1 old `990011`
   clone globals remain untouched to avoid disturbing the reference expert.
3. **Release closure:** PR #138 merged as `3e6aed5` sets `VERSION` `1.0.2`,
   `CHANGELOG [1.0.2]`, README/BOARD/state released and annotated tag `v1.0.2` -> release
   commit `24ff429`; PR #138 CI run `51007766921` and post-merge main CI run `51007895352`
   succeeded; PR #137 CI run `51005340658` and main CI run `51005471376` also succeeded.
   `deployment_status` remains `not_deployed` (separate gate). Historical 1.0.1 and 1.0.0
   closure details remain below.

## Patch release 1.0.1 closure status

1. **Fix and live verification:** PR #134 (branch `d10e46f`, merge `9e2ab94`) implements
   T-003-09 per `specs/003-panel-frame-and-behavior/` (FR-001/FR-002/FR-003/FR-004): live
   reference glyphs/tooltips, flat active button states/mode colors including OBJECTS/HIDE,
   signed section collapse shifts/arrows/CHART TOOLS membership, dynamic shift marker, and
   enlarge zoom levels 120/130/140. Live implementer evidence is recorded in
   `docs/verification/live-panel-parity-2026-12-22.md` and
   `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`; UI-only checks left MT5 flat
   `0 positions / 0 orders` and raw captures local-only.
2. **Independent patch audit:** fresh non-implementer read-only audit on `9e2ab94` returned
   **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** with non-blocking minor findings M-1..M-4
   (`docs/verification/independent-verification-2026-12-22-patch.md`). Closure remediated M-1
   (`PanelFrame.mqh` 299 lines; test limit `<300`), M-2 (parsed-array zoom ladder/enlarge
   geometry checks; mode-style branch checks), M-3 (R-37/live record FREE membership, static
   fixture note, HIDE wording) and synced M-4 release metadata/state/current graph generation
   `2026-12-22T07:21:49Z` / 3659 nodes / 8115 edges.
3. **Release closure:** PR #135 merged as `96267bf` sets `VERSION` `1.0.1`,
   `CHANGELOG [1.0.1]`, README/BOARD/state released and annotated tag `v1.0.1` -> release
   commit `45ade1d`; PR #135 CI run `51002073457` and post-merge main CI run `51002169155`
   succeeded; PR #134 CI run `50999472384` and main CI run `50999579827` also succeeded.
   `deployment_status` remains `not_deployed` (separate gate). Historical 1.0.0 closure
   details below remain as recorded.

## Release closure status

1. **Independent verification:** third fresh 2026-12-22 non-implementer audit on `a243ad0`
   returned **PASS / QUALIFIED FOR RELEASE CLOSURE** (`docs/verification/independent-verification-2026-12-22-third.md`).
   Prior audits remain historical REJECT records; all findings were remediated.
2. **Release closure:** PR #131 sets `VERSION` `1.0.0`, CHANGELOG `[1.0.0]`,
   README/BOARD/state `released` and annotated tag `v1.0.0` under owner blanket authorization
   2026-12-19; Minor N-1/N-2 audit notes are corrected in the same docs sync.
3. **CI and deployment:** release-commit PR CI run `50920166558` (head `ec6e26b`, tag `v1.0.0`) and
   post-merge main CI run `50920250495` (head `88b1c3c`) both succeeded; metadata recorded in
   `specs/state.json` by post-release docs sync PR #132. `deployment_status` remains
   `not_deployed` (separate gate).

## Evidence links

- `docs/verification/feature-readiness-matrix.md` - per-feature evidence/fixture/gap map
  (machine-checked by `tests/process/test_feature_readiness_matrix.py`).
- `docs/verification/fixture-provenance.tsv` - sanitized capture/filter/tolerance map for all
  14 fixture pairs (guarded by `tests/process/test_fixture_provenance.py`).
- `docs/verification/live-completion-2026-12-21.md` - sanctioned live/complete runtime evidence,
  exact templates, controlled-test disclosures, residuals and final cleanup.
- `docs/verification/live-smoke-protocol.md` and `docs/verification/live-smoke-retry-plan.md` -
  protocol and safe retry plan.
- `docs/verification/contact-sheet-review-worksheet.md` and
  `docs/verification/evidence/contact-sheet-manifest.tsv` - pinned sheet hashes and
  independent non-implementer sign-off (pass with disclosed caveats, 2026-12-21; not release/tag approval).
- `docs/verification/owner-authorization-2026-12-19.md` - blanket owner authorization through
  project end (still subject to safety rules).
- `docs/verification/independent-verification-1.0.0.md` (earlier candidate audit),
  `docs/verification/independent-verification-2026-12-21.md` (REJECT audit on `2ef0028`),
  `docs/verification/independent-verification-2026-12-22.md` (REJECT audit on `666224a`),
  `docs/verification/independent-verification-2026-12-22-second.md` (second-pass REJECT audit on `990050c`),
  `docs/verification/independent-verification-2026-12-22-third.md` (third-pass PASS / qualified for release closure on `a243ad0`),
  `docs/verification/evidence/R-31-tfstyle-row.tsv` (tracked C057/C152/C153 alternate TF row evidence),
  `docs/verification/live-remediation-2026-12-22.md` (live verification after #121-#127 + second-pass checks).
- `VERSION` (`1.0.2`) and annotated tag `v1.0.2` (clone magic separation patch closure);
  historical `1.0.1`/`v1.0.1` and `1.0.0`/`v1.0.0` closures retained below.
- `docs/verification/clone-magic-990012-2026-12-22.md` and
  `docs/verification/independent-verification-2026-12-22-magic-patch.md` - T-004-07 live
  magic-separation verification and independent patch audit.
- `docs/verification/live-panel-parity-2026-12-22.md`,
  `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv` and
  `docs/verification/independent-verification-2026-12-22-patch.md` - live panel parity fix
  T-003-09, sanitized observations and independent patch audit.
- `docs/verification/release-candidate-1.0.0.md`
- `docs/verification/verification-packet-1.0.0.md`
- `docs/verification/live-smoke-2026-12-18.md`
- `docs/verification/live-smoke-retry-2026-12-21.md` - blocked preflight record (no order placed)
- `docs/verification/live-smoke-2026-12-21.md` - partial authorized retry/cleanup and DIR defect
- `docs/verification/live-smoke-2026-12-21-clean.md` - clean isolated SELL/partial/skip/cleanup sequence (FR-TST-003 live evidence)
- `docs/verification/evidence/R12-live-parity-summary.tsv`
- `specs/state.json`
