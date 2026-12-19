# Live smoke retry plan - not executed

- Status: **plan only; not evidence; FR-TST-003 remains incomplete; no `v1.0.0` tag**
- Purpose: finish the partial 2026-12-18 live smoke (`live-smoke-2026-12-18.md`) in a clean
  next session after owner coordination removes shared-account reference-expert interference.
- This plan does not by itself satisfy the FR-PRC-019 live-smoke record: owner blanket authorization 2026-12-19 is recorded in `docs/verification/owner-authorization-2026-12-19.md`
  and `specs/state.json`; record the actual session timestamp/session id and preflight counts
  for each retry. Never skip the allowlist/stop conditions.

## Preconditions (owner/operator must confirm before any click)

- Market open; terminal/chart ready on `XAUUSD_l` M1; foreground window/process verified.
- Reference licensed expert on the shared account is disabled/isolated or otherwise guaranteed
  not to trade/close positions during the smoke (either owner changes that outside this plan or
  provides an isolated account/terminal). Do not modify reference-expert objects or magic-0 data.
- Allowlist: symbol `XAUUSD_l`, M1, max lot `0.04`, own magic `990011` only, one position at a
  time, no pending orders, no foreign/magic-0 interaction. Original default panel: LOT `0.01`,
  SL `100`, TP `1000`, SCREENSHOT OFF, setup empty.
- Snapshot before: `positions_total=0`, `orders_total=0`, `own_positions=0`, `own_orders=0`;
  trade allowed; journal screenshot file count recorded (count pre-existing files, never copy or
  quote raw ticket-bearing names into tracked evidence).
- If any external/foreign position, order, alert or reference-expert action appears at any
  point, **pause automation** and report; cleanup may only touch own magic `990011`.

## Execution sequence (after fresh authorization)

1. **Prepare** via clone panel: set LOT `0.04`, SL `100`, TP `1000`, click DIR to SELL (read back
   state), toggle SCREENSHOT ON; verify panel object dump: LOT `0.04`, SCREENSHOT active, setup
   empty. Verify foreground before each click batch and read back each effect.
2. **Open market sell:** click MARKET then SET; verify broker position exists with magic `990011`,
   volume `0.04`, SELL, broker-side SL/TP accepted (prices recorded sanitized), `own_orders=0`.
   Record terminal fill line with ids redacted; expect clone entry SELL screenshot and log line.
3. **Partial 25%:** click 25%; expect floor step `0.04*25% -> 0.01` closed, remaining `0.03`
   same SL/TP; expect journal line `ABF Expert: closed 25% on 1 position(s).`; verify via broker
   position dump and terminal deal line (ids redacted).
4. **Partial 75%:** click 75%; expect floor step `0.03*75% -> 0.02` closed, remaining `0.01`;
   expect journal line `ABF Expert: closed 75% on 1 position(s).`; verify volume/SL/TP.
5. **Below-minimum 25% skip:** click 25% on `0.01`; target `0.0025 -> 0.00 < min 0.01`, so
   no order is sent and position stays `0.01`; expect no `closed 25%` line and the skip log:
   `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).`
   Verify position unchanged and no new deal.
6. **Partial 100%:** click 100%; expect remaining `0.01` closed, `own_positions=0`,
   `own_orders=0`; expect `ABF Expert: closed 100% on 1 position(s).` (or exact observed clone
   line recorded, never fabricated) and exit WIN screenshot(s).
7. **Restore panel and clean up:** setup objects empty; restore LOT `0.01`, SL `100`, TP `1000`,
   SCREENSHOT OFF; verify `positions_total=0`, `orders_total=0`, own counts zero. Count new
   `ABF_Journal` PNG files, record sanitized counts/sizes/pattern classes, then remove only the
   new session files to restore the pre-session screenshot count. Never commit raw screenshots or
   raw filenames containing ids.
8. **Evidence report:** append a sanitized session record with authorization timestamp/id,
   allowlist, before/after counts, fill/partial/skip log templates (ticket/account digits redacted),
   screenshot pattern counts, cleanup verification and any blockers. Mark FR-TST-003 complete
   only if every acceptance item is observed; otherwise keep partial and disclose.

## Stop conditions

- Reference expert or any foreign/external order/position/activity appears.
- Terminal foreground/process check fails or unexpected dialog appears.
- Broker rejects/requotes unexpectedly or own-magic counts become inconsistent with expected.
- Market closes or owner authorization scope is ambiguous: no order on ambiguity.

## Expected sanitized result table (to fill only when actually executed)

| Step | Expected volume | Expected log/evidence | Result |
|---|---|---|---|
| Open 0.04 SELL | 0.04 | fill + broker SL/TP + entry screenshot | pending |
| Partial 25% | 0.03 | `closed 25% on 1 position(s)` + deal 0.01 | pending (partial 0.01 observed 2026-12-18 before external close) |
| Partial 75% | 0.01 | `closed 75% on 1 position(s)` + deal 0.02 | pending |
| Partial 25% on 0.01 | 0.01 | skip log, no deal | pending |
| Partial 100% | 0.00 | close line/exit screenshot; 0/0 counts | pending |
| Cleanup | 0.00 | panel restored, new screenshots counted/removed | pending (2026-12-18 cleanup 0/0) |

## Non-claims

- This plan is not parity evidence and does not satisfy FR-TST-003 or FR-PRC-019 by itself.
- Independent/owner verifier sign-off and contact-sheet visual review remain separate open gates.
- If the reference expert cannot be isolated, do not run this smoke on the shared account; keep
  the gate open and report the blocker to the owner.
