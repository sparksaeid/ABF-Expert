# Verification — Phase 2 exits and risk protection (features 007–008)

- Date: 2026-12-16 · Tier: T3 · Source: `docs/source/SRS.md` v3.13

## Feature 007 — trade exit management (T-007-01…08)

- Added `src/exit/{PartialClose,SelectiveClose,RiskFree,Trailing,AutoClose}.mqh`; extended `src/core/Log.mqh` with exact partial/skip/selective/risk-free/trail-reset/auto-close templates and `src/entry/OrderGateway.mqh` with CTrade-backed partial/full close and position modify helpers.
- Added 7 pure contract test files (`test_partial_volume/selective_close/risk_free/trailing/profit_trail/auto_close/auto_close_pct.py`) covering FR-022…FR-028; total pure tests now 72 pass.
- MetaEditor temp-wrapper compile of Inputs + State + Log + OrderGateway + all exit modules: `Result: 0 errors, 0 warnings`.
- Source policy scans 24 MQL5 files clean; exit modules contain no direct trade API calls (all through `OrderGateway.mqh`).
- Evidence limit: contract/compile only. Live/sequence traces C145-C161/C257/C260/C261/R-01/R-02/R-10/R-33 and broker fill behavior are recorded in later live/completion evidence; RiskFree non-zero commission-per-lot conversion remains bounded/non-parity (`Q-012`, `tests/parity/bounded_residuals.json`).

## Feature 008 — drawdown overlay and risk protection (T-008-01…07)

- Added `src/risk/{DrawdownOverlay,ProfitLimit,RiskGuard,AutoCloseDD,RiskLocks,DdLimits}.mqh`; extended `src/core/State.mqh` with `StateAccountKey` for `ABF_<account>_DAYBAL`/`DAYKEY`, `src/core/Log.mqh` with profit-limit/risk-guard/auto-close-DD templates, and `OrderGateway.mqh` with owned-trade close-all + risk-lock entry refusal helper; ScalpDrag carries lock-block helper.
- Added 7 pure contract test files (`test_dd_math/dd_overlay_text/profit_limit/risk_guard/auto_close_dd/risk_locks/dd_limits.py`); total pure tests now 86 pass; MetaEditor wrapper compile 0 errors/0 warnings; source policy scans 30 MQL5 files clean.
- Evidence limit: contract/compile only; runtime traces C001/C100/C108/C174–C183/R-01/R-05/R-07/R-32 and live locks/overlay behavior remain pending MT5 release-gate evidence. FR-034 deliberately keeps controls persisted with no enforcement.

## Not tested / limitations

- Runtime MT5 parity dump diff, contact sheet, independent verification and live owner-present smoke tests are pending release qualification (`1.0.0`).
- Q-004/Q-005/Q-009 historical redaction deviations are owner-accepted for 1.0.0 (Q-005 2026-12-16; Q-004/Q-009 2026-12-21) without history rewrite; current tree scans clean.
