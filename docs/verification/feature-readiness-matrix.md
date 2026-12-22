# Feature readiness matrix - ABF Expert 1.0.2 released

- Status: **released 1.0.2 (2026-12-22; annotated tag `v1.0.2`; prior `1.0.1`/`1.0.0` tags `v1.0.1`/`v1.0.0`)**; bounded/disclosed residuals remain non-parity and are not claimed exact parity.
- Prepared: 2026-12-19; updated 2026-12-22 for 1.0.2 closure after fresh independent non-implementer magic-patch audit PASS on PR #137/`4008ebd` (`docs/verification/independent-verification-2026-12-22-magic-patch.md`), live magic-separation record `docs/verification/clone-magic-990012-2026-12-22.md`, PR CI `51005340658`/main CI `51005471376`; prior 1.0.1 panel parity closure on `9e2ab94` and 1.0.0 closure retained as history.
- This is an implementer-prepared evidence map; independent non-implementer verification is recorded in `docs/verification/independent-verification-2026-12-22-third.md` (1.0.0), `docs/verification/independent-verification-2026-12-22-patch.md` (1.0.1) and `docs/verification/independent-verification-2026-12-22-magic-patch.md` (1.0.2) (FR-PRC-016).
- Fixture totals: **14 parity pairs / 0 diffs** (`tests/fixtures/parity`): 13 exact tool pairs
  plus the scoped R12 RSI segment pair (`015/rsi_segments_m1_live_r12`).
- Automated totals on `4008ebd` and release closure: compile **0 errors/0 warnings**;
  **167 pure + 23 process tests**; source policy **92 MQL5 files** clean; all 88 inputs referenced.

