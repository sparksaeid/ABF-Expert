# Runtime evidence used to close OPEN items (2026-12-14)

Read-only evidence harvested from the local MT5 runtime that carried the reference expert. No order was placed, modified or closed during this pass. Account identifiers, balances, order/deal tickets and local machine paths are intentionally omitted or replaced with placeholders. The raw files stay outside Git.

## Sources

| ID | Source | What it proves |
|---|---|---|
| R-01 | Local MT5 Experts logs, 2026-12-09/10/11/12/14 (`MQL5\logs`) | Exact expert messages/timestamps, high-risk dialog text, trigger/block messages, screenshot-save messages |
| R-02 | Local MT5 terminal logs, 2026-12-09/10/11/12/14 (`logs`) | Order send/modify/close records, validation failures, tick-level references for trail/auto-close checks |
| R-03 | MT5 account history read-only query (2026-12-08…14) | Order comments, order types/prices/SL/TP, suffix family, exit-deal comments |
| R-04 | `MQL5\Files\ABF_Journal` (2026-12-14) | Original screenshot filenames, save timestamps, partial/full-exit screenshot pairs |
| R-05 | `ABF_Journal\reference_state.csv` (2026-12-10) | 195 reference global variables: persistence key shapes and stored state names |
| R-06 | `Terminal\Common\Files\ABF_news_cache.bin` + C127 dump | FF calendar JSON field mapping and impact filtering count |
| R-07 | `ABF_Journal\daybal.txt` + C001/C100/C108 object dumps + equity reconstruction from history | Drawdown formula checks |

## R-03 — order comment patterns (closes OPEN-003)

Entry orders created by the reference carry comments of the form:

- market entry: `ABF-Market#<suffix>`
- pending buy entry: `ABF-PendBuy#<suffix>`
- scalp-drag entry: `ABF-Quick#<suffix>`

Observed suffix was constant and equal to the last four digits of the trading account. Only one account was available, so the general suffix rule is **proven on this account / ASSUMED to generalise**. EA-created close orders had an empty comment; the broker added close-deal comments such as `[sl <price>]` / `[tp <price>]`; no `ABF-*` exit-order comment was observed. Pending-sell (`ABF-PendSell#`) was not exercised; its template is inherited from the pending-buy family and remains unverified by direct capture.

## R-01 — high-risk dialog (closes OPEN-029)

The Experts log records the modal text in four lines:

```text
This order risks <risk%> of your balance ($ <riskUSD>) if SL is hit.
That is above your <warningThreshold%> warning threshold.
(blank)
Open it anyway?
```

The dialog is shown before SET when the computed risk is at/above `InpRiskWarnPct` (observed threshold 2.00%). Proceeding requires Yes. In at least one dialog sequence no order/deal followed (dialog dismissed), confirming an abort path that sends no order. Alert/journal text is not emitted by the dialog itself.

## R-01/R-02 — order-failure and lock messages (closes OPEN-005)

Exact observed templates:

```text
ABF Expert: the order was NOT placed - the broker answered: invalid stops (code 10016) - the entry / SL / TP is too close to the market price. This broker needs at least <n> points.
ABF Expert: the order was NOT placed - the broker answered: no connection (code 10031)
ABF Expert: the order was NOT placed - the broker answered: market closed (code 10018) - the market is closed for this symbol.
ABF Expert: the order was NOT placed - no order type is selected - press P.BUY, P.SELL or MARKET first, place the lines, then press SET.
ABF Expert: the order was NOT placed - the SL / TP lines are not on the chart - press the mode button (P.BUY / P.SELL / MARKET) again.
ABF Expert: the order was NOT placed - the daily profit limit (PROFIT LIMIT <pct>%) has been reached - new trades are blocked until the next trading day.
ABF Expert: the order was NOT placed - the daily loss limit (AUTO-CLOSE DD <pct>%) has been reached - new trades are blocked until the next trading day.
```

Each failure also produced a matching `Alert:` line, except where explicitly noted otherwise. This closes the invalid-stop path for `OPEN-005`; unknown future retcodes still use the same verbatim broker-text fallback.

## R-01/R-02 — live risk triggers (closes OPEN-009/OPEN-010)

Exact observed templates:

```text
ABF Expert: risk guard closed ALL trades - total floating loss <loss>% of balance (limit <pct>%).
ABF Expert: daily loss <loss>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.
Alert: ABF Expert: daily loss limit reached (<loss>%) - all trades closed, no new trades today.
ABF Expert: daily loss <loss>% is below the <pct>% limit - DD lock released.
ABF Expert: daily profit <profit>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.
Alert: ABF Expert: daily profit limit reached (<profit>%) - all trades closed, no new trades today.
ABF Expert: daily profit is below the <pct>% limit - profit lock released.
```

The PROFIT LIMIT button reaches `LOCKED` and blocks new entries; AUTO-CLOSE DD blocks entries with the daily-loss message above; RISK GUARD closes all owned trades; the respective locks release when the metric falls back below the limit. The Daily-limit/Max-limit edits (FR-034) still have no observed entry-blocking trigger, so `OPEN-010` is now narrowed to those two fields.

## R-05 — persistence keying and state (closes OPEN-023/OPEN-028)

The reference state dump exposes 195 global variables. Per-symbol state keys are shaped:

```text
ABF_<symbol>_<account>_<state>
```

Examples of stored state suffixes: `panelvis`, `panelx`, `panely`, `objsnap`, `objhidden`, `sect0..sect3`, `sizemode`, `size_lot`, `size_pct`, `size_usd`, `sl`, `tp`, `qr`, `trailon`, `trail`, `ptrailon`, `ptrail`, `autoclose`, `apon`, `acpct`, `appct`, `plon`, `plpct`, `riskguard`, `riskpct`, `ddd`, `ddm`, `ddlock`, and one flag per chart tool/timeframe. Account-scoped keys are:

```text
ABF_<account>_DAYBAL, ABF_<account>_DAYKEY
ABF_ACC_<account>_<magic>_initbal
```

plus shared `ABF_PANELSCALE`, `ABF_SESSFIRE_*` and `ABF_WELCOME_TS`. No chart id appears in the per-symbol key. This replaces the earlier `chart+symbol+magic` assumption.

C098 after a terminal restart has `ABF_OBJ_BTN` inactive (visible) and 691 tool objects present; C099 captures the manually hidden state; C100 restores visible. OBJECTS visibility is therefore session-only and resets visible on restart, matching the handoff note; the C099 wording was a manual hidden-state capture, not restart persistence.

## R-07 — drawdown formula (closes OPEN-009)

Three snapshots (C001, C100 with two open external positions, C108) fit:

```text
TotalDD%   = 100 * (Equity - InitBal) / InitBal
DailyDD%   = 100 * (Equity - DayBal) / DayBal
```

where `InitBal` is `ABF_ACC_<account>_<magic>_initbal` / the displayed initial-balance field, and `DayBal` is `ABF_<account>_DAYBAL` keyed by `ABF_<account>_DAYKEY`. C100 (two open positions) distinguishes equity from balance: the DD text follows equity while the account balance differs. Sign/color follows the sign of the percentage. The exact instant at which `DAYBAL` rolls over (server midnight vs first expert tick of the new day) is not separately instrumented; it is recorded as **ASSUMED first expert evaluation after the server date changes**.

## R-01/R-02 — trailing and auto-close formulas (narrows OPEN-007/OPEN-008)

- TRAIL STOP distance was 150 points. On a SELL position, SL updates while price moves favourably, e.g. at one update the SL was 1.50 above the contemporaneous bid; at the final update the SL was 1.55 above bid (rounding/point grid). Updates occur on new favourable prices, not on a fixed timer; a modification is skipped when it would not improve the stop.
- PROFIT TRAIL was OFF in all observed trailing runs; its activation/gating rule remains `OPEN-007`.
- AUTO CLOSE level 1: for a BUY with entry 3806.99, initial SL 3804.99, TP 3816.99 and spread 0.42, the auto-close stop was moved to 3807.41 = entry + spread; subsequent R levels were 3809.83 and 3812.25, i.e. `BE + n * (BE - initialSL)`. At 1R, 50% of 0.02 lots (0.01) was closed. For a SELL with entry 3690.87, initial SL 3693.55, spread 0.42, the derived 1R is 3687.35; the 45% partial (0.01 of 0.04) fired at bid 3687.03 and the remainder was trailed. Levels ≥2 partial-close behavior was not observed: `OPEN-008` remains.

## R-01/R-04 — screenshot journal (closes OPEN-031)

Original files in the journal folder follow:

```text
<Symbol>_<TF>_<YYYYMMDD_HHMMSS>_<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>.png
```

Observed pairs include ENTRY/EXIT_LOSS at 07:35:02/07:35:19, ENTRY/EXIT at 14:49:13/14:49:22 (50% partial) and EXIT_LOSS again at 14:50:48 (remaining 100%), and ENTRY_BY/EXIT_WIN at 16:19:22/16:23:16. The exact log line is:

