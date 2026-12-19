# Live smoke session 2026-12-18 (FR-TST-003 / FR-PRC-019) - PARTIAL, PAUSED

- Status: **partial; paused by FR-PRC-019 external-activity rule; not release evidence**
- Owner authorization: 2026-12-18 chat instruction `live smoke = بله` with owner absent;
  Q-007 = live, Q-008 = live; verifier = owner (with agent preparation if absent).
- Operator allowlist used: symbol `XAUUSD_l`, chart M1, max lot `0.04`, own magic `990011`
  only, one market position at a time, no pending-order tests, never touch foreign/magic-0
  objects. Capture-only tooling kept outside Git.
- Raw logs/captures and account/ticket identifiers stay outside Git and are redacted here.

## Before

- `positions_total=0`, `orders_total=0`, `own_positions=0`, `own_orders=0`, trade allowed.
- Panel baseline: LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT OFF, setup empty.
- Prepared via UI (foreground verified per batch): LOT `0.04`, SL `100`, TP `1000`,
  DIR aligned to SELL, SCREENSHOT ON; verified in object dump `SMOKE-PREP`.

## Actions and observations

1. **Market entry:** clicked MARKET then SET (first SET click had no effect; second confirmed).
   Terminal log: `market sell 0.04 XAUUSD_l sl: 3655.68 tp: 3644.68`, accepted and filled
   sell `0.04` at `3654.26`. Object dump `SMOKE-OPEN2` with capture EA own-magic fields:
   `own_positions=1`, `own_orders=0`, `own_volume=0.04`, `own_sl=3655.68`, `own_tp=3644.68`,
   comment pattern `ABF-Market#<last4 redacted>`. Broker-side SL/TP accepted.
2. **Screenshot creation:** clone EA logged ENTRY_SELL screenshot saved in `ABF_Journal`;
   reference expert also saved its own screenshot for the account deal. 2 ENTRY_SELL files.
3. **Partial close 25%:** clicked `25%` (`PPUI_BTN_CLOSE25`). Clone log:
   `ABF Expert: closed 25% on 1 position(s).` Terminal log deal: buy `0.01` at `3654.05`
   closing part of the `0.04` position; remaining volume `0.03`.
4. **External interference (stop condition):** immediately after the partial close, the
   reference licensed expert on the shared account logged
   `ABF Expert: daily profit 2.63% reached the 0.50% limit - all trades closed, new trades
   blocked until the next day.` and raised an Alert; it closed the remaining `0.03` (deal buy
   `0.03` at `3654.01`). This is external activity on a shared account; automation paused per
   FR-PRC-019. No foreign objects/orders were modified; the Alert was dismissed.
5. **Screenshots from exit deals:** 4 EXIT_WIN files were created (clone and reference EAs);
   clone logged its exit screenshot paths. All 6 new journal files from this session were
   counted, then removed to restore the pre-session journal file count (48 files).
6. **Cleanup verification (`SMOKE-CLEAN`):** `positions_total=0`, `orders_total=0`,
   `own_positions=0`, `own_orders=0`, `own_volume=0.00`; setup objects empty; panel restored
   to LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT OFF; no pending orders; terminal closed.

## What this session proves (bounded)

- Clone market sell placement/fill with own magic and broker-side SL/TP works live.
- Clone partial-close 25% executed a 0.01 partial close and logged the captured template.
- Clone entry/exit screenshot creation works; cleanup returned own/account positions and
  orders to zero and panel state to baseline.

## Not completed / release impact

- Partial 75%, 100%, below-minimum skip case, and independent verification of screenshot
  naming were not completed because external reference-expert activity closed the position
  and blocked new trades for the day. FR-TST-003 remains **not fully satisfied**.
- A clean retry requires owner coordination (reference expert disabled/isolated account or
  fresh session next day) before qualified release evidence can be recorded. Exact remaining
  sequence and safety preconditions are in `docs/verification/live-smoke-retry-plan.md` (plan
  only, not executed).
- No release tag; owner/independent verifier sign-off and contact-sheet review remain pending.
