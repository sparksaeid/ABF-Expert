# Live smoke attempt 2026-12-21 ~09:58-09:59 - isolated SL execution record (FR-TST-003)

- Status: **dedicated sanitized record of the earlier isolated attempt; broker SL execution observed; superseded for full sequence by `docs/verification/live-smoke-2026-12-21-clean.md`**
- Context: reference licensed expert was temporarily detached earlier that day; rebuilt `ABFExpert.ex5` (FR-014 DIR fix, compile 0/0) was loaded on the clone chart. Account flat before attempt; no reference activity/Alerts.
- Allowlist: `XAUUSD_l` M1, 0.04 lots (within 0.01-0.04), own magic `990011` only, no pending orders, never touch foreign/magic-0.

## Sequence observed (terminal/broker and clone logs)

1. Prepared SELL setup: LOT `0.04`, SL `100`, TP `1000`, DIR state verified `MARKET SELL`; SET accepted `market sell 0.04 XAUUSD_l sl: 3658.19 tp: 3647.19` and filled `sell 0.04 at 3657.15` (terminal log); position appeared with broker SL/TP accepted.
2. An accidental second SET click attempted a duplicate `market sell 0.04` and was rejected by the broker with code `10019` (No money); clone emitted the rejection Alert/journal; Alert was dismissed and no duplicate position/order remained.
3. CLOSE25: terminal deal `buy 0.01 XAUUSD_l` closing part at `3657.04`; clone journal `ABF Expert: closed 25% on 1 position(s).`; clone saved an `EXIT_WIN` screenshot.
4. Broker stop-loss: terminal deal `buy 0.03 XAUUSD_l at 3658.19` hit the accepted SL, closing the remaining 0.03; clone saved an `EXIT_LOSS` screenshot; account flat.
5. No reference-expert actions or foreign activity occurred; attempt generated 3 journal PNGs (1 ENTRY_SELL, 1 EXIT_WIN, 1 EXIT_LOSS) counted and later removed with the day's total 7 session PNGs, restoring 48 PNG/51 files.

## Non-claims

- This attempt does not by itself satisfy the full clean sequence (partial-close sequence was interrupted by broker SL and an operator duplicate click); it is retained as dedicated evidence that broker-side SL placement and execution work live, and that rejection handling (`10019`) emits an Alert/journal with no duplicate position.
- Clean full sequence evidence: `docs/verification/live-smoke-2026-12-21-clean.md`.
