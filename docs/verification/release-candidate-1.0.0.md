# Release Candidate 1.0.0 — integration & qualification review

- Date: 2026-12-16 · Tier: T3 · Release target: `1.0.0` · Current state: **candidate only; NOT released / NOT tagged**
- Source: `docs/source/SRS.md` v3.13 (SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`)

## What was integrated

- `src/ABFExpert.mq5` is a thin lifecycle entry including all feature modules and delegating to `src/engine/Runtime.mqh`.
- `src/engine/Runtime.mqh` wires panel clicks (sections/zoom/hide/objects/sizing modes/entry modes/DIR/SET/CANCEL/exit partials/selective/risk-free/trailing/auto-close/risk locks/themes/sound/keys/screenshot/free scroll/tool buttons/SCALP toggle and evidence-backed steppers for SIZE/SL/TP/QR), hotkey dispatch to the same actions with real Ctrl/Shift/Alt key-state checks, OnTick new-bar tool refresh + drawdown overlay + profit-limit/auto-close-DD/risk-guard/trailing evaluation using the panel edit-box limits/distances, OnTimer candle timer + session countdown text + ~301s news retry, and OnTradeTransaction screenshot capture (ENTRY/EXIT/BUY/SELL/WIN/LOSS naming/log). News toggle performs the single allowlisted request, logs failure 4014 or fresh event-count logs, and plots selected events/lines through `src/news/FfNews.mqh` (`PP_NEWS_T_*`/`PP_NEWS_L_*`); full cache/share parity and remaining stepper deltas remain bounded/unverified.
- `src/engine/RuntimeSetupUi.mqh` renders dynamic setup objects on arming P.BUY/P.SELL/MARKET and removes them on toggle-off: HLINE entry/SL/TP with captured colors/styles/tooltips, SL/TP zones, entry/SL/TP texts with lot/risk/percent values, 1R..5R grid lines/labels, `PP_RRLBL` live R:R label, `PP_RRLOCK`/`PP_RR_1..5` quick-RR controls, and `PP_PFLOCK` in MARKET mode; object drag events move SL/TP (or translate all for entry) and redraw.
- `src/engine/RuntimeControls.mqh` holds edit-box stepper routing and shared news fetch/retry helper.
- `src/engine/ToolEngine.mqh` renders the full chart-tool button set through the existing contract names/math: EMA (5 periods), POC, Fibonacci 7 levels/golden zone/legend, FVG/IFVG, higher-TF candles (B/L/U); `ToolEngineOverlay.mqh` adds trendlines (strict ±3 pivots, age<140, ATR tolerance, touch count/labels) and key levels (H1/H4/D1 per-TF gating/colors/styles/labels); `ToolEnginePrice.mqh` adds BOS/CHoCH structure lines and bounded-candidate order blocks (`FM_OB_MT5_*`); `ToolEngineRsiSd.mqh` adds RSI 3-push divergence (with optional 5-object window) and supply/demand 8-TF zones; `ToolEngineIchimoku.mqh` adds Ichimoku lines/spans/cloud/chikou and 39 session bands. These runtime selections are candidates; exact parity remains unverified/bounded where declared.
- MetaEditor CLI compile of `src/ABFExpert.mq5`: **0 errors, 0 warnings** (local compile log `build/compile-abfexpert.log`, ignored by Git).
- Python gates: **143 pure tests + 15 process tests pass**; source policy scans 75 MQL5 files clean; traceability 97/97 requirement IDs mapped to tasks; state check/mirror/redaction tree clean (306 files).

## §16.3 release qualification — NOT met (hard blockers)

1. **Runtime behavior/parity not implemented or verified:** feature closures rest on pure contract/compile checks; `src/ABFExpert.mq5` runtime engine wiring covers panel/hotkey/timer/trade-screenshot/news plotting and all chart-tool button families through candidate renderers, but behavior is not exercised in MT5 and exact tool selections remain bounded/unverified where declared (OB score/grade/selection, FVG D/C/S, trendline fit factors, RSI recency, Ichimoku visual opacity, key-level/session level derivation). `tests/parity/validate` has **0 golden fixture pairs**; R-19/R-21/R-22/R-24/R-25/R-26/R-27/R-27b/R-28/R-29/R-30/R-33/R-34/R-36 runtime comparisons have not been executed.
2. **Contact sheet:** reference vs clone visual contact sheet not produced/reviewed (R-36 derived panel caveat remains).
3. **Independent verification (FR-PRC-016/017):** no non-implementer verifier sign-off; self-tests/compile cannot certify parity or release.
4. **Live smoke tests (FR-TST-003/FR-PRC-019):** owner-present open-market 0.01–0.04-lot fills, broker SL/TP, partial deals, screenshot files, cleanup counts not executed; MT5 and reference are available per owner but live ordering requires per-session owner authorization/allowlist.
5. **Redaction history gate (SEC-003):** `check_redaction.py --history` still reports the owner-accepted Phase 0 historical license-row text deviation (Q-005); SEC-003 requires clean history or explicit owner acceptance/visibility decision before `1.0.0`.
6. **Bounded residuals / evidence discrepancies:** FVG D/C/S/filter/DASH, OB score/grade/selection, trendline tolerance intervals, RSI recency, R-36 owner layout caveat, Q-006 R-25 TSV wording discrepancy are tracked in `tests/parity/bounded_residuals.json` / `docs/open-questions.md`; owner acceptance is required at release.
7. **Status consistency (FR-PRC-017):** `specs/state.json` remains `release_status: candidate`, no `v1.0.0` tag; VERSION/CHANGELOG/README/board/tag have not been released because the qualification gates above fail.

## Decision

**Do not tag `v1.0.0` and do not claim release.** The repository is an integrated, compile-green contract candidate with all 97 requirements task-mapped, not a qualified behavioral clone. Next action: complete runtime engine wiring and execute golden fixture/contact-sheet/live-smoke evidence with owner authorization and independent verification; then reconcile Q-005/Q-006 and bounded residual acceptance before tagging `v1.0.0`.