```text
ABF Expert screenshot saved: <ABF_Journal>\<file>.png
```

This closes the original filename pattern, saved-log line, and partial-exit screenshot timing.

## R-01 — exact Phase-D journal templates (closes most of OPEN-030)

Observed verbatim templates:

```text
ABF Expert: closed <n>% on 1 position(s).
ABF Expert: closed <n> position(s) in profit, <m> left open.
ABF Expert: closed <n> position(s) in loss, <m> left open.
ABF Expert: <n> position(s) set risk-free (SL moved to spread-safe breakeven).
ABF Expert: <n> position(s) skipped - too close to market/broker stop level, or not owned by this EA.
ABF Expert auto close: <pct>% x <n> level(s) -> <vol> lots closed (ticket <ticket>)
ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even|1R|2R)
ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.
ABF Expert: <n> pending order(s) cancelled by the CANCEL button / its keyboard shortcut.
```

The 25%/75% partial buttons and their below-minimum logging were not exercised; `OPEN-030` is narrowed to those buttons.

## R-06 — FF News filtering (narrows OPEN-021)

The cached calendar JSON had 103 events: **23 High**, **4 Medium**, **75 Low**, **1 Holiday**. C127 plotted exactly 23 `PP_NEWS_T_*` texts and 13 unique-time `PP_NEWS_L_*` lines; the plotted titles match the 23 High events. With `InpNewsIncludeMedium=false`, Medium/Low/Holiday events are filtered out. Field mapping is `title/country/date/impact/forecast/previous`. Failure retry is ≈301 s (23 consecutive log intervals); no separate Alert line was observed. Success-refetch cadence and failure-Alert emission remain unproven: `OPEN-021` is narrowed to those two points.

## R-02/R-03 — R:R label formula (narrows OPEN-004)

For a BUY setup, the live label satisfies `RR = (TP - P) / (P - SL)`; for C134 and C135 the same live price P ≈ 3732.03 reproduces labels 7.73 and 3.61 exactly. For MARKET SELL C139, `RR = (P - TP) / (SL - P)` with P ≈ 3730.96 reproduces 4.31. The label uses the live market price, not the entry line, and no extra spread/cost term is needed. `PP_RRLOCK`/`PP_RR_1..5` button behavior was not exercised, so `OPEN-004` is narrowed to those controls.

## R-02 — scalp order observations (narrows OPEN-006)

C162 produced two resting **buy-limit** orders with the `ABF-Quick#<suffix>` comment. Observed order data: entry 3688.56 / SL 3686.62 / TP 3693.70 and entry 3693.53 / SL 3691.27 / TP 3699.31. The two TP distances are each `2 * risk + 1.26` (spread at that time was 0.42, so the +1.26 term is not the contemporaneous spread); the exact snap/min-pixel contribution remains undetermined. The chart dumps show the two pending tickets' SL/TP labels and 1R grid objects. `OPEN-006` is narrowed to pixel snap/min-distance and resting-line modification.

## R-07 — session time conversion (narrows OPEN-019)

C104 bands (server time) versus preset hour inputs:

- Tokyo 09:00–18:00 → 02:00–11:00 server (JST local, server = JST − 7 h)
- London 08:00–17:00 → 10:00–19:00 server (GMT local, server = GMT + 2 h)
- New York 08:00–17:00 → 15:00–00:00 server (EST local, server = EST + 7 h)

The server offset is UTC+2 in the observed winter session; `InpSessionLocalDST` controls the London/NY DST adjustment. C119 changing TokyoOpen 9→7 shifted the band exactly 2 h. Countdown text was not present in the object dumps, so `OPEN-019` is narrowed to countdown rendering/text.

## R-08 — sizing panel observation (closes OPEN-001)

A read-only panel observation at the live terminal, with SL=100 points:

- `% RISK` mode, value 0.50: P.BUY setup displayed `0.04 lots`; the SL label displayed `-$4.00` (floored lot, not the unrounded 0.0448).
- `$ RISK` mode, value 10.00: P.BUY setup displayed `0.10 lots`; the SL label displayed `-$10.00` and TP `+$100.00` at 1000 points.
- `LOT` mode is direct: 0.01 displayed 0.01.

Derived formulas:

```text
%RISK lots = floor_to_step( (riskPct/100) * accountEquity / (SL_points * valuePerPointPerLot) )
$RISK lots = floor_to_step( riskUSD / (SL_points * valuePerPointPerLot) )
```

The panel setup text uses the floored lot size for the displayed dollar risk. No order was sent during this observation; the setup was toggled off and the mode restored to LOT. Size step was observed as 0.01 (0.01 → 0.02); validation bounds remain OPEN-002.

### Live-probe note (not used as evidence)

Two 0.04-lot live probes were opened to attempt the 25/75 partial observation. Both closed at their broker SL/TP brackets before the 25% click could be captured; no partial-close message was emitted. The account returned flat after each probe. These probes are **not** accepted as evidence for FR-022 and no further live trading was done.

## R-09 — Strategy Tester verification (closes ASM-025; confirms tester is not a parity oracle)

An isolated portable MT5 instance was created outside the live data folder (copied `terminal64.exe`/`metatester64.exe`, the reference `.ex5` under its `ABF_Expert_96_<account>` name, M1 history for the symbol, live config with `[Experts] AllowLiveTrading=0` and tester-only startup config). The live terminal was not used for testing. Results:

