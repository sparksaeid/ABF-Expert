# Spec 008 — Drawdown overlay and risk protection controls

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §8, Appendix B, Appendix B.2; R-01/R-05/R-07/R-32/C001/C100/C108/C174–C183/C230
- **Requirements (6):** FR-029, FR-030, FR-031, FR-032, FR-033, FR-034
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the draggable bottom-right DD overlay, daily/total DD formulas, PROFIT LIMIT latch, RISK GUARD, AUTO-CLOSE DD locks and entry blocking, plus the observed persisted-but-non-enforcing Daily/Max limit edits.

## Scope
- DD overlay geometry/text/sign/color and formulas using Equity/InitBal/DayBal; DAYBAL rollover assumption; DDH overlay drag.
- PROFIT LIMIT, RISK GUARD, AUTO-CLOSE DD exact triggers/logs/locks/release; entry blocking while locked; Daily/Max DD edits persisted with no enforcement at tested exceeded values.

## Requirements
### **FR-029** DD display
Daily DD % and Total DD % MUST be computed and displayed continuously, sign and color following profit/loss. Observed formulas:
```text
TotalDD% = 100 * (Equity - InitBal) / InitBal
DailyDD% = 100 * (Equity - DayBal) / DayBal
```
`InitBal` is the displayed/account-scoped initial balance; `DayBal` is the account `DAYBAL` stored with `DAYKEY`. C001, C100 (with two open external positions, distinguishing equity from balance) and C108 fit these formulas. The exact roll-over instant of `DAYBAL` (server midnight vs first expert tick) is ASSUMED to be the first expert evaluation after the server date changes.
- **Acceptance:** C001, C100 and C108 DD values match the formulas within 0.01%; sign/color follows sign; C100 contains open positions and proves equity is the base.
- **Source:** 001-C001, 002-C100/C108, runtime evidence R-05/R-07. **Status:** proven formula / ASSUMED roll-over instant.
- **Live sync (2026-12-23, owner Q-016/ADR-0005):** clone MUST recompute/redraw DD on ticks and every 1-second timer (`RtRefreshDdState` + `RtTradeUiSync`, server clock via `TimeTradeServer` fallback `TimeCurrent`) so values stay live without ticks and roll over on server day change; when `InpMagic != 990011` the clone initbal key missing or still equal to the auto-seeded day balance seeds/adopts the documented reference `ABF_ACC_<account>_990011_initbal` read-only so Total DD matches the reference expert while the reference key/state and clone `DAILY` formula remain untouched; explicit owner initbal overrides and absent reference key fall back to clone/account balance; `PPUI_EDIT_INITBAL` displays the adopted value.
- **Acceptance (live sync):** clone/ref Daily and Total DD values update live on account equity changes and match within 0.01%; stale/mismatched initbal is migrated read-only once; panel initial balance text reflects it; reference untouched; live evidence recorded.

### **FR-030** PROFIT LIMIT
Toggle + % edit; input `InpDailyProfitLimit=3.0`, captured panel 0.5. Tooltip: "Allowed daily PROFIT (%). When reached: everything is closed and no new trade can be opened until the next day." LOCKED state is captured (`PPUI_BTN_PLIMIT` text `LOCKED`, state=1, C108). Live behavior is observed with exact templates:
`ABF Expert: daily profit <profit>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.`
`Alert: ABF Expert: daily profit limit reached (<profit>%) - all trades closed, no new trades today.`
`ABF Expert: the order was NOT placed - the daily profit limit (PROFIT LIMIT <pct>%) has been reached - new trades are blocked until the next trading day.`
`ABF Expert: daily profit is below the <pct>% limit - profit lock released.`
- **Acceptance:** C108 LOCKED; live close/alert/block/release sequences match the templates; no new entries while locked.
- **Source:** 001-C001, 002-C108, local Experts log 2026-12-09/11/14, runtime evidence R-01. **Status:** proven.

### **FR-031** RISK GUARD
Toggle (captured inactive, background 4471351), input `InpMaxLossPct=3.0`. Tooltip: "Risk Guard: when the TOTAL floating loss of the open trades (or a single trade) reaches this % of the balance, the trades are closed". Live trigger is observed with exact log:
`ABF Expert: risk guard closed ALL trades - total floating loss <loss>% of balance (limit <pct>%).`
- **Acceptance:** inactive default; live trigger closes all owned trades and logs the exact template (three observed firings).
- **Source:** 001-C001, preset, runtime evidence R-01. **Status:** proven.

