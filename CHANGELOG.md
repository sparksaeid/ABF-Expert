# Changelog

All notable changes to ABF Expert are recorded here. Releases `1.0.10` (live Daily/Total DD sync and session countdown patch), `1.0.9` (owner-justified panel content and readable labels patch), `1.0.8` (owner-excluded spread/sound removal and expert panel top-layer patch), `1.0.7` (dynamic chart-TF sub-buttons patch), `1.0.6` (theme display and selected-border visual parity patch), `1.0.5` (flat control borders visual parity patch), `1.0.4` (H1 Key Levels live refinement patch), `1.0.3` (live reference parity sweep
patch), `1.0.2` (clone magic separation patch), `1.0.1` (compatible panel parity patch) and `1.0.0` are qualified under SRS 16.3 with
declared bounded/disclosed residuals; annotated tags `v1.0.10`, `v1.0.9`, `v1.0.8`, `v1.0.7`, `v1.0.6`, `v1.0.5`, `v1.0.4`, `v1.0.3`, `v1.0.2`, `v1.0.1` and `v1.0.0`.

## [1.0.10] - 2026-12-23

### Fixed

- Owner-requested live Daily/Total DD sync (Q-016/ADR-0005): `RtRefreshDdState()` recomputes DAYBAL/DAYKEY rollover, Total/Daily DD and redraws DDH overlay on every tick and 1-second timer (`RtTradeUiSync`), using `TimeTradeServer` fallback `TimeCurrent`; clone initbal key missing or still equal to auto-seeded day balance seeds/adopts documented reference `ABF_ACC_<account>_990011_initbal` read-only so Total DD matches the main expert while reference key/state stay untouched; explicit values/absent ref key preserved; `PPUI_EDIT_INITBAL` refreshed on adoption (PR #174; T-008-08; FR-029).
- Owner-requested live session countdown (Q-016/ADR-0005): remaining seconds computed from full server seconds with 86400 wrap; `DDH_SESS` visible only when enabled and `0 < remainingSeconds <= InpSessionCountdownMin*60`, updated every 1s timer second and deleted when hidden/outside final window so it reappears for the next session end; `<Session> closes in  MM:SS` format preserved (PR #174; T-017-05; FR-051).

### Verification

- Live record `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`: final clone 689/PPUI 129 vs reference 694/PPUI 134 untouched; clone/ref Daily DD and Total DD texts exactly match after read-only initbal adoption; clone initial-balance field matches reference; stale `DDH_SESS` removed/absent outside window; temporary threshold probe (restored default 5) showed live decrement `London closes in  146:50` -> `146:29` over 24.05s; both M5 light tools off, 0 positions / 0 orders.
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-dd-session-sync-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `1134aa3`; non-blocking notes recorded).
- Compile 0 errors/0 warnings; 175 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.10` -> release commit `77d617f`; PR #175 CI `51360829121` and post-merge main CI `51361010074` succeeded; closure PR merged as `1a6bfde`.
- Bounded residuals retained and disclosed (not parity-claimed): prior 1.0.0-1.0.9 residuals remain; reference initial-balance fallback is read-only and skipped for `InpMagic=990011` or explicit/non-auto clone values; default-5 real close-boundary was not observed live (temporary threshold probe restored); DD values are static while flat (equity=balance) and live refresh is evidenced by migration/timer actions.

## [1.0.9] - 2026-12-23

### Fixed

- Owner-directed clone panel justification and readable labels (Q-015/ADR-0004): kept `PPUI_BG` (-1,8,312,785) and all 137 row names/order/y/heights/texts/tooltips/fonts/colors; adjusted x/width only on 98 rows so content spans 10..300 with symmetric 11px margins, every interactive row right edge at 300, equal column grids across order/close/tool/theme/footer rows, chart-tool sub-buttons 45px and TFStyle alternate row 5x54px; widened tight text buttons (`HIDE PANEL` 76, `TRAIL STOP` 74, `PROFIT TRAIL` 78, `RISK GUARD` 75, `PROFIT LIMIT` 77, `AUTO CLOSE` 80) and derived R-40 clone fixture/evidence while historical R-36/R-37/R-31/SRS remain untouched (PR #171; T-003-13; FR-001).

### Verification

- Live record `docs/verification/live-panel-owner-justify-2026-12-23.md`: clone live reload confirms 690 objects/PPUI 129 vs reference 694/PPUI 134 untouched; 30 interactive row groups end at x=300, min x=10, button/edit/rect geometry matches R-40; tight-button text margins improved (PROFIT LIMIT 2->5, PROFIT TRAIL 2->5, RISK GUARD 2->6, AUTO CLOSE 5->7, TRAIL STOP 3->7, HIDE PANEL 3->8); EMA toggles cleanly with 0 panel diff outside active button; both charts M5 light tools off, 0 positions / 0 orders.
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-panel-justify-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `d667f75`; non-blocking notes recorded).
- Compile 0 errors/0 warnings; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.9` -> release commit `d07058c`; PR #172 CI `51354429680` and post-merge main CI `51354547919` succeeded; closure PR merged as `13dd423`.
- Bounded residuals retained and disclosed (not parity-claimed): prior 1.0.0-1.0.8 residuals remain; owner justification is a clone-only layout deviation with historical R-36 fixture and nominal label widths retained; live verification covers default InpTFStyle=1 (alternate row source/test only) and did not re-sweep zoom levels; OBJ_LABEL widths are MT5 auto-managed.

## [1.0.8] - 2026-12-23

### Fixed

- Owner-directed clone-only panel cleanup: remove `PPUI_SPREAD` ("42 pts") and robot `PPUI_BTN_SOUND` from `PanelLayout.mqh` (137-row clone layout derived from historical R-36 139 rows without coordinate shifts) and remove the robot sound input/state/persistence/handler/subsystem (`InpSoundOnSessions`, `g_rtSoundOn`, `src/diag/Sound.mqh`); clone declares 87 inputs while archived SRS/reference fixture remains 88 (PR #168; T-003-11/T-020-06; Q-014/ADR-0003; FR-001/FR-060).
- Owner-requested expert top-layer placement: panel/DDH/EMA-box/setup controls use `OBJPROP_ZORDER=100000` (edits `100001`; header `ABF_OBJ_BTN`/`ABF_TOGGLE_BTN` `100050`; `ABF_SHIFTMARK`/`ABF_TELEGRAM_TAG` `100000`) and chart tool drawings use `OBJPROP_BACK=true` at zorder 0 so indicator/tool lines render behind the foreground expert panel (PR #168; T-003-12; FR-001).

### Verification

- Live record `docs/verification/live-panel-owner-removals-2026-12-23.md`: clone live reload confirms `PPUI` 129 without spread/sound vs reference 134 untouched; panel/DD/header 138 objects at 123x100000 + 13x100001 + 2x100050 with `DDH_SESS` 100000; active EMA test 1505 background lines (zorder 0/back 1) + 7 foreground box controls, 0 differing panel pixels outside active EMA button, chart area 74406 active pixels; EMA off returns 690 objects and pixel-identical panel; both charts M5 light tools off, 0 positions / 0 orders.
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-owner-removals-zorder-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `5ca2b29`; non-blocking notes N-1..N-3 recorded).
- Compile 0 errors/0 warnings; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.8` -> release commit `fe8c76b`; PR #169 CI `51348520882` and post-merge main CI `51348621801` succeeded; closure PR merged as `2e9fe56`.
- Bounded residuals retained and disclosed (not parity-claimed): owner removals are clone-only deviations authorized by Q-014/ADR-0003 (archived 139-row/88-input references kept); prior 1.0.0-1.0.7 residuals remain; live pixel/zorder evidence is implementer-recorded for active EMA tool, other chart-tool families not individually re-swept, and static-token tests + compile + live record form the MQL5 verification boundary.

## [1.0.7] - 2026-12-23

### Fixed

- Owner-reported dynamic chart-TF sub-button labels/slots: floor the chart TF by period seconds to standard ladder `M1/M5/M15/M30/H1/H4/D1/W1`, show the next four higher TFs on all five rows (`-` beyond W1; exotic M2-M4/M6/M10/M12/M20/H2/H3/H6/H8/H12/MN1 floor to the same buckets); EMA/FIB/POC/TL slots 1..4 and TFC slots 0..3 map to displayed TFs, invalid slots no-op, and base labels stay synced across render/collapse-expand (PR #165; T-009-06; FR-035/FR-037).

### Verification

- Live record `docs/verification/live-dynamic-tf-subbuttons-2026-12-23.md` + `docs/verification/evidence/R-39-dynamic-tf-subbuttons.tsv`: 21 chart-TF label table; reference M10 click proof EMAH0->M15 (1015 segs), EMAH3->H4 (85 segs) and TFC3->H4 (90 objects); clone M10/M15 click mappings, H4 invalid no-op, collapse/expand retention, UI M5<->M15 labels; final both charts M5 light tools off, clone 689/reference 691, 0 positions / 0 orders.
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-dynamic-tf-subbuttons-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `5b7ca05`).
- Compile 0 errors/0 warnings; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.7` -> release commit `86c1076`; PR #166 CI `51303399401` and post-merge main CI `51303538998` succeeded; closure PR merged as `2b89733`.
- Bounded residuals retained and disclosed (not parity-claimed): prior 1.0.0-1.0.6 residuals plus click mapping sampled on M10/M15/H4 and prior H1 (not all 21 TFs clicked); active-tool refresh during chart-TF switches not re-exercised.

## [1.0.6] - 2026-12-23

### Fixed

- Owner-reported TV DARK/LIGHT selected-button state and applied-theme mismatch: selected theme button now uses white border `OBJPROP_BORDER_COLOR=16777215` (other `4997180`; default light selects TVLIGHT) while state/color/bg remain `0/16777215/11544476`; `CHART_COLOR_CANDLE_BULL`/`CHART_COLOR_CANDLE_BEAR` now match theme up/down colors (solid candles), grid/volume hidden (`CHART_SHOW_GRID=false`, `CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`) and bid/ask lines shown (PR #162; T-018-06; FR-053).

### Verification

- Live property/pixel comparison record: `docs/verification/live-theme-parity-2026-12-23.md` (13 theme colors + 11 display flags match reference in light/dark; selected border property/pixels match; clone/reference TV button rows pixel-identical; solid candles, 0 grid/volume pixels; final light tools off, 0 positions / 0 orders).
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-theme-chart-display-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `ed74f77`).
- Compile 0 errors/0 warnings; 168 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.6` -> release commit `c6801c3`; PR #163 CI `51280378913` and post-merge main CI `51280505513` succeeded; closure PR merged as `5417c18`.
- Bounded residuals retained and disclosed (not parity-claimed): prior 1.0.0-1.0.5 residuals plus theme display verified with tools off; theme state persistence across reload unchanged/unclaimed.

## [1.0.5] - 2026-12-23

### Fixed

- Reference flat controls vs clone 3D bevel mismatch (owner report): `OBJ_BUTTON`/`OBJ_EDIT` now use flat border `OBJPROP_BORDER_COLOR=4997180` across panel buttons, setup lock buttons and EMA box chips; `OBJ_RECTANGLE_LABEL` panel/header/separator/EMA/DDH backgrounds use `OBJPROP_BORDER_TYPE=BORDER_FLAT` with flat 4997180 border; active EMA box chips sync `OBJPROP_STATE=1` (pressed interior matches reference) (PR #159; T-003-10; FR-001).

### Verification

- Live pixel comparison record: `docs/verification/live-panel-flat-controls-2026-12-23.md` (reference uniform border RGB 60,64,76; clone before 3D light/dark bevel; clone after flat border/EMA state match; final tools off, 0 positions / 0 orders).
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-23-flat-borders-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `a6cfc64`).
- Compile 0 errors/0 warnings; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.5` -> release commit `a86e784`; PR #160 CI `51264600843` and post-merge main CI `51264717352` succeeded; closure PR merged as `b2344b6`.
- Bounded residuals retained and disclosed (not parity-claimed): prior 1.0.0-1.0.4 residuals plus untested setup-lock live visuals; flat border fix exact for tested controls.

## [1.0.4] - 2026-12-22

### Fixed

- H1 Key Levels now draw PDH + last completed NY/Asia/London session highs + London low only when below current bid, sorted by price descending, with exact M15 extreme times, label-dependent colors/styles/tooltips (`PDH` solid 31671; others dashed 8222311) and t2 derived from the chart right margin (`floor(CHART_WIDTH_IN_BARS*CHART_SHIFT_SIZE/100)-1` chart-TF bars) (PR #155; T-016-04; FR-050).

### Verification

- Live side-by-side recheck evidence: `docs/verification/live-parity-sweep-2026-12-22.md` (finding 13 plus theme, section-collapse, hotkey and OBJECTS probe notes; clone after fix drew 10 matching `ABFKL` objects with clone-geometry t2; final both charts tools off, flat 0 positions / 0 orders).
- Fresh independent non-implementer patch audit: `docs/verification/independent-verification-2026-12-22-keylevels-live-patch.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `2d7efad`).
- Compile 0 errors/0 warnings; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.4` -> release commit `d5a0281`; PR #157 CI `51150307397` and post-merge main CI `51150508086` succeeded; closure PR merged as `5d76b1b`.
- Bounded residuals retained and disclosed (not parity-claimed): H4/D1 Key Levels live not re-exercised and cross-day/high-side edge cases; FVG/IFVG/OB internals; reference OBJECTS/SHIFTMARK live-probe residuals.

## [1.0.3] - 2026-12-22

### Fixed

- H1 panel sub-button labels now show `H4/D1/W1/-` with chart-aware slot mapping (PR #140; FR-035/FR-037).
- Higher-TF EMA windows, warmup history (`sourceBars+1609`), TF-prefixed labels and slot role colors match live reference for H4 78, D1 16, W1 5 bars (PR #141/#146; FR-040).
- FIB/POC time2 extends from the current chart bar by `InpFibExtendBars` chart-TF periods; FIB uses role/soft/legend/zone blended colors, normal 0.618-0.786 golden zone and TF-prefixed labels (PR #142; FR-041/FR-042).
- Trendlines emit/clean `ABFTL_ROW_*` for every active higher-TF slot; touch window 198 closed bars, wick validity <= tolerance and higher anchor1-price tie-break match live H1/H4/D1/W1 lines (PR #143/#147; FR-039).
- H1 Key Levels draw four highs `ABFKL_L_0..3/T_0..3` with exact M15 high times, t2+20 chart-TF periods, tooltips and Segoe UI 8 anchor4 labels (PR #144; FR-050).
- Ichimoku cloud timestamps displace by Kijun bars along the bar timeline with future extrapolation; CB crossing split uses actual segment duration (PR #145; FR-052).
- FF News converts ISO offset timestamps to server time, prefixes country, uses dashed vlines, Segoe UI Semibold 8 anchor6 text, and stacks same-time labels at 6px + `(13*len)/2+12` pixel intervals (PR #148; FR-054).
- Supply/Demand filters to current chart TF and higher only and extends zone right edge by 40 current-TF periods (PR #149; FR-047).
- FVG/IFVG scan the current chart timeframe and scale time2/label extensions by `PeriodSeconds(PERIOD_CURRENT)`; removed M1-tuned 260-bar pattern-age filter (PR #150; FR-044; bounded D/C/S/filter/DASH residuals retained).

### Verification

- Live side-by-side reference sweep evidence: `docs/verification/live-parity-sweep-2026-12-22.md` (reference preset magic 990011 untouched; clone 990012; flat 0 positions / 0 orders; tools off final).
- Fresh independent non-implementer final re-audit: `docs/verification/independent-verification-2026-12-22-live-sweep-patch-reaudit.md` (PASS / QUALIFIED FOR PATCH RELEASE CLOSURE on `b81358a`); first audit FAIL on `91d72ee` (B-1/B-2/N-1..N-6) and re-audit FAIL on `2dc0a1a` (R-1/R-2 documentation residuals) were resolved in PR #151/#152 and preserved as `-first`/`-reaudit-first` history.
- Compile 0 errors/0 warnings; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean; annotated tag `v1.0.3` -> release commit `ec74843`; PR #153 CI `51138664672` and post-merge main CI `51138787224` succeeded; closure PR merged as `7e40100`.
- Bounded residuals retained and disclosed (not parity-claimed): FVG D/C/S component formulas/display filter/DASH numeric; IFVG proxy display filter; Order Block score/grade/selection; panel/theme/OBJECTS/hotkey interactions not re-exercised in this sweep.

## [1.0.2] - 2026-12-22

### Changed

- Clone default `InpMagic` changed from `990011` to `990012` (T-004-07; FR-011/FR-016) so clone
  orders and account-scoped state never mix with the licensed reference expert preset magic
  `990011`; `PPUI_FOOT` now shows `Magic 990012` and clone filters treat `990011`, magic-0 and
  foreign orders as foreign.
- Archived SRS/reference input fixture baseline remains `990011`; the input-contract test permits
  only the documented `InpMagic` clone-default override and continues enforcing all other 87
  defaults, names, types and order.
- Updated current specs/plans/tasks for features 004/005/007, ADR-0002 note, Q-013, live-smoke
  protocol, R-36 fixture/evidence footer row and state/account-init key tests for `990012`.

### Verification

- Live implementer reload verification: `docs/verification/clone-magic-990012-2026-12-22.md`
  (Expert properties displayed `InpMagic = 990012`; footer `Magic 990012`; new `990012`
  init-balance global; MT5 API flat `0 positions / 0 orders`; reference untouched; raw dialogs
  local-only).
- Fresh independent non-implementer patch audit on `4008ebd`:
  `docs/verification/independent-verification-2026-12-22-magic-patch.md` returned **PASS /
  QUALIFIED FOR PATCH RELEASE CLOSURE**; non-blocking M-1 metadata/graph sync and M-2 scope note
  addressed in this closure; old `990011` clone globals left untouched (O-1).
- PR #137 CI run `51005340658` and main CI run `51005471376` succeeded; release closure
  PR #138 merged as `3e6aed5` with CI run `51007766921` and post-merge main CI run
  `51007895352` green, annotated tag `v1.0.2` -> release commit `24ff429`; MetaEditor compile
  `0 errors, 0 warnings`; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source
  policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean.

## [1.0.1] - 2026-12-22

### Fixed

- Restored live reference panel glyphs and tooltips (FR-001): U+25BC/U+25B6 section arrows and
  `ABF_SHIFTMARK`, U+2328 KEYS, U+1F50A SOUND, U+1F513 setup lock buttons; shift marker follows
  chart width/`CHART_SHIFT_SIZE` on render and chart-change events with the live tooltip.
- Synchronized `OBJPROP_STATE` and colors for active/inactive toggles, P.BUY/P.SELL/MARKET
  modes, DIR (state stays false), OBJECTS hidden/visible, HIDE/SHOW PANEL and setup locks.
- Corrected section collapse/expand geometry (FR-002): live shifts 148/97/96/266 subtract
  upward, own header stays fixed, clicked title arrow flips U+25BC/U+25B6, CHART TOOLS includes
  TV DARK/LIGHT and FREE, clone all-collapsed BG 312x178 and `+ ALL` restores 312x785.
- Added enlarge zoom levels -1..-3 (FR-003): reference widths 341/369/398, transformed clone
  post-license BG heights 856/927/999, clamped at 140% and persisted in account-scoped
  `panelzoom`; baseline 0..5 shrink ladder and restore behavior unchanged.
- Tightened panel source/test contracts (`PanelFrame.mqh` 299 lines; parsed-array zoom checks
  and mode-style branch checks) and clarified sanitized R-36/R-37 evidence notes.

### Verification

- Live implementer verification: `docs/verification/live-panel-parity-2026-12-22.md` and
  `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv` (UI-only clicks; flat
  `0 positions / 0 orders`; raw screenshots/captures remain local-only).
- Fresh independent non-implementer patch audit on `9e2ab94`:
  `docs/verification/independent-verification-2026-12-22-patch.md` returned **PASS / QUALIFIED
  FOR PATCH RELEASE CLOSURE** with non-blocking minor findings M-1..M-4 remediated/synced in
  this closure.
- PR #134 CI run `50999472384` and main CI run `50999579827` succeeded; release closure
  PR #135 merged as `96267bf` with CI run `51002073457` and post-merge main CI run
  `51002169155` green, annotated tag `v1.0.1` -> release commit `45ade1d`; MetaEditor compile
  `0 errors, 0 warnings`; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source
  policy 92 MQL5 files; traceability/state/constitution/redaction-tree gates clean.

## [1.0.0] - 2026-12-22

### Added

- Clean-room MQL5 manual assistant under `src/` covering panel behavior, order sizing/entry,
  partial/selective exits, RISK FREE, trailing/auto-close, drawdown and profit-limit locks.
- Chart tools: EMA group, POC, Fibonacci, FVG/IFVG, trendlines, key levels, BOS/CHoCH, order
  blocks, supply/demand, RSI 3-push divergence, Ichimoku, session bands and Candle Timer.
- Themes, allowlisted news fetch, chart screenshots, OBJECTS toggles and state persistence.
- Pure-logic and process test suites, fixture-parity harness, source-policy, traceability,
  state and redaction gates, and MetaEditor compile gate script.
- Sanitized parity fixtures: 14 reference/clone pairs (13 full tool captures plus a scoped R12
  RSI segment pair) across trendlines, TFC, EMA, Fibonacci, POC, structure, supply/demand,
  RSI segments, Candle Timer, sessions and Ichimoku.
- Independent non-implementer candidate audit report:
  `docs/verification/independent-verification-1.0.0.md` (PASS WITH DECLARED CAVEATS; findings
  fixed; not release/tag approval).
- Verification packet, per-feature readiness matrix, fixture provenance manifest, safe
  live-smoke retry plan, contact-sheet hash manifest/review worksheet, owner blanket
  authorization (2026-12-19), release review, masked contact sheets, R12/S3B live summary and
  partial 2026-12-18 live-smoke record.
- Owner-directed live completion verification record
  `docs/verification/live-completion-2026-12-21.md`: pending BUY/SELL STOP + CANCEL/fill,
  high-risk confirmation, selective/RISK FREE/trailing/AUTO CLOSE level-1, RISK GUARD,
  AUTO-CLOSE DD and PROFIT LIMIT locks, FR-034 no-enforcement, FF News live fetch/cache,
  themes, multi-TF slots, OBJECTS, hotkeys/tooltip, persistence, drag/free scroll and
  hide/show/zoom header fixes; controlled-test disclosures, residuals and final 0/0 cleanup.
- Automated gates on PR #121-#127 code main `d2db924`: compile 0/0; 167 pure + 23 process
  tests; 14 fixture pairs / 0 diffs; source policy 90 MQL5 files; all 88 inputs referenced.
- Automated gates on second-pass PR #129 main `4a45bd9` (main CI `50916755730`): compile 0/0;
  167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 MQL5 files;
  all 88 inputs referenced.
- Third fresh 2026-12-22 independent non-implementer audit on `a243ad0`
  (`docs/verification/independent-verification-2026-12-22-third.md`): **PASS / QUALIFIED FOR
  RELEASE CLOSURE** with declared caveats/disclosures; Minor N-1 cleanup-object wording and
  Minor N-2 Codebase Memory metadata corrected in release closure PR #131.
- `README.md`, `BOARD.md` and automated FR-PRC-017 status-consistency enforcement in
  `scripts/check_state.py`; machine-checked feature readiness matrix
  (`docs/verification/feature-readiness-matrix.md`) and fixture provenance manifest
  (`docs/verification/fixture-provenance.tsv`)

### Changed

- 2026-12-22 second-pass re-audit remediation (merged PR #129, `4a45bd9`): SL-removal lock refusal and
  restore (`InpLockSLAfterEntry`, B-1); tracked alternate TF row evidence
  `docs/verification/evidence/R-31-tfstyle-row.tsv` and `PP_TFLINE_*` future-close draw/delete
  runtime (B-2); Q-012 bounded input semantics recorded in `specs/state.json` (B-3); MARKET
  geometric `InpRRBasis=0` reference price with live screenshot `R:R 10.00` (M-1); tautology
  cleanup plus behavior/source tests for lock, RR, TFStyle lifecycle and inputs (M-2); explicit
  label refresh after pending modify/CANCEL, `tfl0..4` taxonomy and stale-doc/matrix sync.
  B-1 live removal attempt was market-closed (retcode 10018, no order placed; flat 0/0).
- 2026-12-22 re-audit remediation (#121-#127): FF News init retry ordering; real-newline tooltip
  encoding; open-trade/pending labels + expanded DDH_OPEN/DDH_FLOAT + InpTradeOkSec; SCALP drag
  pending creation/one-shot auto-off/FR-033 lock refusal; resting scalp entry/SL line modify,
  comment preservation and CANCEL cleanup; InpShowLiveRR/InpShowTradeSLTP/SL lock; line soft
  palette/explicit colors/dotted/width/font, RRBasis, commission cost, hotkeys CSV, icon
  buttons, TFStyle row, EMA labels, bounded font-scale input; AutoClose appct key consistency
  and all-88-input reference guard. Live evidence: `docs/verification/live-remediation-2026-12-22.md`.
- Runtime alignment from R10-R12/S2/S3B live captures: structure event/protected swing rules,
  IFVG width heuristic, Fibonacci live 25x filled zone, live-price FVG state, Ichimoku cloud
  crossing tie-break, session sentinel prices, SD M1-only minimum age, RSI recency/min-age
  and label offset, and S3B exact trendline selection.
- Owner dispositions 2026-12-18: Q-007 live Fibonacci zone behavior and Q-008 live FVG state
  model are authoritative for `1.0.0`; SRS archive stays untouched.
- Live-discovered runtime/UI remediation merged in PR #107-#117: pending BUY/SELL STOP
  geometry, full state persistence/control sync/drag/themes/free-scroll, high-risk modal
  confirmation + owned magic preserved on close/modify, FF News toggle/cache/retry,
  independent multi-TF slots, mouse-move drag event, `GlobalVariablesFlush()` + stale-tool
  cleanup, clone zoom key isolation from reference `ABF_PANELSCALE` (Q-011), full KEYS
  shortcut tooltip, and header controls kept visible/clickable above recreated backgrounds
  after hide/show/zoom renders (FR-004).
- FR-014 DIR initial-state fix: runtime direction now starts SELL to match the panel/fixture
  default (previously the panel displayed SELL while runtime armed `MARKET BUY`), with a
  regression guard in `tests/pure/test_line_setup.py`; compile 0 errors/0 warnings.

### Known limitations and disclosures

- Bounded residuals are not claimed as exact parity: FVG/IFVG score/display filter/DASH,
  order-block score/grade/selection, trendline tolerance intervals, RSI recency/selection
  and scale-dependent label price, the R-36 post-license owner-layout caveat, and Q-012
  bounded input semantics (non-zero commission conversion, EMA label/box gating, custom
  hotkey CSV mapping, quick-snap rounding, dark soft blend, >1 trade plural wording,
  TFStyle close-line naming/style/lifecycle) recorded as bounded non-parity disclosures.
- Q-005 historical license-row text in old commit `1b1c4e5` remains in public history by
  owner decision; Q-006 uses the actual R-25 TSV as authoritative evidence.
- Live smoke evidence is recorded across sessions: 2026-12-18 partial SELL/25% was paused by
  external reference-expert interference; 2026-12-21 morning preflight was blocked with
  reference active; a temporary reference-toggle attempt exposed/fixed the FR-014 DIR
  boot-state defect before reference-expert Alerts paused it. The clean isolated 2026-12-21
  sequence (`docs/verification/live-smoke-2026-12-21-clean.md`) recorded market SELL 0.04
  XAUUSD_l at 3657.39, broker SL 3658.40/TP 3647.40, Magic 990011, 25%->0.03, 75%->0.01,
  below-minimum 25% skip, 100%->0/0, 4 screenshots, flat 0/0 and 48 PNG/51 journal files.
  `docs/verification/live-completion-2026-12-21.md` records the owner-directed complete live
  verification of pending/CANCEL/fill, high-risk warning, selective/RISK FREE/trailing/
  AUTO CLOSE level-1, DD/risk locks, FR-034 no-enforcement, FF News, themes, multi-TF slots,
  OBJECTS, hotkeys, persistence, drag/free scroll and hide/show/zoom header fixes.
- Controlled-test disclosures and residuals: PROFIT LIMIT used a temporary local day-baseline
  setup script (originals restored, script deleted); AUTO CLOSE live run used 0.02 lots/60%
  with level-2 partial not re-exercised (reference C260/C261 prove 0.04/45% level1/level2);
  some exits/multi-TF captures ran on earlier same-day builds; higher-TF trendline same-tick
  parity/labels and Q-011 exact reference zoom trigger are not claimed; existing bounded
  residuals remain. Q-004/Q-005/Q-009 historical redaction deviations accepted without rewrite;
  Q-010 owner presence waived for the 2026-12-21 clean smoke.
- Independent audit status: earlier candidate audit PASS WITH DECLARED CAVEATS
  (`docs/verification/independent-verification-1.0.0.md`); audit on `2ef0028` **REJECT / NOT
  QUALIFIED** (`docs/verification/independent-verification-2026-12-21.md`); fresh re-audit on
  `666224a` **REJECT / NOT QUALIFIED** (`docs/verification/independent-verification-2026-12-22.md`,
  findings R-1..R-4 + cleanup remediated in PR #121-#127 and live-verified in
  `docs/verification/live-remediation-2026-12-22.md`); second fresh audit on `990050c`
  **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-22-second.md`, B-1..B-3/M-1/M-2 and
  cleanup remediated in PR #129). Contact-sheet visual/masking review signed 2026-12-21
  (pass with disclosed caveats; visual only, not forensic/OCR proof; not release/tag
  approval). Third fresh 2026-12-22 audit on `a243ad0` returned **PASS / QUALIFIED FOR RELEASE
  CLOSURE** (`docs/verification/independent-verification-2026-12-22-third.md`, minor N-1/N-2
  corrected); release closure PR #131 merged as `88b1c3c` with `VERSION` `1.0.0`, this `[1.0.0]`
  section and annotated tag `v1.0.0` on release commit `ec6e26b` under owner blanket
  authorization 2026-12-19. Release-commit PR CI run `50920166558` and post-merge main CI run
  `50920250495` succeeded; metadata recorded in `specs/state.json`.