- **Non-visual run** (XAUUSD_l, M1, OHLC ticks, 2025-11-25 to 2025-11-26, synthetic deposit `<synthetic-deposit>` USD, leverage 1:100): the reference loaded, the agent test **passed and finished**, `final balance <synthetic-final-balance>`, 5503 ticks / 1377 bars generated. No trades were placed automatically. (Synthetic tester values redacted 2026-12-21 to match this file's sanitization statement.)
- **Visual run** (same inputs, `Visual=1`): the visualization window opened and the reference panel rendered, but the panel displayed:
  - `NOT AVAILABLE IN STRATEGY TESTER` in place of the license/spread row;
  - a red `LICENSE INACTIVE` banner over the drawdown rows;
  - no chart-tools section below the drawdown rows.
- **Interaction probe in visual tester** (simulation paused/running at slowest slider): clicking `OBJECTS` and `HIDE PANEL` worked (panel hid; `SHOW PANEL` restored it, proving chart click events were delivered to the EA), but clicking `P.BUY` and `25%` produced no setup, no order, and no journal output. The tester test was stopped at 30% and both tester windows were closed cleanly; live account check after the test: 0 positions, 0 orders.

Artifact: `docs/verification/evidence/R-09-tester-panel.png` (cropped panel only; no account identifiers).

Conclusion: Strategy Tester can execute the reference, but its license gate disables the trade/risk controls under test, so it cannot serve as a reference oracle for ASM-007, ASM-008, ASM-010, ASM-030 or similar license-gated behavior. Those residuals require live/controlled evidence or owner-ratified assumptions.

## R-10 — live 25/75 partial-close and below-minimum skip (closes ASM-030)

Controlled live test on the evidence account (real funds, tiny volume, user-authorized). A fresh SELL market setup was armed in `MARKET` mode with `LOT=0.04`, `SL=300`, `TP=1000` and opened via `SET` (observed fill 0.04 lots; SL 305 points above entry, TP 995 points below entry due to line rounding/spread). The `PROFIT LIMIT` toggle was toggled off for the test and restored to its original LOCKED state immediately afterwards (a prior blocked `SET` attempt while LOCKED emitted the exact FR-033 journal/Alert lines and sent no order).

Button sequence on the single 0.04-lot position, with position volumes sampled between clicks:

| Click | Observed remaining volume | Exact journal line |
|---|---|---|
| 25% | 0.04 → 0.03 | `ABF Expert: closed 25% on 1 position(s).` |
| 75% | 0.03 → 0.01 (closed 0.02) | `ABF Expert: closed 75% on 1 position(s).` |
| 25% on 0.01 | 0.01 → 0.01 (nothing sent) | `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).` |
| 100% | 0.01 → flat | `ABF Expert: closed 100% on 1 position(s).` |

Additional observations:
- Broker terminal log confirms the partial deals were 0.01, 0.02 and 0.01 lots; no close request was sent for the sub-minimum 25% click.
- The 75% share is computed on the position's current 0.03 volume (75% = 0.0225 floored to step 0.01 = 0.02), not on the initial 0.04.
- The partial-close sequence cost a small realized spread/PnL loss; the account returned flat (`positions=0`, `orders=0`), setup cleared, `LOT`, SL/TP, direction and the LOCKED profit-limit state restored. No account identifiers, balances or tickets are recorded here.

Artifacts: `docs/verification/evidence/R-10-partial-log.txt`, `docs/verification/evidence/R-10-panel-restored.png`.

## R-11 — live R:R quick buttons and lock toggle (closes ASM-004)

Read-only setup observations on the live terminal (no `SET` clicked; account remained flat). With `LOT=0.01`, `SL=100`, `TP=1000`, `P.BUY` armed a BUY STOP setup (entry 3666.14 / SL 3665.14 / TP 3676.14; initial live `R:R` label 6.75). Then:

- **Quick-RR buttons 1–5** (cluster right of the label): clicking each of the five buttons in turn highlighted that button purple, set the live `R:R` label to exactly `1.00`, `2.00`, `3.00`, `4.00`, `5.00` respectively, and moved TP so the live-price formula held. Observed TP point distances from entry were 184, 326, 468, 610, 752 points for n = 1..5 (uniform 142-point step, SL 100 pt, spread 42 pt).
- **Lock:** clicking `PP_RRLOCK` turned the lock button green and held R:R 2.00 (TP 326 pt). Toggling `P.BUY` off/on recreated the setup with a new entry/SL (3663.91 / 3662.91) while keeping lock green, `R:R 2.00`, and TP 326 pt recomputed for the new setup (3667.17).
- **Quick-RR while locked:** clicking button 4 changed the label to `R:R 4.00`, moved TP to 610 pt (3670.01), kept lock green, and highlighted button 4 purple. Clicking button 5 earlier before locking had similarly moved TP to 752 pt.
- **Unlock:** clicking the green lock turned it gray and showed the tooltip `Click to lock the TP at its current R:R (stays locked for all next trades)`. Toggling `P.BUY` off/on produced a fresh unlocked setup with input defaults: TP 1000 pt (3673.06) and live `R:R 6.75`; no button highlighted.
- The setup was removed by toggling P.BUY off; account check: 0 positions, 0 orders; panel inputs restored to their initial values.

Artifacts: `docs/verification/evidence/R-11-rr-lock.png`, `docs/verification/evidence/R-11-rr-lock-new-setup.png`.

## R-12 — live zoom range correction (corrects ASM-026)

Live panel zoom probe (read-only UI; no orders; account remained flat). Panel origin constant top-left; baseline interior dark-panel bounding box measured from screenshots; each click on the panel's `-` zoom button and `+` restore:

| State | Interior bbox | Interior w×h | Outer reference |
|---|---|---|---|
| Baseline | (218,122)-(527,891) | 310×770 | 312×800 (C001) |
| after `-` #1 | (219,120)-(500,819) | 282×700 | 284×727 (C009) |
| after `-` #2 | (220,118)-(473,747) | 254×630 | 256×654 (C011) |
| after `-` #3 | (221,117)-(445,676) | 225×560 | not in dumps |
| after `-` #4 | (222,115)-(418,604) | 197×490 | not in dumps |
| after `-` #5 | (223,114)-(390,532) | 168×419 | not in dumps |
| after five `+` clicks | (218,122)-(527,891) | 310×770 | baseline restored exactly |

Each further `-` click shrinks every controlled object (text and buttons remain readable and aligned; the screenshot shows the entire panel scaled down). The former default "steps beyond three scales are refused (no-op)" is **disproven**: steps #3–#5 are real zoom-out levels. Exact outer dims/fonts/tooltips at levels ≥4 and the lower bound were not dumped; ASM-026 now records what is known and what remains unverified. Screenshot artifacts are omitted because full-screen captures include account identifiers; the measurements above are from cropped panel-only bitmaps.

## R-13 — live stepper observations (corrects ASM-002 steps)

Read-only panel stepper probes on the live terminal (no setup armed and no order sent; panel restored to `LOT 0.01`, `SL 100`, `TP 1000`, `RR 2.0`; account flat):

- **LOT stepper:** with `LOT=0.01`, clicking `-` left the value at `0.01` (no change, no journal line); earlier `+` clicks produced 0.01 increments (`0.01→0.02→0.03...`, some synthetic clicks double/registered intermittently). So step 0.01 and lower floor 0.01 are observed.
- **RR stepper:** `+` changed `2.0 → 2.5` (step 0.5); `-` restored `2.5 → 2.0`.
- **SL stepper:** `+` changed `100 → 110` (step **10 points**); `-` restored `110 → 100`.
- **TP stepper:** `+` changed `1000 → 1010` (step **10 points**); `-` restored `1010 → 1000`.
- Typed out-of-range bounds were not probed; ASM-002 now records the observed steppers and leaves typed bounds/RR floor unverified.

## R-14 — live hotkey probe (narrows ASM-022)

Read-only panel/keypress probe on the live terminal (no setup armed; no order sent; account remained flat). The footer `KEYS` toggle was clicked ON (button turned green; SOUND remained green and unchanged). With the chart focused:

- plain `D` toggled the DIR button `SELL → BUY` (red → green) without creating any order or position;
- a second plain `D` restored `BUY → SELL` (green → red);
- `Shift+D` left the DIR button unchanged (`BUY` stayed `BUY`);
- clicking `KEYS` again turned its footer button gray (OFF).

This supports unmodified tooltip keys and shows a modifier-prefixed D is not treated as the hotkey. Exact `InpHotkeyMod=3` semantics and auto-repeat rejection remain ASM-022.

## R-15 — live all-tools object prefixes (closes ASM-020)

A read-only live capture on 2026-12-15 toggled every chart tool ON (TLINES + TLH0..3, EMA + EMAH0..3, FIBO + FIBH0..3, POC + POCH0..3, TFC0..3, FVG, IFVG, BOS, CHOCH, OB, RSIDIV, ZONES, CTIMER, NEWS, LEVELS, SESSIONS, ICHI) on the M1 reference chart. The full object dump contains 3,887 objects; excluding the panel (`PPUI_*`/`ABF_*` controls, 138 objects), DD overlay (`DDH_*`), and unrelated pre-existing `autotrade*` chart labels, the tool object prefixes are exactly:

`ABFTL` (12), `ABFEMA` (2054), `ABFEMB` (7), `ABFFIB` (80), `ABFPOC` (10), `ABFTFC` (360), `FVGQS` (29), `ABFIFVG` (32), `ABFSTR` (34), `FM_OB` (15), `ABFZ` (90), `PP_RSIDIV` (3), `DDH_CTIMER` (1), `PP_SESS` (16), `ABFICH` (652), `PP_NEWS` (33). No unknown tool prefix was present. `ABFKA` did not occur in any redacted capture or in this live dump, so it is removed from the contract. `ABFKL` was not drawn on M1 (Key Levels draws no objects on M1; same as C099) and is confirmed by H1 capture C130 (10 objects: `ABFKL_L_0..4`, `ABFKL_T_0..4`).

The live raw dump also contains `autotrade*` labels with ticket-like identifiers, so the raw capture is intentionally not committed; the sanitized prefix summary is `docs/verification/evidence/R-15-object-prefixes.tsv`. Hiding/restoring semantics remain covered by C098–C100. After the test every tool button was toggled OFF and verified inactive, OBJECTS returned to gray/visible, the panel values were unchanged (`LOT 0.01`, `SL 100`, `TP 1000`, `RR 2.0`), and the account was flat (0 positions, 0 orders).

**Process note:** toggling all tools rapidly overloaded the reference panel; the test was stopped, waited out, and cleanup was done one button at a time with pixel-state verification between clicks. Do not batch-click heavy tool toggles on the live chart.

## R-16 — live raw typed-edit observation (partial ASM-002, not a closure)

Read-only panel edit test on the live terminal with no setup armed and no order sent (panel restored to `LOT=0.01`, `SL=100`, `TP=1000`, `RR=2.0`; account flat). Typing values into `PPUI_EDIT_SIZE` (LOT mode) and pressing Enter:

| Typed | Displayed after Enter | Journal / Alert |
|---|---|---|
| `0` | `0` | none |
| `-1` | `-1` | none |
| `1000` | `1000` | none |
| non-numeric characters (keyboard layout produced letters) | raw characters displayed | none |

Conclusion: the edit control does not reject, sanitize or clamp typed text on entry; raw characters remain in the field. It does **not** establish what happens on `SET`/order action with out-of-range values. ASM-002 is updated accordingly; action-time validation and typed bounds remain unverified. Restored to `0.01`; no orders/positions created.

## R-17 — complete live zoom ladder and minimum (closes ASM-026)

Read-only object-dump sequence on the live M1 reference panel (no tools active; account flat). Each row is one `-` click, followed by a capture; the final `+` sequence restores baseline. `PPUI_BG` outer dimensions and object counts:

| Level | BG width×height | Objects | Note |
|---|---|---|---|
| baseline | 312×800 | 440 | C006 |
| after `-` 1 | 284×727 | 440 | C009 |
| after `-` 2 | 256×654 | 440 | C010 |
| after `-` 3 | 227×582 | 440 | C011 |
| after `-` 4 | 199×509 | 440 | C012 |
| after `-` 5 | 170×436 | 440 | C013 |
| after `-` 6 | 170×436 | 440 | C014: no size change, minimum reached |
| after five `+` | 312×800 | 440 | C016: exact baseline restored |

At the minimum the `-` button remains present but the panel no longer shrinks. All 440 objects remain present at every level (same object count; geometry/font scaling changes per level). The panel was restored and `OBJECTS` returned to gray/visible; no positions/orders were created. Artifact: `docs/verification/evidence/R-17-zoom-levels.tsv`.

## R-18 — Fibonacci swing rule fixture fit (closes ASM-012)

Offline fixture analysis of C045, C047, C049, C051 and C053 (bars + object dumps; no live interaction). For each capture, the Fibonacci `ABFFIB_<slot>_LEG` endpoints were compared with strict fractal pivots defined by `InpFibSwing=8` bars on each side:

| Capture | TF | Leg start (time, price) | Leg end (time, price) | Direction | Both endpoints ±8 pivots? |
|---|---|---|---|---|---|
| C045 | M1 | 13:51, 3777.02 | 14:00, 3783.49 | low→high | yes |
| C047 | M5 | 11:55, 3759.32 | 13:20, 3789.93 | low→high | yes |
| C049 | M15 | 07:15, 3802.85 | 10:00, 3755.92 | high→low | yes |
| C051 | M30 | 2026.12.09 23:00, 3854.11 | 2026.12.10 03:30, 3754.16 | high→low | yes |
| C053 | H1 | 2026.12.09 21:00, 3717.66 | 2026.12.09 23:00, 3854.11 | low→high | yes |

The last confirmed high and low at each capture are the endpoints; the direction follows their chronological order. Levels are interpolated high=0.000 to low=1.000 at 0/0.236/0.382/0.500/0.618/0.786/1.000; the golden-zone rectangle spans .618–.786; the `LEG` line spans the two pivots. C111 `InpFibExtendBars 25→100` changes the extension past the leg, not the selected pivots or levels; C112 restores.

Artifact: `docs/verification/evidence/R-18-fib-swing-fit.tsv`.

## R-19 — Key Levels timeframe gating and week/month levels (closes ASM-018)

Read-only live captures after switching the chart with a temporary script and toggling only KEY LEVELS (no orders; account flat):

- **M1** (C092/C099 + live C003): no `ABFKL` objects.
- **H1** (C130): five lines + five texts: PDH, NY H, Lon H, Lon L, Asia L; PDH solid colour 31671, others dashed colour 8222311.
- **H4** (live C017): eight lines: PMH 4148.45 (month colour 9456261), PWH 3854.11 (week colour 11564591), PDH/Asia H 3747.56 (PDH colour 31671), Lon H 3717.98, NY H 3712.37 (session colour 8222311), PWL 3641.36, PML 3426.54. Six label objects: PMH, PWH, `Asia H | PDH`, `Lon H | NY H`, PWL, PML.
- **D1** (live C018): same eight line levels; five labels: PMH, PWH, merged `Asia H | Lon H | NY H +1`, PWL, PML.

The chart was restored to M1; KEY LEVELS is OFF, all tool buttons OFF, OBJECTS gray/visible, panel values unchanged, account flat. Artifact: `docs/verification/evidence/R-19-keylevels-h4.tsv`.

## R-20 — BOS / CHoCH fixture fit (closes ASM-014)

Offline analysis of C079 (BOS) and C081 (CHoCH) bars + object dumps (no live interaction):

- All 18 line objects (shared indices 0…17) start at a strict ±5-bar (and ±3-bar) fractal pivot; line price equals the pivot high/low and line time1 equals the pivot bar.
- The line end time is the first M1 bar after the pivot whose close crosses the level (close > pivot high for bullish, close < pivot low for bearish). All 18 match exactly.
- Type sequence fits a running trend state: `BOS` when direction equals the current trend, `CHoCH` when it flips the trend; the pool begins bearish (index 0 BOS bearish), and all 18 types match the rule.
- Indices are chronological across both types (not parity-partitioned). Colours/styles from C079/C081 remain as in FR-045.

Artifact: `docs/verification/evidence/R-20-bos-choch-fit.tsv`.


## R-21 ? theme effect on tools, texts, chart colors and cloud opacity (closes ASM-033)

Live theme-switch captures with all tools onboard (raw live captures C022/C023, light vs dark, 3,864/3,877 objects) and additional controlled captures (C032?C035, C057 etc.) were matched semantically by object role and family:

- All ten previously proven `CHART_COLOR_*` keys keep the C123/C124 values; `color_stop_level` was additionally captured and equals `color_chart_down` in both themes: light `4536050`, dark `5264367` (the 11-key set in `R-21-theme-palettes.tsv`).
- `PPUI` active button/text backgrounds, `ABF_TELEGRAM_TAG`, texts and every chart-tool family recolour with the selected theme. The complete observed light/dark pairs for each object family and semantic role are in `docs/verification/evidence/R-21-theme-palettes.tsv` (e.g. active timeframe buttons `14440985?16742697`, `24535?37375`, `13107360?16466144`, `3309568?5490688`, `2954440?4462591`; `ABFSTR` bull `8493320?7457838`, bear `4536050?3951847`; `ABFZ` 16 role pairs; `PP_SESS` 3 pairs; `PP_RSIDIV`; FVG/IFVG; EMA/TL/FIB/POC/TFC/ICH; panel and DD text roles). Families with identical colours in both themes were also recorded (e.g. `PP_NEWS` 15871).
- Cloud opacity/background interaction was proven independently: `ABFICH` cloud fill colours are `round(alpha*input + (1-alpha)*background)` per channel in MT5 COLORREF order, with `alpha = InpIchiCloudOpacity/100` against the **current chart background** (`16777215` light, `2234131` dark). Example default bull `6318103` (RGB 23,104,96) at 28% gives `13817278` on white and `3354132` on dark; custom bull `16776960` at 80% gives `16777011`; bear `856200` similarly gives `12303582` / `1840436`. Explicit line colours are not blended.
- All tools OFF, default preset and light theme were restored after the passes; no orders/positions were created. `R-21-theme-palettes.tsv` is the sanitized evidence; raw live captures stay outside Git; the account was flat.

## R-22 ? RSI 3-push divergence rule, bear mirror and sub-window (closes ASM-016)

Offline fit of C106 (bull, no window), live C025/C022/C003 (bear, incl. window=true on C025), C085 (no objects) plus bar CSVs; every object/field matched in `docs/verification/evidence/R-22-rsi-divergence.tsv` (34 rows, all pass).

- Indicator: Wilder RSI(14) computed from M1 closes; C025 sub-window values match to 5 decimals (67.11710/64.10504/58.58464; other periods 9/21 fail).
- Pivots: strict ?5-bar fractal pivots (pivot high/low strictly beyond five closed bars each side). The selected pattern is the latest qualifying triplet in recent history: for bear, three consecutive pivot highs with strictly higher prices and strictly lower RSI values (`3-PUSH BEARISH DIV`); for bull, three consecutive pivot lows with strictly lower prices and strictly higher RSI values (`3-PUSH BULLISH DIV`). C106 bull anchors 14:39/14:51/15:00 prices 3776.94/3775.56/3772.77, RSI 37.300/38.725/44.536; C025 bear anchors 14:38/14:47/14:54 prices 3708.11/3709.73/3709.82, RSI 67.117/64.105/58.585; C003 bear 04:35/04:48/05:16 prices 3694.15/3695.49/3700.41. C085 had no qualifying triplet in its recent window and drew nothing (k=5 pivots, unlike earlier k=1?4 trials which created false patterns).
- Chart objects: `PP_RSIDIV_{BULL|BEAR}_<thirdPivotEpoch>_L1/L2` (type 2 trend segments joining consecutive pivots at exact pivot prices, style 0, width 2, color = chart up `8493320` / chart down `4536050`) and `_LBL` (type 101 text at the third pivot, text `3-PUSH BULLISH DIV` / `3-PUSH BEARISH DIV`, bullet color matches). C022/C023 theme recolour of the bear lines/label confirms theme role colour.
- `InpShowRSIWindow=true` (C025 default preset with open window): exactly 5 additional sub-window-1 objects ? `_R0/_R1/_R2` labels at RSI+3 with text one decimal RSI (`67.1`,`64.1`,`58.6`, Arial 8, type101) and `_RL1/_RL2` segments joining exact RSI values (type2, style0, width2). With default false, only the 3 chart objects exist (C022/C003/C106/others). No orders were created; account remained flat.

## R-23 ? Sessions bands, DST toggle and countdown rendering (closes ASM-019)

Offline session checks plus live captures C040?C044 and earlier countdown captures C026?C029; sanitized evidence `docs/verification/evidence/R-23-sessions-countdown.tsv` (47 rows).

- Bands: 13 server days, day offsets ?3..+9 (future negative ? past positive), 13?3=39 filled rectangles `PP_SESS_<offset>_<0..2>`; colors Tokyo `16441037`, London `14216395`, NY `12903162`. With default `InpSessionLocalDST=true` (December, server UTC+2): Tokyo 02:00?11:00, London 10:00?19:00, New York 15:00?next 00:00. With `InpSessionLocalDST=false`: opens unchanged, closes move one hour earlier (02?10, 10?18, 15?23) ? C044 vs C041. `InpTokyoOpen 9?7` shifts Tokyo open 02:00?00:00 (C119/C120 fixture). `InpSessionStyle` default 0 uses full-height shaded rectangles; SESSIONS OFF removes all 39 (C105/C120/live off).
- Countdown: when `InpSessionCountdown=true` (default) and a session's remaining time is at or below `InpSessionCountdownMin` minutes, a `DDH_SESS` text (type102, Segoe UI Semibold 9, color `16742697`, x=1440, placed above the Daily DD line) shows `<Session> closes in  MM:SS` with **two spaces** after `in`; minutes are not capped at two digits (`London closes in  209:35` in C026), seconds update once per second while open (C026?C027 33 s elapsed/33 s decrement, C027?C028 8 s elapsed/7 s decrement). With default min=5 the countdown is hidden at ~73 min remaining (C040); min=600 shows `London closes in  73:20` (C041); min=70 hides at 73:xx (C042) while min=80 shows at 72:17 (C043), proving threshold gating. `InpSessionCountdown=false` removes `DDH_SESS` while keeping the 39 bands (C029). The expanded DD box grows upward/contains extra `DDH_OPEN`/`DDH_FLOAT` lines when a trade is open (see R-32).

## R-24 ? Ichimoku options, spans/cloud/chikou, periods, colours and opacity (closes ASM-032)

Offline validation across fixture C102/C121 and live C032?C035 captures; evidence `docs/verification/evidence/R-24-ichimoku-variants.tsv` (74 rows; all formula checks pass, with the six malformed fixture C102 CB rows whose `time1` contains seconds excluded and rounded equal-span cloud bars noted).

- Default values (`T=9,K=26,B=52`, `Bars=150`): `T`/`K` each 150 line segments (151 points ending at the latest M1 bar) with p = (highest high + lowest low)/2 over the respective period (0 mismatches). `A`/`B` lines are displaced **forward by Kijun** bars (p(t)=raw span(t?K)); `B` uses Senkou B period; each has `InpIchiBars+K` segments (176 default, 180 for Kijun=30; C032 K=30/B=60 and C121 Tenkan=20 validate period changes; `A=(Tenkan+Kijun)/2`).
- Cloud `CA`/`CB` type-21 objects are drawn per shifted span point/segment (count `Bars+K`): CA fields carry A(t) and B(t) at the same displayed time; CB carries A(t) and B(t+1); colours alternate bull/bear input colour blended with chart background at `InpIchiCloudOpacity`% (see R-21). Style 0 width 1. Equality A?B colour sign cannot be inferred from rounded prices and was excluded from colour comparison (two rows).
- `InpIchiShowSpans=true` adds A/B lines (176 default, 76 with Bars=50) coloured exact `InpIchiColBull`/`InpIchiColBear`; `InpIchiShowChikou=true` adds `H` line of `close(t+K)` (124 default = `Bars?K`; 24 with Bars=50) coloured `InpIchiColChikou`; current forming-bar point can differ by a tick from the later exported bar close (1 boundary point each in C033/C035, excluded as live-bar update). `InpIchiDShowTenkan/ShowKijun/ShowCloud=false` suppress those families (C035 has only A/B/H). `InpIchiTenkan=20` updates T lines (C121); K=30/SenkouB=60 updates K/A/B (C032). Exact custom colours C034: T=`255`, K=`65280`, H=`16711680`, A/B inputs `16776960`/`255`, cloud blends `16777011`/`3355647` at opacity 80. Default 652-object fixture C102 reproduced exactly by formulas.


## R-25 ? Trendline swing strength, lookback, tolerance and selection (closes ASM-011)

Offline fit over C025/C027/C029/C031/C033/C034/C035/C036/C037/C038/C039/C040/C041/C042/C043/C044/C045/C046/C047/C048/C049/C050/C051/C052/C053/C054/C065/C066/C067/C068/C069/C070/C071/C072/C073/C074/C109/C110/C113/C114/C117/C118/C120/C121/C122/C130/C131/C132/C133/C134/C135/C136/C137/C139/C140/C141/C142/C143/C144/C145/C146/C147/C148/C149/C150/C151/C152/C153/C154/C155/C156/C157/C158/C159/C160/C161/C162/C163/C164/C165/C166/C167/C168/C169/C170/C171/C172/C173/C174/C175/C176/C177/C178/C179/C180/C181/C182/C183/C184/C185/C186/C187/C188/C189/C190/C191/C192/C193/C194/C195/C196/C197/C198/C199/C200/C201/C202/C203/C204/C205/C206/C207/C208/C209/C210/C211/C212/C213/C214/C215/C216/C217/C218/C219/C220/C221/C222/C223/C224/C225/C226/C227/C228/C229/C230/C231/C232/C233/C234/C235/C236/C256 plus fixture captures (exact set listed in `R-25-trendlines-fit.tsv`, 50 live rows; all 50 have touch-count match and 48/48 row labels match).

- **Bars:** capture CSV; the last row (forming bar) is excluded from swing detection.
- **Swings:** strict ?3-bar fractal pivots on closed bars (`high[i] > high[i?1..3]`, low mirror). All 50 anchors are such pivots and their prices equal the bar high/low (50/50).
- **Anchor pool:** both anchors are same-side pivots within the last **140 closed bars** (`age < 140`; feasible range 137?141 on this dataset, equivalent to the last 13 same-side pivots on these captures). Direction: resistance anchors strictly descending, support strictly ascending.
- **Line evaluation:** linear in **bar index**, not elapsed clock time: `L(k) = p1 + (p2-p1)*(k-i1)/(i2-i1)` (weekend/session gaps were the earlier mismatch cause).
- **Line validity:** maximum wick overshoot beyond `L(k)` over all closed bars after anchor1 ? **2? touch tolerance T** (feasible multiplier range 1.8676?2.15); after anchor2, maximum close overshoot beyond `L(k)` ? 0 (observed worst ?0.0216 ATR vs nearest rejected rival +0.0997 ATR).
- **Touch count:** same-side pivots in the last **220 closed bars** (feasible 216?224) whose extreme differs from the infinite bar-index line by ? `T = factor_tf ? ATR14_closed`. Chosen factors: M1 0.20, M5 0.16, M15 0.16, M30 0.16, H1 0.15; joint count+selection+validity feasible intervals: M1 [0.1951,0.2005], M5 [0.0469,0.1632], M15 [0.1313,0.2293], M30 [0.1459,0.1759], H1 [0.1401,0.1930]. Touches before anchor1 count; the line extrapolates both sides.
- **Selection:** maximize touch count (?2); tie-break most recent anchor2, then oldest anchor1. Result: touch counts **50/50**, anchor pairs **49/50** in the standard snapshot plus **50/50** accounting for the C003 one-bar capture race (`bars[:-2]` prior-closed state matches observed `05:54?06:15` x3; C004 two minutes later matches normal state). Geometry/labels: ray type2 style0, TF colour/width, labels `<TF> res  xN` / `<TF> sup  xN` (two spaces, Segoe UI Semibold 9) iff `InpTLShowTouches=true`.
- **Bound:** the exact ATR multipliers are not uniquely identified from the finite captures; the feasible intervals above are recorded and the chosen factors reproduce every observed line/label/touch count. `docs/verification/evidence/R-25-trendlines-fit.tsv` is the sanitized fit ledger.

## R-26 ? POC binning, window, geometry and colors (closes POC part of ASM-013)

Validated exact **30/30** displayed `ABFPOC` prices across fixture C055/C057/C059/C061/C063/C115 and live C003/C004/C005/C022/C023 (5 TF slots each), evidence `docs/verification/evidence/R-26-poc-objects.tsv` (all matched=1).

- Slot 0 = current chart TF (M1 in these captures), slots 1..4 = M5, M15, M30, H1; each slot uses that timeframe's bars from the exported CSVs.
- Window = `InpPOCBars` bars (default 100; C115 variation 300), ending at the bar recorded as object `time1` (inclusive); live M1 slot0 snapshot windows can be one bar stale (last-N..last-1) but using object `time1` as window start matches all 30.
- Range `lo=min(low)`, `hi=max(high)` over those N bars; `step=(hi-lo)/InpPOCBins` (`B=120` default; other tested bin counts fail C055).
- Attribution: each bar with `v=tick_volume` contributes `v/(b2-b1+1)` equally to every integer bin `b1=floor((low-lo)/step)` through `b2=floor((high-hi)/step)` inclusive, clamped to `[0,B-1]`. Continuous fractional overlap, typical/close/open/high/low attribution fail (12/30 or worse). Inclusive vs epsilon-exclusive upper boundary is indistinguishable here because no bar edge lies exactly on a bin edge.
- POC price = `round(lo + (argmax_bin + 0.5)*step, 2)`; unique max margin ?3.36 volume units in all 30.
- Geometry: `ABFPOC_<slot>_L` type2 trend, `time1` = oldest window bar time, `price1=price2=POC`, `time2` = shared redraw/current timestamp, style0 width2 anchor0 tooltip literal `\n`; `ABFPOC_<slot>_T` type101 text anchor4 time1=line time2, price1=POC, font Segoe UI 8, width1, text `POC`, `M5 POC`, `M15 POC`, `M30 POC`, `H1 POC`; colors light slot0..4 `14440985,24535,13107360,3309568,2954440` and dark `16742697,37375,16466144,5490688,4462591`; `InpPOCBars` variation C116 confirms window size change.

## R-28 ? IFVG inversion, invalidation, retests and rendering (closes IFVG core of ASM-013)

Validated **28/28** displayed `ABFIFVG` zone instances across fixture C077 (6) and live C003/C004 (8 each), C022/C023 (3 each); evidence `docs/verification/evidence/R-28-ifvg-zones.tsv` (all origmatch/cross_close_ok/retests match, original candidate id within last-200 buffer 28/28).

- Source FVG: original M1 3-bar gap candidate with the exact lo/hi bounds; original direction is opposite the IFVG direction. Index 0 = newest inversion first (descending inversion time).
- Inversion trigger: first bar after the original pattern bar whose **close** crosses to the far side (bear gap broken by `close>top` ? bullish IFVG; bull gap broken by `close<bottom` ? bearish IFVG); first crossing bar time equals object `time1`; bounds unchanged.
- Active lifetime: invalidated when price closes back beyond the original side after inversion (bullish: close<lo; bearish: close>hi). All displayed zones satisfy this; display subset inherits the unresolved FVG display filter where in-buffer anomalies correspond to original FVGs not displayed.
- Retests: after the inversion bar, count contiguous touch episodes on **closed bars only (excluding snapshot forming bar)**, touch iff `high>=lo && low<=hi`; matches tooltip `retests N` **28/28** (including forming bar fails one C004 zone).
- Geometry/objects: `_F` and `_O` rectangles type20 time1=inversion bar time, time2=last bar+40 min (39 min C003 race), price1=top,price2=bottom, style0 width1 back1; `_M` type2 50% line `(lo+hi)/2` stored 5dp style2 width1; `_L` type101 anchor2 bullish / anchor0 bearish, time1=time2?36 min, price1=lo bullish / hi bearish, Segoe UI 8, text `IFVG BULL  |  retests N` / `IFVG BEAR  |  retests N` (two spaces around `|`).
- Tooltips/text: F `IFVG bullish  lo - hi  (retests N)` / bearish; M `IFVG 50% level  mid` with missing-zero formatting; O/L literal `\n`. Colors light bullish F=15593432, O/M/L=10135078; dark bullish F=3682582, stroke unchanged; light bearish F=14737660, stroke=5264367 (dark bearish not captured).

## R-29 ? Order Block detection invariants, geometry, state and aggregation (updates ASM-015)

Sanitized evidence `docs/verification/evidence/R-29-orderblock-zones.tsv` (27 displayed rows across C003/C004/C022/C023/C083; 14 non-combined + combined members) and member invariants `docs/verification/evidence/R-35-orderblock-member-invariants.tsv` (18 raw members).

- **Exact geometry/text/state (27/27):** zone type20, midpoint line type2, text type101 anchor8 Tahoma 8; `mid=(top+bot)/2` exact; text `SIDE | GRADE | SCORE | STATE` with price/time/mid exact; `time2` last-bar+40 min (or race variant); state `FRESH`, `TOUCHED xN`, or `BROKEN` matches non-combined 24/24.
- **Anchor candidate invariant (27/27):** every displayed raw member is a strict w=5 BOS candidate whose anchor is the extreme candle (lowest low for BUY / highest high for SELL) from pivot bar through the first close-break bar; anchor candle is itself a strict ?6-bar fractal pivot (two anchors have width exactly6); pivot?close-break gap ?11 bars (observed min11); anchor?break distance ?24 bars (observed max24). Combined zones are unions of member bounds, earliest `time1`, additive touch-count sum (C083 and C003 members x1+FRESH=x1), appended last index; score likely additive but exact member scores not displayed.
- **Negative bounds:** candidate universe per capture 294?309 w5 BOS candidates; even after the proven width/gap/distance funnel 8?15 raw candidates per direction remain vs 3 displayed per direction. Single-feature thresholds (gap, ATR ratios, body/range, volume ratios, sweep/equal-high, FVG confluence), simple score threshold/top3 by score, latest-swing state machine, global extreme, zigzag and chronological cap alone do not reproduce shown/excluded sets; displayed captures include broken zones while most excluded extras are broken (empirical only). Score is static per zone across captures but exact formula is not closed (strongest proxy avg tick-volume of anchor+1..break+5 r=0.970, ratio?2.9; best linear models RMSE?18?35). Grade is monotone in score within a capture except stale rows, but thresholds shift across captures (same zone 1057 B?A; 904 C?B) and no static threshold fits. Follow-up testing (asm015_ob_followup2_summary.md temp) shows grade correlates with the rolling percentile of a volume-proxy score over the candidate pool (720-bar window: A at 100%, B 83-96%, C 0-73%), explaining the same-zone B->A change as old high-score candidates leave the pool; exact percentile thresholds/pool are not proven. Residual selection/score/grade formula remains an unproven algorithm boundary, not a parity claim.

## R-30 ? Supply/Demand mother-candle rules, grading, mitigation, touches and rendering (closes ASM-017)

Full-rule reproduction **142/142** displayed `ABFZ` object instances across fixture C087/C089 and live C003/C004/C022/C023, all8 slots M1/M5/M15/M30/H1/H4/D1/W1 (complete captures 129/129 + C087 H4 truncated 4/4 + C089 partial M1/M5/M15 9/9), grade/style/bounds/touch checks zero mismatches; touch episodes M1..H1 **90/90**; evidence `docs/verification/evidence/R-30-supply-demand-zones.tsv` (142 rows).

- For bars `b[0..n-1]` and each index i (age n?1?i ? lookback ?2400; observed cutoff in (2334,2489]): mother=b[i], opposite=b[i+1], confirmation=b[i+2]. DEMAND: mother close>open, opposite close<open, confirmation close>open and close>mother.close; SUPPLY mirror. Zone bounds = mother high/low.
- Grade A iff opposite high?top and low?bottom; Grade B otherwise if opposite body (open&close) inside [bottom,top], `out=max(0,opp.high-top,bottom-opp.low) ? 0.25*(top-bottom)`, and opposite body/range ?0.25; else reject. Evidence style: grade B outer rectangle style2, A style0.
- Strong-mother/pattern gates (ATR14 = simple SMA of TrueRange including mother; avgbody20/avgvol20 = SMA including mother): mother body/range ?0.5; body ?0.7?ATR14; range ?1.0?ATR14; body ?1.3?avgbody20; opposite range ?mother range; mother tick_volume ?0.8?avgvol20; confirmation body ?0.45?ATR14.
- Active/mitigation: no bar after confirmation (j>i+2) closes below bottom (DEMAND) / above top (SUPPLY). Touch count = contiguous overlap episodes for bars j?i+3 with high?bottom and low?top, counted only before snapshot current M1 bar (`time2?40 min`); right edge time2 = snapshot M1 bar+40 min. Colors/styles/themes (light/dark) and label/tooltip formats matched all142.
- **Bounds:** exact lookback constant lies in (2334,2489]; ATR/body/volume gates above are the observed fit (e.g., confirmation ATR 0.45, B body/range0.25, B out?0.25); these exact boundary constants are empirical fits over the captured sample, not independently swept inputs.

## R-31 ? Hotkey modifier/auto-repeat matrix and input-variation register (closes ASM-022 and input gaps under ASM-027)

Sanitized table `docs/verification/evidence/R-31-hotkeys-inputs.tsv` (130 rows) collects live hotkey/input-variation evidence and captures C036?C058/C112?C157/C163?C170 etc.

- **KEYS:** OFF gray, plain D ignored; ON green, plain D toggles DIR SELL?BUY, plain P toggles PROFIT TRAIL; no order created. Tooltips mapping unchanged from tooltips (B,S,M,D,E,1..4,R,T,P,A,Q,C,W,L).
- **Auto-repeat:** synthetic WM_KEYDOWN repeats with repeat count2/3/5 and previous-state bit toggled DIR on every message; a single repeat-count10 message toggled once. No auto-repeat rejection was observed: the reference handles each KEYDOWN as an activation; repeat count is ignored.
- **InpHotkeyMod tested values:** 0 disables hotkeys; 1 requires Ctrl+Shift (unmodified/Shift/Ctrl/Alt/Ctrl+Alt/Shift+Alt/all3 ignored); 2 requires Alt (other tested combos ignored); default3 and tested values 4,5,6,7,8,16,17,31 behave identically: unmodified key only, all tested modifier combinations ignored. Values outside tested set are not claimed; `InpHotkeyMod=3` is not reserved/unenforced. Q toggles SCALP only in these tests (no orders sent).
- **Input variations (observed, not inert):** `InpShowLiveRR=false` hides only `PP_RTXT_RR`; `InpShowTradeSLTP=false` hides only SL/TP labels; `InpTradeOkSec` controls `DDH_OPEN` " ok" suffix threshold and `DDH_FLOAT` text; `InpIconButtons=false` changes KEYS `?`?`KEYS` font/tooltip; `InpLineSoftPct=0/35/50/100+` auto line colors blend toward chart background/white with default35 sampled colors and saturation at ?80 (observed lookup samples in TSV; exact continuous blend curve not uniquely fitted beyond sampled values, explicit `InpLineCol*` exact); `InpSLTPDotted=false` style2?0; `InpLineWidth=5` widths1?5; `InpLineFontSize=14` setup texts9?14/rgrid7?12; `InpRRBasis=0` fixed geometric R:R10.00 vs live-price6.75; `InpFontScalePct=5/50/150` no effect observed on 1920x1080 host; `InpTFStyle=0/2` replaces TFC row with PPUI_BTN_TF0..4; `InpLockSLAfterEntry=true` blocks farther SL drag and allows closer, false allows farther (3712.50?3711.83); `InpAutoScrollOffInPast=true` clears `CHART_AUTOSCROLL` 1?0 when scrolled into past and keeps past view; false keeps auto-scroll1 and stays current (C223?C228).
- **LineSoftPct note:** default35 exact; 0=theme foreground/down/up (`2234131/4536050/8493320` light); sampled pct?colors for 5/10/15/20/25/30/35/40/45/50/55/60/65/70/75/80 are recorded in raw captures C237?C255 and summarized in R-32; pct?80 saturates to `(80,83,91)` entry / `(245,106,117)` SL / `(72,180,162)` TP on light theme. Exact interpolation law remains bounded by these samples.

## R-32 ? Live input validation, pending-order modify, drawdown-limit controls and negative bounds (closes ASM-002, ASM-006, ASM-010; updates ASM-027)

Sanitized `docs/verification/evidence/R-32-live-inputs-orders-news.tsv` (39 rows) plus raw live C001?C256 (not committed).

- **ASM-002 typed/action behavior:** raw entry is unfiltered (characters/garbage shown verbatim). LOT `0`/`-1` ? setup `0.01 lots`; LOT `1000` ? setup `100.00 lots` (broker volume_max clamp) and SET raises the High Risk Warning dialog (risk 1119.27% of balance-equivalent, threshold 2.00%; No aborts); non-numeric text leaves prior setup state until rearm. SL/TP `0`/`-5` ? next setup falls back to `InpDefaultSL=500`/`InpDefaultTP=500`; QR `0` ? scalp TP uses `InpQuickDefaultR=2.0` (C206 TP-entry=4.58 = 2?1.66 + 3?0.42). No validation reject journal/Alert occurred; action clamps/falls back rather than rejecting. Editing a field while setup lines are armed does not update existing lines until re-arm (FR-008 behavior).
- **ASM-006 scalp/resting modification:** C186 live scalp pending BUY LIMIT `0.04`, entry3711.22, SL3709.62, TP3715.68, comment `ABF-Quick#1868`; TP-entry=4.46 = R2?risk1.60 + spread cost1.26 ((R+1)?0.42). Dragging entry line modifies entry/SL/TP together (C189: 3711.78/3710.18/3716.24, shift+0.56) and preserves the comment suffix `ABF-Quick#1868`; earlier live journal run confirms SL-line drag moves only SL (3707.56?3707.69) with entry/TP unchanged, entry-line drag translated all three, and CANCEL cancels via exact template. QR=0 fallback observation above. `InpQuickMinPx`/snap observations retained from live drags (dy4px ignored/SCALP stays ON; dy8px places order/SCALP auto-off; min20 ignores dy12).
- **ASM-010 Daily/Max limit controls ? observed non-enforcement:** with default `PPUI_EDIT_DD_DAILY=5.0` and `PPUI_EDIT_DD_MAX=12.0`, displayed Daily DD ?0.36% and Total DD ?18.07% (already below ?12%) produced no lock/log/Alert/color change; owned positions persisted across ticks and new orders were accepted (C178/C195/C230). Editing Daily to0.1 (with Daily DD ?0.36%) and Max to0.1 (Total DD ?18.26%) persisted across preset reload but still produced no block/close/alert; pending order C178 was accepted; fields restored to5.0/12.0 C183. State keys `ddd/ddm` exist per symbol+magic (R-05) but no entry-blocking/close effect was observed at reached displayed DD values; the assumed blocking semantics are corrected to observed no-effect/persisted-control semantics.
- **ASM-027 auto-scroll:** with `CHART_AUTOSCROLL=1` and `InpAutoScrollOffInPast=true`, PageUp x20 moves visible window to prior day and clears `CHART_AUTOSCROLL` to0, staying past (C223?C225); with false, auto-scroll stays1 and visible window remains current (C226?C228). Helper `AbfScrollOn` script set the chart property; capture script chartinfo now records `chart_auto_scroll`.

## R-33 - Live trailing, PROFIT TRAIL gate and AUTO CLOSE levels (closes ASM-007 and ASM-008)

Sanitized `docs/verification/evidence/R-33-live-exit-trail-autoclose.tsv` plus R-01/R-02 logs; raw live captures stay outside Git (C257/C260/C261 detail summarized).

- **TRAIL STOP / PROFIT TRAIL (ASM-007 corrected):** with TRAIL STOP ON (50 pts tested) trailing updates immediately behind favourable price even while the position is at a floating loss (C138/C148 journals), independent of PROFIT TRAIL. With TRAIL STOP OFF and PROFIT TRAIL ON, no SL move occurs while profit is below the PTRAIL box (profit90 pts < box300, C134); when profit reaches the box with PTRAIL box1, SL moves by the TRAIL box distance via journal (C150/C151); closing switches both toggles OFF and logs the FR-025 trade-closed line. With both ON, TRAIL STOP behaves as immediate trailing (PTRAIL threshold does not gate it). Thus PROFIT TRAIL is a profit-threshold gate/enabler for trailing, not inert.
- **AUTO CLOSE level 1:** exact templates observed on live 2026-12-15/16: `ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even)` and `ABF Expert auto close: 45% x 1 level(s) -> 0.01 lots closed (ticket <ticket>)`. For SELL entry 3717.12 / SL 3718.40 / spread 0.42, BE=3716.70=entry-spread; for BUY 2026-12-09 entry 3806.99 / SL 3804.99 / spread 0.42, BE=3807.41=entry+spread. C257/C260 confirm after the first level: remaining 0.03 lots at BE, RR label `target risk-free`, DDH floating positive.
- **AUTO CLOSE level >=2 (ASM-008 proven):** live C260/C261 (SELL 0.04 entry 3710.60 SL 3711.28 TP 3705.68, spread 0.42): first trigger moved SL to BE 3710.18 and closed 0.01 lots (45% x 1) leaving 0.03. At the second R-level trigger on the same position, journal 00:21:21 logged exactly `ABF Expert auto close: stop of ticket <ticket> moved to 3709.08 (1R)` and `ABF Expert auto close: 45% x 1 level(s) -> 0.01 lots closed (ticket <ticket>)`; C261 position metadata shows volume 0.02, SL 3709.08 = BE - (SL_initial - BE) = 1R stop level, TP unchanged 3705.68. The configured 45% of the remaining 0.03 (0.0135) is floored to the 0.01 volume step; the stop advances to the previous R level (1R), matching `BE +/- n*(BE - initialSL)`. Remaining 0.02 was closed 100% at cleanup; account verified flat with zero orders.
## R-34 ? FF News real feed, impact filter, retry cadence and cache behavior (closes ASM-021)

Sanitized `docs/verification/evidence/R-34-news-feed-cadence.tsv` (122 event rows extracted from local Experts logs 2026-12-08/10/11/15) and live captures C047/C048.

- **Feed fields/filter:** fetched week JSON (`ff_calendar_thisweek.json`) fields title/country/date/impact/forecast/previous; observed impact counts High21/Medium14/Low96. Live default `InpNewsIncludeMedium=false` C047 drew 33 objects = 21 `PP_NEWS_T_*` + 12 `PP_NEWS_L_*`; JSON High count=21 matches T count exactly. `InpNewsIncludeMedium=true` C048 drew 56 objects = 35 T + 21 L = High21 + Medium14; Low96 absent. This proves High-only default and High+Medium inclusion.
- **Failure retry:** 105 failure events across logs (2026-12-08:2, 12-10:15, 12-11:88) with exact message `ABF Expert: news WebRequest failed (error 4014). In MT5 go to Tools > Options > Expert Advisors, tick "Allow WebRequest for listed URL" and add: https://nfs.faireconomy.media`; consecutive failure deltas n=102: min300.76s, max302.33s, mean301.47s (?301s retry). Across all logs there are **0** `Alert:` lines mentioning news/WebRequest; no Alert emission observed on failure.
- **Success/cache:** 16 success logs (1 on 2026-12-11, 15 on 2026-12-15): 5 fresh fetches `ABF Expert: news loaded - 21/23 event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json` and 11 `... (shared cache, N min old).`; fresh loads at 08:07/08:46/16:37/20:50 occurred on enable/re-init/toggle events, and all later reloads during the ~10-minute live NEWS-ON session at 20:51?21:01 read shared cache ages0?11min rather than a fresh network refetch at the ~301s timer. Observed reference thus has retry-on-failure cadence but no observed automatic success refetch at 301s; the prior assumption is corrected to the observed cache/reload behavior.


## R-27 ? FVG detection, bounds, grade, state, index buffer and residual score/filter bounds (updates ASM-013)

Sanitized `docs/verification/evidence/R-27-fvg-zones.tsv` (103 object instances / 41 unique canonical zones across fixture C075 and live C003/C004/C007/C019/C020/C022/C023) and temp `abf-asm013/out/README.md` with `fvg_candidates_last200.tsv`.

- **Detection/bounds (solved):** source is M1 bars only (no multi-TF FVG slots); 3-bar gap on bars a=i?2,b=i?1,c=i: bull iff `low[c]>high[a]` (top=low[c], bottom=high[a]); bear iff `high[c]<low[a]` (top=low[a], bottom=high[c]); rectangle time1=a time, price1=top, price2=bottom. Exact **41/41 canonical zones** (102/103 raw instances; the one miss is C019 stale forming-bar copy R_199 which C020 confirms). Right edge `time2` = last bar time+20 min (19 min C003 capture race); S label time1=time2.
- **Objects/colors:** `FVGQS_MT5_R_<id>` type20 width1 style0; color grade/theme light A=14412751 (#CFEBDB), B=16707816 (#E8F0FE); dark A=3888667, B=6371361. `FVGQS_MT5_S_<id>` type101 anchor1, price1=midpoint stored5dp, Arial9 width1 style0; color A=6006310, B=16024898 unchanged dark/light; text build6380 `A 67`/`B 47`, build6410 `  B 59`/`  A 58` (two leading spaces, then grade space total). Tooltip template not including the trailing state: `FVG Quality Score: {total}/100 ({grade})\nDisplacement: {D}/25\nVolume Delta: {V}/25\nContextual: {C}/25\nStructural: {S}/25\nState: {state}`; **total = D+V+C+S verified 41/41**.
- **Grade (solved 41/41):** A iff `Contextual ? 12 AND Structural ? 15`, else B (not a total-score threshold; reproduces all observed grades).
- **State (solved 103/103 with cutoff interval):** penetration fill after pattern bar c: bull `(top ? min(low_later))/(top?bottom)`, bear `(max(high_later)?bottom)/(top?bottom)`. `Fresh` fill ?0; `Tested` 0<fill?0.8616 (equality touch counts Tested); `PartiallyFilled` observed fill 0.910714 (cutoff only bounded (0.862,0.911]; 0.9 reproduces all); fill?1 is removed from display (C004 disappearance). State uses bars through the snapshot forming bar. Close-based penetration does not explain C004 removal.
- **Volume Delta V (solved 41/41):** let a=first pattern bar, b=middle bar, prev=bar before a, and R20=tick_volume[b]/mean(tick_volume over 20 bars ending at b inclusive). Base =12 if R20<1.0, 14 if 1.0<=R20<1.5, 17 if 1.5<=R20<2.0, 20 if R20>=2.0; add +5 iff tick_volume[prev] < tick_volume[a] < tick_volume[b] (strict rising two steps); V=min(25,base+bonus). Exact 41/41 canonical zones; boundary samples near 1.0/1.5/2.0 in `docs/verification/evidence/R-27b-fvg-volume-delta.tsv` (no exact-equality sample exists).
- **Remaining score components (not uniquely solved):** D values in {12,13,14,15,16,17,19,22,25}; strongest r gap/ATR14(b)=+0.806, r body/TR14=+0.772; efficiency*(gap+body)/ATR r=+0.869; best monotone-additive integer fit RMSE~1.02 not exact; values cluster 13+3k (34/41 at 13,16,19,22,25) with four exceptions. C values 1..13; strongest percentile directional EMA30 slope(prev) r=+0.811, bull-only MACD percentile ~-0.87, M5 CCI -0.701; best simple oscillator fit RMSE~2.03. S values {0,4,8,10,12,15,17,18,20,25} capped at 25 (15 ties); M5 CCI r=+0.779, M1 emadistdir50atr ~0.678, ctxpos50 ~-0.675; best linear/percentile models RMSE~1.08-2.5. No exact D/C/S formula found; fitted proxies are not parity claims.
- **Display selection (partly bounded):** object suffix `<id>` is the 0-based index among the last **200 raw 3-bar gap candidates** on M1 (consecutive suffix deltas equal raw candidate count differences exactly; range observed 0..199). All displayed objects are unbroken (`fill<1`) and within that buffer (103/103), but unbroken candidates in the buffer exceed displayed counts (C075 17?14, C003 22?14, C004 21?13, C007 26?18, C019 19?13, C022 12?9); 15 excluded unique zones listed in temp candidate TSV. Simple proximity suppression or quality threshold did not reproduce shown/excluded sets exactly; the residual filter remains unproven. `DASH` text `? <xx.xx> away` uses current-price distance; exact value depends on live snapshot price (recorded per instance; not derivable from bars alone).


## R-36 - ASM-034 post-license-row panel layout ADR and derived fixture

Owner decision D-03 removes the license row; D-13 ratifies the safe default geometry; because the licensed reference cannot show the post-removal panel, this is an owner-layout-ordering record, not reference-observed behavior. `docs/verification/evidence/R-36-panel-post-license-layout-adr.md` records the exact transform and the caveat; `R-36-panel-post-license-layout.tsv` is the derived 139-object golden fixture from the redacted C001 static panel/DD inventory (142 minus PPUI_LIC/PPUI_LIC_BIG/PPUI_LIC_DIM; PPUI_BG 312x800 -> 312x785; every remaining PPUI_* with ydistance>42 shifted up15; PPUI_SPREAD at y42 unchanged; DDH_* and header controls unchanged). Derived examples: PPUI_BG(-1,8,312,785), PPUI_SEP0(10,45,286,1), PPUI_SECB_0(10,49,286,21), PPUI_FOOT(10,766,136,13), DDH_BOX unchanged. The visual contact sheet remains a release-gate check once clone UI exists; R-36 proves the owner layout rule/fixture only, not reference post-removal pixels.


## R-35 - Order Block member invariants and residual bounds (updates ASM-015)

Sanitized `docs/verification/evidence/R-35-orderblock-member-invariants.tsv` (18 raw displayed members across C003/C004/C022/C023/C083). Additional validated invariants: every anchor is a strict w=5 BOS candidate extreme over [pivot..first close-break], anchor itself strict >=6-bar fractal pivot (min width6 observed twice), pivot->break gap >=11 bars, anchor->break <=24 bars; C003 combined partner is 04:18 (not 03:58, which violates <=24 and touch sum); combined zones union bounds + additive touches (C083 12:15+12:31 x1, C003 03:47+04:18 x1), appended last, score consistent with member sums within volume-proxy error. Negative bounds: invariant funnel leaves 8-15 candidates per direction vs exactly 3 raw displayed per direction; single-feature thresholds, liquidity sweep, M5 FVG confluence, simple top-3-by-displayed-score, latest-pivot/global-extreme/zigzag/state-cap rules rejected; score strong proxy avg leg volume r=.9704 with ratio range2.367-3.319 (no exact formula; best linear RMSE18-35); grade not a static score threshold (same 1057 B->A, 904 C/B) and correlates with rolling candidate-pool percentile of volume proxy (720-bar A100%,B83-96%,C0-73%) but exact pool/thresholds unproven. These remain explicit bounded residuals, not parity claims.
