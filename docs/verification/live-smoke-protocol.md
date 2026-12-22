# Live smoke-test protocol (FR-TST-003, FR-PRC-019, SEC-004)

Tier: T3 (money/order paths). This protocol is a required evidence path for features whose behavior cannot be proven by fixture diffing alone. Strategy Tester is **not** a reference oracle (R-09).

## Preconditions (stop if any fail)

- [ ] Owner present and explicit per-session authorization recorded (date, scope, allowlisted symbol/side/actions).
- [ ] Market open for the allowlisted symbol; broker connection healthy; no external activity on the shared account (if seen, pause automation/stop).
- [ ] Test account/window clean baseline recorded: `positions_total`, `orders_total`, journal file list, screenshot folder list (counts only; no account/ticket/balance secrets in shared notes).
- [ ] Test sizes only **0.01–0.04 lots**; EA magic **990012** (clone default; reference expert preset **990011** is foreign to clone) only; never touch magic-0/foreign positions or objects to make a test pass.
- [ ] UI automation: verify foreground window/process before each action batch, verify each effect by independent observation (object dump diff, screenshot, journal), prefer clipboard paste under non-Latin keyboard layouts and read values back.

## Smoke matrix

| Case | Steps | Expected evidence |
|---|---|---|
| Pending fill | SET one pending buy/sell at tiny size; wait fill or controlled market movement | order/position before/after counts; fill deal; exact journal/Alert templates |
| Market entry | MARKET + DIR + SET tiny size | position count +1; magic 990012; comment pattern per FR-011 |
| Broker-side SL/TP | place tiny position with broker SL/TP | SL/TP recorded on position; close reason `[sl ...]`/`[tp ...]` when hit |
| Partial deal / partial close | close 25/50/75/100% on tiny position | remaining volume floored to step; exact template; skip below-minimum case |
| Risk-free / trailing (when in scope) | toggle controls with tiny position | SL movement evidence; exact templates; close resets toggles |
| Screenshot journal | SCREENSHOT ON; entry + partial/full exit | PNG files in `MQL5\Files\ABF_Journal` with exact naming/log line |
| Cancel pending | place 2 scalp pendings; CANCEL | orders_total returns baseline; exact template; magic/foreign untouched |

## Cleanup and evidence

- [ ] Close/cleanup every test position/order created by the session; delete test screenshot/journal files only from the test run as authorized; verify `positions_total`/`orders_total` return to the recorded baseline.
- [ ] Record: date/operator, authorization reference, symbol, cases run, before/after counts, journal excerpts (sanitized), fixture diff links, results pass/fail, deviations/limitations, cleanup verification.
- [ ] Shared evidence must pass redaction (SEC-001/FR-PRC-020): no account numbers, balances, tickets, license data, credentials or machine paths; screenshots/logs sanitized before sharing.
- [ ] Stop and report on: owner absent, cleanup failure, unexpected external positions/activity, repeated gate failure, or secret exposure risk.

## Strategy Tester limitation (R-09)

An isolated portable MT5 Strategy Tester run loaded the reference `.ex5` (one-day M1 non-visual test passed; visual test started) but showed `NOT AVAILABLE IN STRATEGY TESTER` and a `LICENSE INACTIVE` banner; chart-tools section was absent and trading-control clicks produced no action while header controls worked. Therefore the Strategy Tester cannot be the parity oracle for license-gated trade/risk controls; use frozen fixture parity plus owner-present live smoke evidence.

## Current status

Protocol documented; no live smoke session has been executed in Phase 0/feature 001/002 foundation work. Live smoke execution remains required before release `1.0.0` for each in-scope trade/exit/risk/screenshot feature.
