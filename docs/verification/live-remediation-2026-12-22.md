# Live remediation verification - 2026-12-22

- Status: **implementer live verification of remediation PRs #121-#127 recorded; release remains `unreleased`; independent re-audit and release-commit CI pending; no `v1.0.0` tag.**
- Build tested: main `d2db924` (rebuilt `ABFExpert.ex5`, loaded in terminal by removing old instance and attaching from Navigator; terminal log `expert ABFExpert loaded successfully`; compile 0 errors / 0 warnings).
- Authorization and allowlist: owner blanket authorization 2026-12-19 plus owner 2026-12-21 direction to complete runtime/live verification; `XAUUSD_l` only, `0.01`-`0.04` lots, own magic `990011` only, never touch magic-0/foreign positions/orders; flat before/after; own orders/positions closed or cancelled; sanitized evidence only.
- Sanitization: no account number, balance, initial-balance value, ticket, comment suffix, raw log path or machine path is recorded. Placeholders (`<ticket>`, `<entry>`, `<sl>`, `<tp>`, `<pct>`, `<usd>`, `<delta>`) replace environment-specific values. Raw captures/logs stay local and uncommitted.

## R-1 runtime wiring and FR-019/FR-020/FR-021/FR-033

- **SCALP DRAG gesture (FR-020):** SCALP armed via the panel button; press/drag/release on blank chart placed one own-magic pending order (`0.01` lots, magic `990011`, comment prefix `ABF-Quick#<suffix>`). A drag below `InpQuickMinPx` was not separately repeated in this pass (contract tests + reference R-32 evidence remain the threshold anchor). Successful placement switched SCALP button OFF (one-shot auto-off) and persisted state.
- **Open/pending labels (FR-019):** immediately after pending placement, chart capture showed draggable custom lines `PP_QLINE_ENTRY_<ticket>` / `PP_QLINE_SL_<ticket>` and labels `PP_RTXT_SL_<ticket>`, `PP_RTXT_SL_<ticket>_H`, `PP_RTXT_TP_<ticket>` with signed USD/percent text placeholders; cancelled order cleared lines/labels to baseline.
- **Open trade labels and expanded DD overlay (FR-019/FR-029/FR-032):** a controlled own-magic `0.01` market position (fixed own SL/TP, opened via local MT5 helper under the same allowlist) produced live `PP_RTXT_RR_<ticket>` (live R / target), `PP_RTXT_SL_<ticket>`, `PP_RTXT_SL_<ticket>_H`, `PP_RTXT_TP_<ticket>`, `DDH_OPEN` text `1 trade open 00:00:02` (below-threshold color) and `DDH_FLOAT` `Floating <sign><pct>% (<sign>$ <usd>)` at offsets above `DDH_BOX`. Position closed immediately; post-close capture had no `PP_RTXT_*`, `DDH_OPEN` or `DDH_FLOAT` objects. Account flat `0 positions / 0 orders`.
- **Visibility inputs live:** with `InpShowLiveRR=false` and an open own position, capture showed only `PP_RTXT_SL_<ticket>`, `PP_RTXT_SL_<ticket>_H`, `PP_RTXT_TP_<ticket>` (RR label absent). With `InpShowTradeSLTP=false`, capture showed only `PP_RTXT_RR_<ticket>` (SL/TP labels absent). Both positions closed; flat after each run; default preset restored.
- **Resting pending modify (FR-021):** live drag of `PP_QLINE_ENTRY_<ticket>` shifted order entry/SL/TP together by the same price delta while preserving comment `ABF-Quick#<suffix>`; live drag of `PP_QLINE_SL_<ticket>` changed only SL while entry/TP and comment stayed unchanged. CANCEL removed the pending order and custom lines/labels (capture confirmed no leftover `PP_QLINE_*`/`PP_RTXT_*`).
- **Risk-lock refusal path (FR-033):** scalp drag calls `ScalpDragBlockedByRiskLocks` + `OrderGatewayRiskLockAllows` and refuses before sending; lock/gateway templates and contract tests pass. SET lock blocking remains live-verified in `live-completion-2026-12-21.md`; scalp lock-path live refusal was not re-triggered in this pass.
- **Lock SL after entry (R-31):** with `InpLockSLAfterEntry=true` and an owned `0.01` position, externally moving SL farther from market was rejected/restored to the previous stop within ticks; moving SL closer was accepted; position closed and default preset restored. With default `false`, no assertion beyond model tests.

## R-2 input behavior

