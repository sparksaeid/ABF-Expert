# ABF Expert

Clean-room MQL5 clone of the licensed MT5 manual trading assistant described by the
archived SRS v3.13 (`docs/source/SRS.md`). The project is released as `1.0.10` for the scoped
clean-room parity baseline described here (live Daily/Total DD sync and session countdown patch over `1.0.9`/`1.0.8`/`1.0.7`/`1.0.6`/`1.0.5`/`1.0.4`/`1.0.3`/`1.0.2`/`1.0.1`/`1.0.0`).

**Release status:** `released` - `1.0.10` (`VERSION`; annotated tag `v1.0.10`; prior `1.0.9`/`1.0.8`/`1.0.7`/`1.0.6`/`1.0.5`/`1.0.4`/`1.0.3`/`1.0.2`/`1.0.1`/`1.0.0` tags `v1.0.9`/`v1.0.8`/`v1.0.7`/`v1.0.6`/`v1.0.5`/`v1.0.4`/`v1.0.3`/`v1.0.2`/`v1.0.1`/`v1.0.0`), qualified under SRS 16.3 with declared bounded/disclosed residuals.

## What is implemented

`src/ABFExpert.mq5` wires the manual assistant surface on an MT5 chart:

- panel frame, zoom, section controls, themes, persistence and hotkeys;
- order sizing, line/market/pending entry setup, CANCEL and risk-reward display;
- partial closes (25/50/75/100%), selective exits, RISK FREE, trailing, auto-close and
  drawdown/profit-limit protection on own-magic positions only;
- chart tools: EMA group, POC, Fibonacci, FVG/IFVG, trendlines, key levels, BOS/CHoCH,
  order blocks, supply/demand, RSI 3-push divergence, Ichimoku, session bands, Candle Timer;
- news panel using the single allowlisted WebRequest URL, screenshots and OBJECTS control.

The project has no DLL imports and no license emulation (D-03; FR-PRC-007). It acts only on
its own configured magic (clone default `990012`; the licensed reference preset uses `990011`); magic-0, reference and foreign positions are never touched.

## Repository map

- `docs/source/SRS.md` - archived authoritative requirements (immutable).
- `docs/constitution.md` - canonical process rules; mirror under `.specify/`.
- `specs/000..020` - feature specs, plans and tasks; `specs/state.json` is the live state.
- `src/` - MQL5 sources; `tests/pure` and `tests/process` - Python standard-library tests.
- `tests/fixtures/parity/` - sanitized reference/clone fixture pairs (14 pairs, including the scoped R12 RSI segment pair).
- `docs/verification/` - release review, verification packet, live-smoke record and evidence.
- `BOARD.md` - release readiness board; `CHANGELOG.md` - release change log.

## Local verification

