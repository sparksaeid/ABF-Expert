# Feature readiness matrix - ABF Expert 1.0.0 candidate

- Status: **unreleased candidate; not qualified; no `v1.0.0` tag**
- Prepared: 2026-12-19 from `specs/000..020`, `tests/`, `specs/state.json` and verification records.
- This is an implementer-prepared evidence map, **not independent verification or sign-off**
  (FR-PRC-016). Every feature still awaits owner/non-implementer review of its evidence.
- Fixture totals: **14 parity pairs / 0 diffs** (`tests/fixtures/parity`): 13 exact tool pairs
  plus the scoped R12 RSI segment pair (`015/rsi_segments_m1_live_r12`).

| Feature | Requirements / scope | Fixtures and evidence present | Remaining gap / verification state |
|---|---|---|---|
| 000-process-and-toolchain | FR-PRC-001..020; process, graph-first, REA limits, Git/CI, status consistency | Constitution mirror, traceability 97/97, state/status gates and process tests; README/BOARD/CHANGELOG enforced by `check_state.py`; REA EX5 unsupported recorded; Codebase Memory exclusions/MQL5 parser recorded | Independent verifier sign-off pending; Q-005 history deviation owner-accepted; tree clean, history scan reports accepted old deviation only |
| 001-reference-environment-and-inputs | FR-ENV-001/002 | `tests/fixtures/inputs/asfound-inputs.json`, R-09 Strategy Tester limitation, capture protocol and phase 0/1 records | Independent review of environment/input evidence pending |
| 002-quality-security-and-release-foundations | NFR-001..004, SEC-001..004, OPS-001/002, FR-TST-001..004 | Compile 0/0, source policy 80 files, pure/process/fixture gates, redaction tree clean, live-smoke protocol; clean isolated live smoke 2026-12-21 (SELL 0.04, Magic 990011, SL/TP, 25/75/skip/100, cleanup 0/0, 48 PNG/51 restored) | History accepted deviation Q-005; final independent/owner verifier sign-off and release-commit CI pending |
| 003-panel-frame-and-behavior | FR-001..006, FR-061; panel/zoom/visibility/layout | Contract tests + owner-derived R-36 layout fixture; runtime capture dumps exist outside Git; contact sheets generated and signed 2026-12-21 by independent non-implementer verifier (pass with disclosed caveats; visual/masking only, not release/tag approval) | MT5 runtime panel/drag/zoom fixture diff and final release verification pending; R-36 is owner-layout ADR not reference-observed post-removal |
| 004-order-sizing-and-inputs | FR-007..011 | Pure money-math/sizing/input tests; compile; live smoke used validated 0.04 lot within allowlist (2026-12-18 SELL, 2026-12-21 BUY) | Runtime MT5 validation of all edit/input variants and broker rejects pending independent evidence |
| 005-order-entry-modes | FR-012..017 | Contract/retcode/cancel tests; live smoke market SELL 0.04 filled with own magic `990011` and broker SL/TP (2026-12-18 partial, 2026-12-21 clean isolated); 2026-12-21 DIR initial-state defect (panel SELL vs runtime BUY) fixed with regression guard, compile 0/0 and `MARKET SELL` verified live; setup cleanup verified | Pending order modes/CANCEL runtime captures and remaining fixture parity pending |
| 006-live-rr-and-scalp | FR-018..021 | Pure RR/lock/scalp contract tests; compile | Runtime RR label/lock/scalp UI captures pending owner/verifier evidence |
| 007-trade-exit-management | FR-022..028 | Partial-close/selective/RISK FREE/trailing/auto-close pure tests; live smoke 25% partial close logged/filled (0.01 of 0.04 on 2026-12-18); clean isolated 2026-12-21 25%->0.03, 75%->0.01, below-minimum 25% skip no deal, 100%->0/0 with exact templates; broker SL execution observed earlier isolated attempt | Selective/RISK FREE/trailing/auto-close live sequences remain pending/disclosed; independent final sign-off pending |
| 008-drawdown-and-risk-protection | FR-029..034 | DD/profit-limit/risk-guard/auto-close-DD pure tests; compile | Live/account-state risk overlay and lock behavior verification pending; FR-034 controls persisted/no enforcement recorded |
| 009-chart-tools-common-rules | FR-035..038; tool toggles/roots/common rules | Tool registry/prefix/visibility/state tests; common compiled runtime modules | Full multi-timeframe/runtime toggle fixture parity and independent review pending |
| 010-chart-tools-levels | FR-039..043; trendlines, EMA, Fibonacci, POC, higher-TF candles | 7 fixture pairs: `ema_m1_live`, `fibo_m1_live`, `poc_m1_live`, `tfc_m1_live`, `tfc_m1_live_r12`, `trendlines_m1_live`, `trendlines_m1_live_s3`; R-17/R-18/R-25/R-26 evidence; Q-006/Q-007 dispositions | Trendline ATR tolerance interval residual (R-25) remains bounded; independent sign-off pending |
| 011-chart-tools-fvg-ifvg | FR-044; FVG quality score/state and IFVG zones | R-27/R-27b/R-28 evidence TSVs; live R12 common-state 12/12; owner Q-008 live state model; compiled renderers/tests | Bounded non-parity residuals: D/C/S formulas, display filter/DASH; no full exact fixture pair; owner-accepted disclosure and independent sign-off pending |
| 012-chart-tools-structure | FR-045; BOS/CHoCH structure | 1 fixture pair: `structure_m1_live` (38 events); R-20 evidence; R12/S2/S3B live exact checks | Independent sign-off pending |
| 013-chart-tools-order-block | FR-046; OB zones/members/score/grade | R-29/R-35 evidence TSVs (15 objects, 18 member invariants); compiled renderer/tests | Bounded non-parity residuals: exact score formula, dynamic grade thresholds, selection filter; no exact fixture pair; owner-accepted disclosure and sign-off pending |
| 014-chart-tools-supply-demand | FR-047; SD zones | 1 fixture pair: `supply_demand_m1_live` (84 objects); R-30 evidence (142 instances, 90 touches); M1 min-age scope fix | Independent sign-off pending; other-TF capture breadth noted as remaining scope |
| 015-chart-tools-rsi-divergence | FR-048; RSI 3-push divergence | 1 scoped fixture pair: `rsi_segments_m1_live_r12` (exact L1/L2 segments); R-22 evidence; min-age 10 and recency 250 bounds; R12/S2/S3B checks | Chart-scale `_LBL` price, exact recency/min-age constant, and a future live qualifying-pattern confirmation remain bounded residuals |
| 016-chart-tools-candle-timer-key-levels | FR-049/050 | 1 fixture pair: `candle_timer_m1_live` (masked timer text); R-19 H1/H4 evidence; R-23 timer evidence | Key-level MN1/future D1 transitions not captured; independent sign-off pending |
| 017-chart-tools-sessions-ichimoku | FR-051/052 | 3 fixture pairs: `sessions_m1_live`, `sessions_m1_live_r12`, `ichimoku_m1_live`; R-23/R-24 evidence; snapshot-price tolerance documented | Independent sign-off pending |
| 018-themes-and-news | FR-053/054 | Theme palette/color contract tests, R-21/R-34 evidence TSVs, single allowlisted WebRequest policy; compile | Full visual theme palette fixture and live feed/cache UI verification pending; independent sign-off pending |
| 019-screenshot-and-objects | FR-055/056 | Screenshot/lifecycle/object-visibility tests; live smoke 2026-12-18/2026-12-21 created entry/exit screenshots (clean session 4 PNGs) and cleanup restored journal counts (48 PNG/51 files); journal template evidence | Full screenshot file review/OBJECTS runtime toggle capture pending; independent sign-off pending |
| 020-diagnostics-hotkeys-persistence-sound | FR-057..060 | Hotkey/state/persistence/line-soft/sound contract tests; R-31/R-32 evidence; R-36 owner layout note; no sound emulation per D-04 | Untested hotkey modifier values and runtime diagnostics/persistence visual capture pending; independent sign-off pending |

## Release-gate summary

1. **Inside-repo automated evidence:** all gates green; 14 fixture pairs/0 diffs; 148 pure + 23 process
   tests; compile 0/0; traceability/state/source-policy/redaction-tree clean. Independent
   non-implementer candidate audit: `docs/verification/independent-verification-1.0.0.md`
   (PASS WITH DECLARED CAVEATS; not a release/tag approval). Contact-sheet visual/masking
   review signed 2026-12-21 by independent non-implementer verifier: pass with disclosed
   caveats (visual only, not forensic/OCR proof; not release/tag approval). Clean isolated
   live-smoke evidence recorded `docs/verification/live-smoke-2026-12-21-clean.md`.
2. **Bounded owner-accepted disclosures:** Q-005 history deviation, Q-006 TSV basis, bounded
   residuals in `tests/parity/bounded_residuals.json` (FVG/IFVG, OB, trendline, RSI, R-36).
3. **External gates still open:** final independent/owner verifier sign-off on the updated
   candidate (DIR fix + clean live smoke + remaining matrix gaps/disclosures such as
   pending-order/CANCEL and RISK FREE/trailing live sequences) and green CI on the final
   release commit. Do not tag `v1.0.0` before these are genuinely recorded.