| Feature | Requirements / scope | Fixtures and evidence present | Remaining gap / verification state |
|---|---|---|---|
| 000-process-and-toolchain | FR-PRC-001..020; process, graph-first, REA limits, Git/CI, status consistency | Constitution mirror, traceability 97/97, state/status gates and 23 process tests; README/BOARD/CHANGELOG/VERSION enforced by `check_state.py`; REA EX5 unsupported; Codebase Memory exclusions/MQL5 parser recorded; live completion record added via PR #118; patch records `live-panel-parity-2026-12-22.md`/`clone-magic-990012-2026-12-22.md` + independent audits | Third fresh audit PASS on `a243ad0` for 1.0.0; independent patch audit PASS on `9e2ab94` for 1.0.1 and on `4008ebd` for 1.0.2; Q-004/Q-005/Q-009 accepted without rewrite; Q-013 clone magic 990012 recorded; released via PR #131/tag `v1.0.0`, PR #134/tag `v1.0.1` and PR #137/tag `v1.0.2` |
| 001-reference-environment-and-inputs | FR-ENV-001/002 | `tests/fixtures/inputs/asfound-inputs.json`, R-09 Strategy Tester limitation, capture protocol and phase 0/1 records | Independent review recorded in third audit report (2026-12-22) |
| 002-quality-security-and-release-foundations | NFR-001..004, SEC-001..004, OPS-001/002, FR-TST-001..004 | Compile 0/0; 167 pure + 23 process tests; source policy 92 files; 14 fixture pairs/0 diffs; redaction tree/history accepted deviations; clean isolated live smoke 2026-12-21 + live completion 2026-12-21/22 + live remediation 2026-12-22 + PR #129 remediation/tests; third audit PASS + release closure PR #131; patch PR #134 CI/main `50999472384`/`50999579827` + patch audit | Released 1.0.1 (prior 1.0.0); Q-004/Q-005/Q-009 accepted historical deviations; Q-012 bounded input semantics recorded; release-commit/main CI recorded in `specs/state.json` |
| 003-panel-frame-and-behavior | FR-001..006, FR-061; panel/zoom/visibility/layout | Contract tests + R-36 layout fixture + signed contact sheets; live panel/drag/zoom/free-scroll in `live-completion-2026-12-21.md`; PR #112 enabled mouse-move drag; PR #114 isolated cloned zoom key (Q-011); PR #116/#117 fixed hide/show/zoom header controls; T-003-09/PR #134 restores live glyphs/pressed states/section collapse/enlarge zoom with `live-panel-parity-2026-12-22.md` + R-37 evidence | R-36 remains owner-layout ADR not reference post-removal observation; clone enlarge heights/font metrics bounded as disclosed; third fresh 1.0.0 audit PASS and fresh 1.0.1 patch audit PASS on `9e2ab94` (minor M-1..M-3 remediated) |
| 004-order-sizing-and-inputs | FR-007..011 | Pure money/sizing/input tests; live high-risk modal exact four-line text + Yes/No paths (No no order, Yes own-magic order); own magic preserved through close/modify (#109); 0.01/0.04 sizing live in smoke/completion records; T-004-07/PR #137 sets clone default `InpMagic`/footer to `990012` while SRS/reference fixture keeps `990011`, live record `clone-magic-990012-2026-12-22.md` | Borderline typed/action fallback cases remain bounded to R-32 reference evidence + unit contracts; magic separation independently audited PASS on `4008ebd`; old `990011` clone globals untouched (O-1) |
| 005-order-entry-modes | FR-012..017 | Contract/retcode/cancel tests; live pending BUY/SELL STOP geometry (#107), exact CANCEL template, SELL STOP fill + broker SL; market SELL live smoke; DIR SELL boot fix + regression; high-risk confirmation; flat cleanup | Third fresh audit PASS (2026-12-22) |
| 006-live-rr-and-scalp | FR-018..021 | Pure RR/lock/scalp tests; live MARKET setup quick-RR/lock/rearm/re-lock highlight; live 2026-12-22 remediation: SCALP drag pending `ABF-Quick#` placement/one-shot off, open/pending `PP_RTXT_*` labels, `InpShowLiveRR`/`InpShowTradeSLTP` visibility, resting pending entry/SL drag modify preserving comment, CANCEL cleanup; B-1 SL-removal lock refusal/restore source+behavior tests and explicit label refresh after pending modify/CANCEL; reference R-11/R-32 fixtures | FR-033 scalp lock refusal path is contract/code verified (SET lock blocking live-verified 2026-12-21); B-1 live removal test blocked by market-closed retcode 10018 (no order placed, flat 0/0); Final capture-tick R:R label drift disclosed; third fresh audit PASS (2026-12-22) |
| 007-trade-exit-management | FR-022..028 | Partial-close/selective/risk-free/trailing/auto-close tests; clean smoke 25/75/skip/100 + broker SL; live selective profit/loss, RISK FREE success/skip templates, TRAIL/PROFIT TRAIL gate + close reset, AUTO CLOSE level-1 partial + break-even stop, close-deal own magic; AutoClose partial key fixed to `appct` (#127) | AUTO CLOSE live run used 0.02/60% due sizing; clone level-2 partial not re-exercised live (reference C260/C261 prove 0.04/45% level1/level2) - disclosed verification residual; some exits ran on earlier same-day builds; third fresh audit PASS (2026-12-22) |
| 008-drawdown-and-risk-protection | FR-029..034 | DD/profit-limit/risk-guard/auto-close-DD pure tests; live DD overlay/drag, RISK GUARD close/magic, AUTO-CLOSE DD lock/block/release, PROFIT LIMIT controlled lock/block/release, FR-034 low-field no-enforcement accepted order + restore; live 2026-12-22 expanded `DDH_OPEN`/`DDH_FLOAT` below-threshold state and cleanup (`InpTradeOkSec` >=30 `ok` transition source/contract tested, not live-claimed) | PROFIT LIMIT controlled day-baseline setup disclosed (original keys backed up/restored, local script deleted); third fresh audit PASS (2026-12-22) |
| 009-chart-tools-common-rules | FR-035..038; tool toggles/roots/common rules | Tool registry/prefix/visibility/state tests; independent multi-TF slots live (#111): POC/POCH, FIB/FIBH, TFC/TFC, EMA/EMAH counts + independent removal/cleanup; OBJECTS timeframes 2097151->0->2097151 and visible reset | Full same-tick reference parity for every multi-TF live snapshot remains bounded; third fresh audit PASS (2026-12-22) |
| 010-chart-tools-levels | FR-039..043; trendlines, EMA, Fibonacci, POC, higher-TF candles | 7 fixture pairs: `ema_m1_live`, `fibo_m1_live`, `poc_m1_live`, `tfc_m1_live`, `tfc_m1_live_r12`, `trendlines_m1_live`, `trendlines_m1_live_s3`; R-17/R-18/R-25/R-26; Q-006/Q-007 | Multi-TF toggles verified live; TLINES+TLH1 snapshot one line per TF + M1 row label (slot0-only row labels; same-tick higher-TF anchor parity not compared); trendline tolerance/selection residual bounded; third fresh audit PASS (2026-12-22) |
| 011-chart-tools-fvg-ifvg | FR-044; FVG quality score/state and IFVG zones | R-27/R-27b/R-28 TSVs; live R12 common-state 12/12; owner Q-008 live state model; compiled renderers/tests; OBJECTS live toggle verified with active tools | Bounded non-parity residuals: D/C/S formulas, display filter/DASH; no full exact fixture pair; third fresh audit PASS (2026-12-22) |
| 012-chart-tools-structure | FR-045; BOS/CHoCH structure | 1 fixture pair: `structure_m1_live` (38 events); R-20 evidence; R12/S2/S3B live exact checks | Third fresh audit PASS (2026-12-22) |
| 013-chart-tools-order-block | FR-046; OB zones/members/score/grade | R-29/R-35 evidence TSVs; compiled renderer/tests; OBJECTS live timeframes/visibility verified | Bounded non-parity residuals: exact score formula, dynamic grade thresholds, selection filter; no exact fixture pair; third fresh audit PASS (2026-12-22) |
| 014-chart-tools-supply-demand | FR-047; SD zones | 1 fixture pair: `supply_demand_m1_live` (84 objects); R-30 evidence (142 instances, 90 touches); M1 min-age scope fix | Other-TF capture breadth remains bounded; third fresh audit PASS (2026-12-22) |
| 015-chart-tools-rsi-divergence | FR-048; RSI 3-push divergence | 1 scoped fixture pair: `rsi_segments_m1_live_r12` (exact L1/L2 segments); R-22 evidence; min-age 10/recency 250 bounds | Chart-scale `_LBL` price, exact recency/min-age constant and future live qualifying-pattern confirmation remain bounded residuals; third fresh audit PASS (2026-12-22) |
| 016-chart-tools-candle-timer-key-levels | FR-049/050 | 1 fixture pair: `candle_timer_m1_live` (masked timer text); R-19 H1/H4 evidence; R-23 timer evidence | Key-level MN1/future D1 transitions not captured; third fresh audit PASS (2026-12-22) |
| 017-chart-tools-sessions-ichimoku | FR-051/052 | 3 fixture pairs: `sessions_m1_live`, `sessions_m1_live_r12`, `ichimoku_m1_live`; R-23/R-24 evidence; snapshot-price tolerance documented | Third fresh audit PASS (2026-12-22) |
| 018-themes-and-news | FR-053/054 | Theme palette/color tests + R-21; live dark/light captures 674 objects stable + palette/tag checks; live FF News 49-event feed High-only -> 6 objects, shared cache 0/6/16 min ages, toggle/removal, single allowlisted URL (#110) | Third fresh audit PASS (2026-12-22); R-21/R-34 residuals bounded |
| 019-screenshot-and-objects | FR-055/056 | Screenshot/lifecycle/object-visibility tests; clean smoke generated 4 entry/exit PNGs and restored 48 PNG/51 files; OBJECTS live timeframes gray/green/hidden-reset across reattach/restart | Screenshot naming/pairs verified in smoke records; full visual review bounded; third fresh audit PASS (2026-12-22) |
| 020-diagnostics-hotkeys-persistence-sound | FR-057..060 | Hotkey/state/persistence/line-soft/sound tests; R-31/R-32; live keys OFF ignores D, ON real-newline full tooltip (#115/#122), D/P/Q toggles, Shift+D ignored, no orders; SCALP/SOUND button toggles; field/toggle/tool/news/offset/zoom/collapse persistence across detach + graceful restart (#113 flush); sound persisted; 2026-12-22 live line style/RR basis (+ MARKET `R:R 10.00` screenshot check) /TFStyle/icon presets, TF close-line draw/delete runtime + tracked `R-31-tfstyle-row.tsv` evidence, all 88 inputs referenced; Q-012 bounded input semantics recorded in `specs/state.json` | Untested `InpHotkeyMod` values remain bounded per R-31; `InpLineSoftPct` sampled interpolation and `InpFontScalePct` no-effect host observation remain bounded; no sound emulation per D-04; third fresh audit PASS (2026-12-22) |

## Release-gate summary

1. **Inside-repo automated evidence:** all gates green on third-audited main `a243ad0` (CI run `50917216975`) and release closure PR #131: compile 0/0;
   14 fixture pairs / 0 diffs; **167 pure + 23 process tests**; source policy 92 MQL5 files;
   traceability 97/97; state/constitution/redaction tree clean; history scan reports only
   accepted Q-004/Q-005/Q-009 findings. Independent earlier candidate audit
   `docs/verification/independent-verification-1.0.0.md` passed with declared caveats;
   the 2026-12-21 audit on `2ef0028`, the fresh 2026-12-22 audit on `666224a`, and the
   second fresh 2026-12-22 audit on `990050c` were **REJECT / NOT QUALIFIED**
   (`docs/verification/independent-verification-2026-12-21.md`,
   `docs/verification/independent-verification-2026-12-22.md`,
   `docs/verification/independent-verification-2026-12-22-second.md`). Findings R-1..R-4 were
   remediated in PR #121-#127; second-pass B-1..B-3/M-1/M-2 and cleanup were remediated in
   PR #129 (merged `4a45bd9`, main CI `50916755730`). Third fresh non-implementer audit on `a243ad0`
   returned **PASS / QUALIFIED FOR RELEASE CLOSURE**
   (`docs/verification/independent-verification-2026-12-22-third.md`) with Minor N-1/N-2 corrected
   in release closure PR #131; release tag `v1.0.0` follows owner authorization 2026-12-19 after
   green CI on the release commit. Contact-sheet
   visual/masking review is signed 2026-12-21 (pass with disclosed caveats; not release/tag
   approval). Clean isolated live-smoke evidence: `docs/verification/live-smoke-2026-12-21-clean.md`;
   owner-directed live completion evidence: `docs/verification/live-completion-2026-12-21.md`;
   remediation live evidence: `docs/verification/live-remediation-2026-12-22.md`.
2. **Bounded owner-accepted disclosures + controlled-test disclosures:** Q-004/Q-005/Q-009
   historical redaction deviations accepted without rewrite; Q-006 TSV basis; Q-010 owner
   presence waived for the clean smoke; Q-007/Q-008 resolved by owner; bounded residuals in
   `tests/parity/bounded_residuals.json` and per-feature specs; Q-012 bounded input semantics
   (commission conversion, EMA label/box gating, hotkey CSV mapping, quick-snap rounding,
   dark soft blend, plural trade wording, TFStyle close-line naming/style/lifecycle) are
   non-parity disclosures with no exact parity claim; controlled PROFIT LIMIT
   day-baseline setup, 0.02/60% AUTO CLOSE run (level-2 partial residual), earlier-build exit
   provenance and Q-011 reference zoom trigger unproven are recorded in the live completion
   record. New 2026-12-22 residuals/limits (AutoClose clone level-2 live coverage; higher-TF
   trendline same-tick snapshot/label comparison) are disclosed as verification limitations for
   independent audit judgement; no separate owner acceptance is claimed for those two items.
3. **Release closure (2026-12-22):** third fresh independent audit PASS on `a243ad0`; release
   closure PR #131 sets `VERSION` `1.0.0`, `CHANGELOG [1.0.0]` and README/BOARD/state released
   with annotated tag `v1.0.0`, under owner blanket authorization 2026-12-19. Release-commit CI
   and post-merge main CI run IDs are recorded in `specs/state.json` via post-release sync.
   `deployment_status` remains `not_deployed` (separate gate).