Run from the repository root (PowerShell; MetaEditor is required for the compile gate):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\compile_mql5.ps1
python scripts\sync_constitution.py --check
python scripts\check_traceability.py --check
python scripts\check_state.py
python scripts\check_source_policy.py
python scripts\check_redaction.py --tree
python tests\parity\run_fixture_diff.py --self-test
python tests\parity\run_fixture_diff.py --all
python -m unittest discover -s tests/pure -p "test_*.py"
python -m unittest discover -s tests/process -p "test_*.py"
```

Raw MT5 captures, account/ticket data, license values and machine paths must stay outside Git;
only sanitized fixtures and reports may be committed. `python scripts\check_redaction.py
--history` currently reports only the owner-accepted historical deviations Q-004 (old
machine-path entries), Q-005 (old license-row text in commit `1b1c4e5`) and Q-009 (old
historical image blobs in commit `fd2759d`); do not rewrite history.

## Qualification status and disclosures

Releases `1.0.10`, `1.0.9`, `1.0.8`, `1.0.7`, `1.0.6`, `1.0.5`, `1.0.4`, `1.0.3`, `1.0.2`, `1.0.1` and `1.0.0` are qualified; evidence and declarations are tracked in
`docs/verification/feature-readiness-matrix.md`, `docs/verification/fixture-provenance.tsv`,
`docs/verification/live-smoke-retry-plan.md`, `BOARD.md`,
`docs/verification/release-candidate-1.0.0.md` and
`docs/verification/verification-packet-1.0.0.md`:

- Patch `1.0.10` (2026-12-23, PR #174): live Daily/Total DD overlay recalculates/redraws on every tick and 1-second timer (server clock `TimeTradeServer` fallback); missing/auto-seeded clone initbal key seeds/adopts documented reference initbal read-only so Total DD matches the main expert while reference key/state stay untouched; session countdown uses full server seconds, shows only in the final threshold window, updates per second and deletes `DDH_SESS` when hidden/outside until next session end. Live report `docs/verification/live-dd-drawdown-session-sync-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-dd-session-sync-patch.md`; compile 0/0; 175 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.9` (2026-12-23, PR #171): owner-directed justification of clone panel content to `x=10..300` (width 290, symmetric 11px margins in `PPUI_BG`), every interactive row right-aligned to `x=300`, equal column grids, widened tight text buttons (`HIDE PANEL` 76, `TRAIL STOP` 74, `PROFIT TRAIL` 78, `RISK GUARD` 75, `PROFIT LIMIT` 77, `AUTO CLOSE` 80), chart-tool sub-buttons 45px, TFStyle alternate row 5x54px and footer buttons 44px while preserving all 137 names/order/y/heights/texts/fonts/colors and historical R-36/R-37/R-31/SRS; derived R-40 clone fixture/evidence. Live report `docs/verification/live-panel-owner-justify-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-panel-justify-patch.md`; compile 0/0; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.8` (2026-12-23, PR #168): owner-directed clone-only removal of `PPUI_SPREAD` ("42 pts") and robot `PPUI_BTN_SOUND` plus sound input/state/persistence/subsystem (`InpSoundOnSessions`, `g_rtSoundOn`, `src/diag/Sound.mqh`; 137-row clone layout/87 inputs derived from historical R-36 139 rows/88-input reference fixture), and top-layer expert placement (`OBJPROP_ZORDER` 100000/100001/100050 including `ABF_SHIFTMARK` 100000; chart tool drawings `OBJPROP_BACK=true` so indicator/tool lines stay behind the panel). Live report `docs/verification/live-panel-owner-removals-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-owner-removals-zorder-patch.md`; compile 0/0; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 91 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.7` (2026-12-23, PR #165): dynamic chart-TF sub-button labels/slots on all five rows derived from the standard ladder M1/M5/M15/M30/H1/H4/D1/W1 after flooring the chart TF, next four higher TFs or `-` beyond W1, EMA/FIB/POC/TL slots 1..4 and TFC slots 0..3 mapped to displayed TFs (invalid no-op) and base labels synced across render. Live report `docs/verification/live-dynamic-tf-subbuttons-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-dynamic-tf-subbuttons-patch.md`; compile 0/0; 170 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.6` (2026-12-23, PR #162): owner-reported TV LIGHT/DARK selected-button state and applied-theme mismatch fixed by marking the selected theme button border `16777215` (other `4997180`), setting candle bull/bear fills to theme up/down colors (13 theme color properties), hiding grid/volume (`CHART_VOLUME_HIDE`) and showing bid/ask lines. Live report `docs/verification/live-theme-parity-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-theme-chart-display-patch.md`; compile 0/0; 168 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.5` (2026-12-23, PR #159): owner-reported flat reference controls vs clone 3D bevels fixed by setting `OBJPROP_BORDER_COLOR=4997180` on buttons/edits and `OBJPROP_BORDER_TYPE=BORDER_FLAT` on rectangle labels (panel, setup locks, EMA/DDH), plus active EMA chip pressed state. Live pixel record `docs/verification/live-panel-flat-controls-2026-12-23.md`; independent audit `docs/verification/independent-verification-2026-12-23-flat-borders-patch.md`; compile 0/0; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.4` (2026-12-22, PRs #155-#156): follow-up live side-by-side sweep refined H1 Key Levels to PDH + last completed NY/Asia/London highs + London low below current bid (price-descending, dynamic chart right-edge t2) and recorded theme/section-collapse/hotkey/OBJECTS and residual probe notes. Live record `docs/verification/live-parity-sweep-2026-12-22.md`; independent audit `docs/verification/independent-verification-2026-12-22-keylevels-live-patch.md`; compile 0/0; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 files; bounded residuals disclosed and not parity-claimed.
- Patch `1.0.3` (2026-12-22, live parity sweep PRs #140-#152): owner-authorized side-by-side live reference sweep fixed H1 sub-button/slot mapping, FIB/POC endpoints/colors/labels/zone, higher-TF trendline row labels and live touch/validity/tie-break rules, EMA higher-TF windows/warmup/labels, H1 Key Levels, Ichimoku bar-index cloud times, FF News timezone/prefix/styling/stacking, Supply/Demand current+higher TF filter/right edge, and FVG/IFVG chart-TF scanning/time extensions. Live record `docs/verification/live-parity-sweep-2026-12-22.md`; fresh independent final re-audit `docs/verification/independent-verification-2026-12-22-live-sweep-patch-reaudit.md` PASS on `b81358a` (prior FAIL reports `-first`/`-reaudit-first` preserved); compile 0/0; 167 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 92 files; bounded residuals (FVG/IFVG/OB internals) disclosed and not parity-claimed.
- Patch `1.0.2` (2026-12-22, T-004-07): clone default `InpMagic` and footer changed to
  `990012` so clone orders/state never mix with the licensed reference preset `990011`; live
  reload verification in `docs/verification/clone-magic-990012-2026-12-22.md`; fresh independent
  patch audit on `4008ebd` returned **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE**
  (`docs/verification/independent-verification-2026-12-22-magic-patch.md`); PR #137/main CI
  `51005340658`/`51005471376` green; compile 0/0; 167 pure + 23 process tests; 14 fixture
  pairs / 0 diffs; source policy 92 files.
- Patch `1.0.1` (2026-12-22, T-003-09): PR #134 (`9e2ab94`) restores live panel Unicode
  glyphs/tooltips, flat pressed button states and mode colors, section collapse geometry/arrows
  and panel enlarge zoom; live implementer verification is in
  `docs/verification/live-panel-parity-2026-12-22.md` and
  `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`; fresh independent
  non-implementer patch audit on `9e2ab94` returned **PASS / QUALIFIED FOR PATCH RELEASE
  CLOSURE** (`docs/verification/independent-verification-2026-12-22-patch.md`) with non-blocking
  M-1..M-4 remediated/synced in closure; release closure PR #135 merged as `96267bf` with
  tag `v1.0.1` -> `45ade1d`, PR/main CI `51002073457`/`51002169155` green; PR #134/main CI
  `50999472384`/`50999579827` green; compile 0/0; 167 pure + 23 process tests; 14 fixture
  pairs / 0 diffs; source policy 92 files.
- 14 sanitized fixture pairs pass (13 full tool pairs plus scoped R12 RSI segment pair); MetaEditor compile 0/0 and automated gates pass on third-audited candidate `a243ad0` (green main CI `50917216975`; 167 pure + 23 process tests, 92 MQL5 source files, all 88 inputs referenced); release closure PR #131 creates VERSION 1.0.0/tag v1.0.0;
- declared bounded residuals (FVG/IFVG score/filter/DASH, OB score/grade/selection, trendline
  tolerance intervals, RSI recency/selection and scale-dependent label price, R-36 owner
  layout caveat, Q-012 bounded input semantics) are accepted for disclosure only and are not
  claimed as exact parity;
- Q-007/Q-008 live dispositions are recorded; Q-004/Q-005/Q-009 historical redaction
  deviations, Q-010 owner-presence waiver and Q-006 R-25 TSV basis are owner-accepted
  disclosures; Q-011 records clone zoom key isolation;
- owner-directed live completion evidence (`docs/verification/live-completion-2026-12-21.md`)
  records pending/CANCEL/fill, high-risk warning, selective/RISK FREE/trailing/auto-close,
  DD/risk locks, FR-034 no-enforcement, FF News, themes, multi-TF slots, OBJECTS, hotkeys,
  persistence, drag/free scroll and hide/show/zoom header fixes (#107-#117), with controlled-test
  disclosures and residuals (ProfitLimit day-baseline setup; AutoClose 0.02/60% level-2 partial
  not re-exercised; earlier-build exits; Q-011 reference zoom trigger unproven);
- 2026-12-22 independent re-audit on `666224a` returned **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-22.md`) with blocking findings R-1..R-4
  (FR-019/020/021 runtime wiring, 20 unused inputs, FF News init retry ordering, tooltip newline
  encoding) plus non-blocking cleanup notes. Remediation PR #121-#127 is recorded and live
  verified in `docs/verification/live-remediation-2026-12-22.md` (open/pending labels and DD
  expanded lines, SCALP drag pending creation, resting entry/SL line modify + CANCEL cleanup,
  ShowLiveRR/ShowTradeSLTP visibility, SL lock restore, RRBasis/line-style/TFStyle/icon presets;
  all 88 inputs wired; accepted Q-004/Q-005/Q-009 history findings only);
- second fresh 2026-12-22 re-audit on `990050c` returned **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-22-second.md`) for B-1..B-3/M-1/M-2 and
  cleanup. PR #129 fixes SL-removal lock restoration, TFStyle alternate-row tracked evidence
  (`docs/verification/evidence/R-31-tfstyle-row.tsv`) + vertical-close draw/delete runtime,
  Q-012 bounded non-parity input semantics, MARKET `InpRRBasis=0` reference price, tautology/
  behavior tests, explicit label refresh and stale-doc/taxonomy cleanup; B-1 live removal test
  was market-closed (no order placed) and MARKET `InpRRBasis=0` screenshot check showed
  `R:R 10.00`;
- live smoke evidence is recorded across sessions: 2026-12-18 partial SELL/25%
  (`docs/verification/live-smoke-2026-12-18.md`), 2026-12-21 morning blocked preflight
  (`docs/verification/live-smoke-retry-2026-12-21.md`), 2026-12-21 owner-approved temporary
  reference-toggle partial attempt exposing/fixing the FR-014 DIR initial-state defect
  (`docs/verification/live-smoke-2026-12-21.md`; DIR fix compiled 0/0), and the **clean
  isolated 2026-12-21 sequence** (`docs/verification/live-smoke-2026-12-21-clean.md`):
  reference expert temporarily detached/restored, rebuilt EA loaded, market SELL 0.04
  XAUUSD_l filled 3657.39 with broker SL 3658.40/TP 3647.40 and Magic 990011 verified,
  25% -> 0.03, 75% -> 0.01, below-minimum 25% skip stayed 0.01/no deal, 100% -> 0/0 with
  exact journal templates, 4 session screenshots, panel restored, 7 day PNGs counted/removed
  (48 PNG/51 total restored);
- independent/owner verifier sign-off and contact-sheet visual review: earlier
  non-implementer candidate audit was **PASS WITH DECLARED CAVEATS**
  (`docs/verification/independent-verification-1.0.0.md`; not release/tag approval); the
  2026-12-21 audit on `2ef0028` returned **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-21.md`) and the fresh 2026-12-22 audit
  on `666224a` also returned **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-22.md`) and second fresh audit on
  `990050c` returned **REJECT / NOT QUALIFIED**
  (`docs/verification/independent-verification-2026-12-22-second.md`); R-1..R-4 and
  second-pass B-1..B-3/M-1/M-2 remediation is recorded above. Contact-sheet visual/masking
  review is signed 2026-12-21 (pass with disclosed caveats; visual only, not forensic/OCR
  proof; not release/tag approval: `docs/verification/contact-sheet-review-worksheet.md`).
  Third fresh 2026-12-22 non-implementer audit on `a243ad0` returned **PASS / QUALIFIED FOR
  RELEASE CLOSURE** (`docs/verification/independent-verification-2026-12-22-third.md`); minor
  N-1 cleanup-object wording and N-2 Codebase Memory metadata were corrected during release
  closure. Release `1.0.0` closure (VERSION, CHANGELOG `[1.0.0]`, README/BOARD/state and tag
  `v1.0.0`) follows owner blanket authorization 2026-12-19 with green CI required on the
  release commit; final release sign-off is not self-certified.
