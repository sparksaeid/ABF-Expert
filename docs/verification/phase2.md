# Verification — Phase 2 exits and risk protection (features 007–008)

- Date: 2026-12-16 · Tier: T3 · Source: `docs/source/SRS.md` v3.13

## Feature 007 — trade exit management (T-007-01…08)

- Added `src/exit/{PartialClose,SelectiveClose,RiskFree,Trailing,AutoClose}.mqh`; extended `src/core/Log.mqh` with exact partial/skip/selective/risk-free/trail-reset/auto-close templates and `src/entry/OrderGateway.mqh` with CTrade-backed partial/full close and position modify helpers.
- Added 7 pure contract test files (`test_partial_volume/selective_close/risk_free/trailing/profit_trail/auto_close/auto_close_pct.py`) covering FR-022…FR-028; total pure tests now 72 pass.
- MetaEditor temp-wrapper compile of Inputs + State + Log + OrderGateway + all exit modules: `Result: 0 errors, 0 warnings`.
- Source policy scans 24 MQL5 files clean; exit modules contain no direct trade API calls (all through `OrderGateway.mqh`).
- Evidence limit: contract/compile only. Live/sequence traces C145–C161/C257/C260/C261/R-01/R-02/R-10/R-33 and broker fill behavior remain pending MT5 runtime fixture/probe evidence; RiskFree commission-per-lot price conversion is unobserved (default 0) and marked `shortcut`.

## Not tested / limitations

- Runtime MT5 parity dump diff, contact sheet, independent verification and live owner-present smoke tests are pending release qualification (`1.0.0`).
- Q-005 historical license-row text deviation remains owner-accepted only for Phase 0 PR; final publication history gate still needs owner decision.
