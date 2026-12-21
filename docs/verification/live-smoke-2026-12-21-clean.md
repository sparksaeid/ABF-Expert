# Live smoke session 2026-12-21 - clean isolated sequence (FR-TST-003 / FR-PRC-019)

- Status: **clean isolated live sequence observed and recorded; independent/final release sign-off and release-commit CI pending; no `v1.0.0` tag yet**
- Authorization: owner blanket authorization 2026-12-19 (`docs/verification/owner-authorization-2026-12-19.md`) plus owner explicit chat authorization on 2026-12-21 to disable/remove/isolate the reference expert and reload agents as needed for the smoke. Owner also approved changing FR-011/magic if desired; engineering retained FR-011 magic `990011` to preserve parity and used full reference-expert isolation instead.
- Allowlist: `XAUUSD_l` M1, `0.01-0.04` lots, own magic `990011` only, one market position at a time, no pending orders, never touch foreign/magic-0 positions or objects.
- Earlier same-day records: `docs/verification/live-smoke-retry-2026-12-21.md` (morning preflight blocked, no order) and `docs/verification/live-smoke-2026-12-21.md` (temporary-checkbox attempt: BUY due FR-014 DIR boot bug, paused by reference Alerts). This record supersedes them for clean live-smoke evidence.
- Sanitized: no account, balance, ticket, raw screenshot filename or machine-path data.

## Isolation and preconditions

- Reference licensed expert was temporarily detached from its `XAUUSD_l` M1 chart via the terminal UI; no reference files/settings were altered. Clone old instance was detached so the rebuilt `ABFExpert.ex5` (DIR fix, compile 0/0) could be loaded via Navigator. Reference expert was reattached and loaded successfully after cleanup.
- Before the clean sequence: terminal connected, market open, live MT5 API reported **0 positions / 0 orders**; no external/reference activity or alerts were present.
- Clone panel baseline: LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT off, setup empty, DIR displayed `SELL`, footer Magic `990011`.
- Journal baseline: **48 PNG** (51 total files including local csv/txt).
- Note: an earlier same-day isolated attempt (~09:58-09:59) opened SELL 0.04 at `3657.15` (SL `3658.19`/TP `3647.19`); an accidental second SET click was rejected by the broker (`10019`, No money; Alert dismissed), 25% closed `0.01` at `3657.04`, and the broker SL closed the remaining `0.03` at `3658.19`. It produced 3 journal PNGs and ended flat; it was superseded by the clean sequence below.

## Clean sequence observations (live MT5 API + broker/terminal logs)

1. **Preparation and arm:** set LOT `0.04`, SL `100`, TP `1000`, SCREENSHOT ON; capture-object check confirmed values, setup empty, and after clicking MARKET the setup label read **`MARKET SELL`** (DIR boot fix verified live).
2. **Market entry:** SET sent `market sell 0.04 XAUUSD_l sl: 3658.40 tp: 3647.40`; broker accepted and filled `sell 0.04` at `3657.39`. Live API position: **SELL, volume 0.04, magic 990011, SL 3658.40, TP 3647.40**; orders 0. Clone logged `ENTRY_SELL` screenshot creation.
3. **25% partial close:** CLOSE25 -> live API volume `0.04 -> 0.03`, same SL/TP/magic; terminal deal `buy 0.01 XAUUSD_l` closing part at `3657.82`; clone journal `ABF Expert: closed 25% on 1 position(s).`
4. **75% partial close:** CLOSE75 -> live API volume `0.03 -> 0.01`, same SL/TP/magic; terminal deal `buy 0.02 XAUUSD_l` closing part at `3657.85`; clone journal `ABF Expert: closed 75% on 1 position(s).`
5. **Below-minimum 25% skip:** CLOSE25 on `0.01` -> live API stayed `0.01` and deal count unchanged (8 before/after); clone journal `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).`
6. **100% partial close:** CLOSE100 -> live API positions **0**, orders **0**; terminal deal `buy 0.01 XAUUSD_l` closing at `3657.85`; clone journal `ABF Expert: closed 100% on 1 position(s).`
7. **Screenshots:** clean sequence created **4 PNGs** in `ABF_Journal` (1 `ENTRY_SELL`, 3 exit/loss-class screenshots; skip produced none). No reference-expert duplicate or Alert occurred during the clean sequence (reference detached).
8. **External activity:** none observed during the isolated clean sequence (no alerts, no foreign orders/positions, no reference attempts).

## Cleanup and restoration

- CLOSE100 left account flat: **0 positions / 0 orders** (live API and terminal logs).
- Clone panel restored: LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT off, setup empty; capture-object dump `other=0` and baseline values confirmed.
- All 7 journal PNGs created during the day's smoke rounds (2 `ENTRY_SELL`, 1 `EXIT_WIN`, 4 `EXIT_LOSS` across aborted+clean attempts) were counted and removed; restored **48 PNG / 51 total files**.
- Reference licensed expert reattached via Navigator on its chart; log `expert ABF_Expert_... loaded successfully`; clone `ABFExpert` remains loaded on the clone chart; no Alerts remain. Active tab returned to clone chart; baseline restored.

## Acceptance mapping and remaining gates

- **FR-TST-003 evidence covered:** open-market fills, broker-side SL/TP placement and SL execution (earlier isolated attempt), 25/75/100 partial deals with exact journal templates, below-minimum skip without a deal, journal screenshot creation, before/after cleanup counts, and Strategy Tester R-09 limitation recorded in `live-smoke-protocol.md`.
- **Owner-present condition:** owner explicitly confirmed on 2026-12-21 that physical owner presence at the terminal was waived for this operator-run clean isolated smoke; explicit chat authorization and coordination were accepted as sufficient for FR-TST-003. Recorded in `docs/open-questions.md` (Q-010) and `specs/state.json`.
- **Dedicated SL execution record:** earlier isolated attempt with broker SL execution recorded separately in `docs/verification/live-smoke-2026-12-21-attempt-sl.md`.
- **Not claimed:** this is not parity proof or release/tag approval; pending-order/CANCEL and RISK FREE/trailing/auto-close live scenarios remain as recorded gaps and are required before release per owner decision 2026-12-21.
- **Still required before `v1.0.0`:** independent non-implementer final verification/sign-off on the updated candidate (including DIR fix and this smoke record) and green CI on the final release commit; `specs/state.json`, `BOARD.md`, `README.md`, `CHANGELOG.md`, `VERSION` and tag must agree only after qualification.