### **FR-032** AUTO-CLOSE DD
`InpAutoCloseDailyPct=4.8`, panel edit `PPUI_EDIT_AUTOCLOSE`. Tooltip: "Allowed daily loss (%). When reached: everything is closed and no new trade can be opened until the next day." Live trigger is observed with exact templates:
`ABF Expert: daily loss <loss>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.`
`Alert: ABF Expert: daily loss limit reached (<loss>%) - all trades closed, no new trades today.`
`ABF Expert: daily loss <loss>% is below the <pct>% limit - DD lock released.`
- **Acceptance:** live trigger/lock/release sequence matches templates; all owned trades close.
- **Source:** 001-C001, preset, runtime evidence R-01. **Status:** proven.

### **FR-033** Entry blocking while locked
While locked by FR-030/FR-032, entry paths (SET, scalp drag) MUST refuse. The LOCKED state is captured (C108) and live blocked attempts are observed:
`ABF Expert: the order was NOT placed - the daily profit limit (PROFIT LIMIT <pct>%) has been reached - new trades are blocked until the next trading day.`
`ABF Expert: the order was NOT placed - the daily loss limit (AUTO-CLOSE DD <pct>%) has been reached - new trades are blocked until the next trading day.`
- **Acceptance:** LOCKED state plus live block messages; no order is sent.
- **Source:** 002-C108, runtime evidence R-01. **Status:** proven.

### **FR-034** Daily / Max DD limits
Edits `PPUI_EDIT_DD_DAILY` (captured 5.0) and `PPUI_EDIT_DD_MAX` (captured 12.0) with labels "Daily limit %:" / "Max %:"; inputs `InpDailyDDLimit=5.0`, `InpMaxDDLimit=12.0`. Both values are editable raw text and persist per symbol+magic in global state (`ddd`/`ddm`); they survive preset reload until edited (R-05/R-32). Observed effect on entry/close/display: **none** at tested exceeded values. With default Max12 and displayed Total DD ?18.07% (and open owned positions persisting for minutes), no lock, Alert, journal message or chart-color change occurred and new pending orders were accepted. Editing Daily to0.1 with Daily DD ?0.36% and Max to0.1 with Total DD ?18.26% likewise produced no block/close/alert; C178 pending order was accepted; fields restored to5.0/12.0 C183. The earlier assumed entry-blocking/close semantics are contradicted and removed; clone must implement the two persisted controls without enforcing entry-block or auto-close from them.
- **Acceptance:** fields/defaults present and editable; persisted values survive re-attach; no entry-block, close or alert at displayed Daily DD below Daily limit or Total DD below Max limit in the observed reference.
- **Source:** 001-C001, preset, live raw captures C174?C183/C159/C230, runtime evidence R-05/R-32. **Status:** proven observed behavior (no-enforcement); no blocking claim.

## Acceptance scenarios
1. Given account equity balances, when DD overlay updates, then Daily/Total DD percentages and sign/colors match formulas within 0.01% and overlay stays draggable.
2. Given profit/daily-loss thresholds reached, when limit triggers, then all owned trades close, exact templates emit, LOCKED state shows and subsequent entries are refused with exact messages until reset.
3. Given Total DD exceeds Max or Daily DD exceeds Daily limit in observed tests, when no other lock exists, then no lock/Alert/close/entry-block occurs and edited values persist per symbol+magic.

## Success criteria
- C001/C100/C108 overlay/formulas and live R-01/R-32 sequences match; no invented enforcement on FR-034 controls.

## Out of scope
- Trailing/auto-close exit ladder (007) and per-trade stop math (005/007).
- Assuming Daily/Max DD blocking/auto-close (explicitly contradicted by evidence).

## Assumptions, residuals and verification notes
- DAYBAL roll-over instant is ASSUMED first expert evaluation after server date change (SRS FR-029); exact formula proven.
- PROFIT LIMIT latches LOCKED for the day once triggered and re-alerts on threshold re-crossings; RISK GUARD closes all owned trades on total floating loss % of balance.
- FR-034 Daily/Max controls have no observed enforcement; clone implements persisted controls only.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