- **RR basis and line styling live:** preset `InpRRBasis=0` armed P.BUY and produced `PP_RRLBL` text `R:R 10.00` (geometric ratio). Preset `InpLineColEntry/SL/TP=255/65280/16711680`, `InpSLTPDotted=false`, `InpLineWidth=5`, `InpLineFontSize=14` armed P.BUY and captured line colors `255/65280/16711680`, style `0`, width `5`, setup text font size `14`; default preset restored. `InpLineSoftPct` lookup table is covered by source/evidence tests (`R-31` sampled light colors 0..80, saturation >=80; bounded piecewise interpolation).
- **TFStyle live:** preset `InpTFStyle=0` removed `PPUI_L_TFC`/`PPUI_BTN_TFC0..3` and rendered `PPUI_BTN_TF0..4` at x `10/65/120/175/230`, y `593`, width `53`, height `22`, texts `M5/M15/M30/H1/H4`, with TF0/TF1 active green and TF2..4 gray; default preset restored. TF buttons toggle/persist through runtime state keys.
- **Icon buttons live:** preset `InpIconButtons=false` rendered `PPUI_BTN_KEYS` text `KEYS`, font `Segoe UI` 8, `26x17` and `PPUI_BTN_SOUND` text `SOUND`, font `Segoe UI` 8, `26x17`; default preset restored.
- **Hotkeys, EMA labels, commission, font scale, quick snap/min:** `InpHotkeys` CSV mapping, `InpEMALabels` gating of EMA end labels/box, `InpCommissionPerLot` extra-cost conversion, `InpQuickSnapPx`/`InpQuickMinPx` and bounded `InpFontScalePct` no-op are wired and covered by contract tests (`tests/pure/test_panel_input_options.py`, `test_trade_labels.py`, `test_scalp_tp.py`, `test_setup_style.py`, `test_risk_free.py`); no separate live preset run was performed for those five in this pass. `InpFontScalePct` remains the bounded R-31 observation (5/50/150 no host-visible change; no formula claimed). `InpCommissionPerLot` default `0.0` live behavior is unchanged; non-zero conversion is a documented bounded derivation.

## R-3 and R-4 regression checks

- **FF News init retry (R-3):** `RtRuntimeInit` now resets `g_rtNewsLastFetch` / `g_rtNewsRetryPending` before the initial `RtFetchAndPlotNews()`; test asserts ordering and that failure state set by `RtFetchAndPlotNews` survives for timer `FfNewsRetryDue` retry.
- **Tooltip encoding (R-4):** panel, KEYS, setup-zone and FVG tooltip literals now render actual newlines; `test_panel_layout.py` decodes fixture C-style escapes and verifies evaluated MQL5 literals; `test_hotkey_map.py` verifies rendered KEYS tooltip newlines and OFF/ON text.

## Automated gates on remediated code main `d2db924`

- MetaEditor compile: **0 errors / 0 warnings**.
- Pure/process tests: **167 pure + 23 process tests** pass.
- Fixture parity: **14 pairs / 0 diffs** (self-test passes).
- Source policy: **90 MQL5 files** clean; all 88 declared inputs referenced outside `Inputs.mqh`.
- Traceability 97/97; state/constitution OK; redaction tree clean; history scan reports only accepted Q-004/Q-005/Q-009 findings (owner-accepted without history rewrite).
- Main CI runs for #120-#127 all green: `50897606487` (#120), `50902552586` (#121), `50903121020` (#122), `50904022433` (#123), `50904873725` (#124), `50905474103` (#125), `50906458301` (#126), `50906822194` (#127).

## Disclosures, residuals and cleanup

- Controlled live market round-trips (entry/close) used a local MT5 helper under own magic `990011`, `0.01` lots, fixed SL/TP; no external/magic-0 order or object was touched; account was flat before and after.
- Carried verification residuals from `live-completion-2026-12-21.md` remain disclosed, not hidden: clone AUTO CLOSE live run used `0.02`/`60%` and level-2 partial was not re-exercised live (reference C260/C261 prove 0.04/45% level-1/level-2); higher-TF trendline same-tick label/snapshot parity not independently compared; some earlier exit/multi-TF evidence came from earlier same-day builds; Q-011 exact reference zoom trigger unproven. These are verification limitations for independent audit judgement, not claims of exact parity.
- Final cleanup check: MT5 API `0 positions / 0 orders`, no dialogs/alerts; clone panel restored with default preset `CAP-20261210-asfound.set` (SCALP OFF, EMA/tools OFF, setup empty, no `PP_RTXT_*`/`PP_QLINE_*`/`ABFEMA_*`/`ABFEMB_*` toggles left); final capture `686` chart objects = `674` EA baseline objects + `12` terminal autotrade-history objects generated by the sanitized own-magic test round-trips. Temporary local preset `ABF_tmp_emalfalse.set` deleted; raw logs/captures and local helper scripts remain local-only. No `VERSION`, no `v1.0.0` tag.
