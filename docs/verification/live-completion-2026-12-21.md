# Live / complete verification completion record - 2026-12-21/22

- Status: **implementer live verification recorded; release remains `unreleased`; independent re-audit and release-commit CI pending; no `v1.0.0` tag.**
- Post-record note (2026-12-22): a fresh independent re-audit on `666224a` returned REJECT/NOT QUALIFIED with findings R-1..R-4; remediation PR #121-#127 and new live verification are recorded in `docs/verification/independent-verification-2026-12-22.md` and `docs/verification/live-remediation-2026-12-22.md`. This file remains the 2026-12-21/22 record (it did not cover FR-019/FR-021 live behavior).
- Scope: owner-directed remediation of the independent 2026-12-21 REJECT audit (`docs/verification/independent-verification-2026-12-21.md`): complete live/complete verification for pending-order/CANCEL, selective/RISK FREE/trailing/auto-close exits, DD/risk overlay and account locks, multi-TF/toggle parity, themes/live-news visuals, screenshot/OBJECTS runtime, hotkey/persistence diagnostics, and live-discovered runtime/UI defects.
- Authorization: owner blanket authorization 2026-12-19 (`docs/verification/owner-authorization-2026-12-19.md`), owner explicit 2026-12-21 live-smoke/isolate/reload authorization and Q-010 owner-presence waiver (`docs/open-questions.md`, `specs/state.json`), and owner 2026-12-21 direction to complete live verification before release instead of deferring runtime gaps.
- Allowlist: `XAUUSD_l` only, `0.01`-`0.04` lots, own magic `990011` only, never touch magic-0/foreign positions or orders; flat before/after; clean up own pending orders and test state; pause on external interference.
- Sanitization: no account number, balance, initial-balance value, ticket, license data, credentials, raw log path or machine path appears here. Raw terminal/journal/capture files remain local and uncommitted. Exact templates use placeholders (`<pct>`, `<usd>`, `<loss>`, `<profit>`, `<ticket>`, `<price>`).

## Builds and merged remediation PRs

| PR | Merge commit | Area |
|---|---|---|
| #106 | `6a06176` | record 2026-12-21 audit rejection and owner remediation decisions |
| #107 | `4f54636` | pending BUY/SELL STOP geometry (FR-012/015) |
| #108 | `4c0a24b` | runtime state restore/save, panel/control sync, drag, theme, free-scroll wiring (FR-006/028/053/058/061) |
| #109 | `873403e` | high-risk confirmation before every SET; close/modify keep own magic and expected comments (FR-010/011) |
| #110 | `be4ab93` | FF News fetch on toggle, shared cache, retry without Alert/success refetch (FR-054) |
| #111 | `8894188` | independent multi-TF tool slots/sub-buttons and R-05 slot state keys (FR-035/037/040..043) |
| #112 | `6337cb6` | enable `CHART_EVENT_MOUSE_MOVE` so panel/DD drag works (FR-005/029) |
| #113 | `fa913f7` | `GlobalVariablesFlush()` on deinit and stale inactive-tool object cleanup (FR-006/058) |
| #114 | `9cf9058` | isolate clone panel zoom key from reference shared `ABF_PANELSCALE` (FR-006; Q-011) |
| #115 | `ac80e0f` | preserve full reference KEYS shortcut tooltip text in ON/OFF states (FR-057) |
| #116 | `ebcbca6` | first hide/show header z-order remediation (superseded by #117) |
| #117 | `b68904d` | recreate header controls last with click priority after panel renders; final hide/show/zoom fix (FR-004) |

Exit/order tests were run on the evolving clone builds after the relevant PRs merged; final UI/header/persistence/zoom checks were run after #114-#117. The final live run used the #117 panel/header implementation with one temporary debug Print that was removed before the committed build; final `b68904d` compiles `0 errors, 0 warnings`. Automated gates on final main: compile `0 errors, 0 warnings`; **152 pure + 23 process tests**; fixture parity **14 pairs / 0 diffs**; source policy **85 MQL5 files** clean; traceability/state/constitution/redaction-tree clean.

## Live findings and results

### Entry, pending orders, CANCEL and high-risk confirmation

- P.BUY/P.SELL line geometry after #107 placed valid-order stop geometry: BUY STOP `0.01 @ 3651.78 SL 3650.78 TP 3661.78` magic `990011`, comment `ABF-PendBuy#<suffix>`; SELL STOP `0.01 @ 3646.84 SL 3647.84 TP 3636.84`, comment `ABF-PendSell#<suffix>`.
- CANCEL removed all own pending orders (and no foreign/magic-0 orders) with exact template:
  `ABF Expert: 1 pending order(s) cancelled by the CANCEL button / its keyboard shortcut.`
- A SELL STOP `SL50` case filled `0.01 @ 3648.09` then hit its broker SL (`0.01 @ 3648.68`, broker comment `[sl 3648.65]`), ending flat.
- High-risk modal text observed exactly as the four-placeholder template:
  `This order risks <pct>% of your balance ($ <usd>) if SL is hit.` / `That is above your <threshold>% warning threshold.` / blank / `Open it anyway?`; buttons `&Yes`/`&No`; modal lines appear in Experts log as `Message` lines.
  `&No` sent no order; `&Yes` placed an own-magic `990011` pending order; the order was cancelled afterward.
- Final open/close/magic sweep: API history after #109 showed all post-#109 close deals carry magic `990011` with expected empty EA comment / broker `[sl ...]` comment. Account flat `0 positions / 0 orders` after cleanup.

### Exit management: selective close, RISK FREE, trailing/Profit Trail and auto-close

- **Selective close** (earlier build before later unrelated UI/runtime PRs): hedged BUY+SELL `0.01` pair; CLOSE PROFIT left the losing leg and logged `ABF Expert: closed 1 position(s) in profit, 1 left open.`; CLOSE LOSS closed remaining and logged `ABF Expert: closed 1 position(s) in loss, 0 left open.` Final flat `0/0`.
- **RISK FREE:** exact success template observed on an owned position:
  `ABF Expert: 1 position(s) set risk-free (SL moved to spread-safe breakeven).`
  Later same-market test emitted exact skip template when broker rejected a breakeven modify with `[Invalid stops]` (SL unchanged):
  `ABF Expert: 1 position(s) skipped - too close to market/broker stop level, or not owned by this EA.`
- **TRAIL STOP / PROFIT TRAIL:** on the updated build, PTRAIL ON alone (TRAIL OFF, threshold box `1`) did not move either leg until the BUY leg reached `+1.0` point (~30.1 s), then moved BUY SL `3639.39 -> 3641.90 -> 3641.91` while the losing SELL leg's SL stayed `3644.97` (Profit Trail gate verified). Earlier observation with TRAIL ON alone showed immediate favorable trailing even at a loss. With both toggles ON, CLOSE100 grayed both and logged exact:
  `ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.`
- **AUTO CLOSE R-ladder** (controlled `0.02` lots / `60%` run; see disclosures): BUY `0.02` entry `3652.54`, SL `3651.54`, TP `3662.54`. At `1R` a `0.01` partial closed at `3653.55` and SL moved to `3652.96` (break-even); remaining `0.01` later closed at break-even. Exact templates:
  `ABF Expert auto close: 60% x 1 level(s) -> 0.01 lots closed (ticket <ticket>)`
  `ABF Expert auto close: stop of ticket <ticket> moved to 3652.96 (break-even)`

### Drawdown overlay, Risk Guard, AUTO-CLOSE DD and PROFIT LIMIT

- **RISK GUARD** live with `riskpct=0.1`: SELL `0.01` entry `3645.63` closed in ~0.2 s at `3646.07`; close deal magic `990011`; exact template:
  `ABF Expert: risk guard closed ALL trades - total floating loss 1.76% of balance (limit 0.10%).`
- **AUTO-CLOSE DD** live trigger with limit `10%`: owned position closed; exact journal + Alert templates observed:
  `ABF Expert: daily loss 35.70% reached the 10.00% limit - all trades closed, new trades blocked until the next day.`
  `Alert: ABF Expert: daily loss limit reached (35.70%) - all trades closed, no new trades today.`
  SET while locked emitted exact:
  `ABF Expert: the order was NOT placed - the daily loss limit (AUTO-CLOSE DD 10.00%) has been reached - new trades are blocked until the next trading day.`
  Raising the limit to `90%` released the lock with exact:
  `ABF Expert: daily loss 35.86% is below the 90.00% limit - DD lock released.`
  Post-release SET reached the high-risk dialog (unblocked).
- **PROFIT LIMIT** live controlled trigger (see day-baseline disclosure) with `0.1%`: all owned trades closed; exact journal + Alert templates observed:
  `ABF Expert: daily profit 7.93% reached the 0.10% limit - all trades closed, new trades blocked until the next day.`
  `Alert: ABF Expert: daily profit limit reached (7.93%) - all trades closed, no new trades today.`
  `PPUI_BTN_PLIMIT` showed `LOCKED`, state/active styling; blocked SET emitted exact `... daily profit limit (PROFIT LIMIT 0.10%) has been reached ...` message. Raising the limit to `50%` released:
  `ABF Expert: daily profit is below the 50.00% limit - profit lock released.`
  Post-release SET reached the high-risk dialog.
- **FR-034 Daily/Max limit controls:** set both fields to `0.1` while displayed DD was below those thresholds; no lock/Alert/color change/block occurred; a pending BUY STOP `0.01` was accepted by the broker (risk modal confirmed Yes), verified own magic/price/SL/TP, then cancelled. Fields restored to `5.0`/`12.0`. This matches the reference observed no-enforcement semantics and persisted-control precedence.

### News, themes, multi-TF tools, OBJECTS and hotkeys

- **FF News live:** fresh fetch logged `ABF Expert: news loaded - 4 event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json`; feed had 49 events (`High 4`, `Medium 3`, `Low 32`, `Holiday 10`), clone plotted exactly 6 objects (`4 PP_NEWS_T_*` + `2 PP_NEWS_L_*`), proving High-only default filter. Cache written in reference format (8-byte timestamp + UTF-8 JSON at `Common/Files/ABF_news_cache.bin`). NEWS off removed all 6; NEWS on again logged `ABF Expert: news loaded - 4 event(s) plotted (shared cache, 0 min old).`; reattach/restart logged shared-cache ages (`6 min old` observed). No extra WebRequest URL used.
- **Themes live:** final clean dark/light captures kept object count `674` stable; Telegram tag color `6905434 -> 10195084 -> 6905434`; background/panel palette stayed light defaults. Earlier full-tool theme captures verified the 11 chart colors and active timeframe/tool object colors against `R-21-theme-palettes.tsv` (e.g. POC `14440985/16742697`, `POCH3 2954440/4462591`, `EMAH0` bg `24535/37375`, POC/FIB/TFC object colors, Telegram tag). Light baseline restored.
- **Independent multi-TF slots (#111):** live toggles verified independent slots and cleanup: `POC0` (2 objects) + `POCH0` slot1 (2) removed independently; `FIBO0` (16) + `FIBH1` slot2 (16); `TFC0` slot0 (90) + `TFC3` slot3 (90); `EMAH3` slot4 H1 (`ABFEMA_4_*`, 1505); all cleaned back to `674` objects. `TLINES+TLH1` produced one resistance line per enabled TF (`ABFTL_M1_`, `ABFTL_M15_`) plus the M1 row label in that snapshot; only slot 0 emits the on-chart row label (consistent with the reference all-tools `ABFTL` 12-object inference: two lines per TF plus M1 row labels), while same-tick higher-TF anchor parity was not independently compared.
- **OBJECTS runtime:** with POC/FIB/TFC active, `timeframes` toggled `2097151 -> 0 -> 2097151` for tool objects; panel/DD unchanged; `ABF_OBJ_BTN` background gray -> green -> gray; hidden state reset visible on reattach/restart.
- **Hotkeys live:** KEYS OFF ignored plain `D`; KEYS ON turned green, tooltip became `Keyboard shortcuts: ON (click to switch OFF)...` full shortcut-list text (fixed #115; OFF uses `OFF (click to switch ON)`); plain `D` toggled DIR SELL<->BUY without order; Shift+D ignored under default `InpHotkeyMod=3`; plain `P` toggled PROFIT TRAIL; plain `Q` toggled SCALP; no orders/positions; toggles/keys restored. Untested `InpHotkeyMod` values stay bounded per R-31.
- **SCALP/SOUND/KEYS buttons:** direct SCALP click toggled gray->green->gray; SOUND click toggled green->gray->green and persisted (see persistence); KEYS click toggled gray->green->gray with exact long OFF/ON tooltip.

### Persistence, drag, scroll, HIDE/SHOW and final UI fixes

- **Persistence live:** detach/reattach and graceful terminal restart restored all test fields (`SL123 TP456 QR2.5 TRAIL75 PTRAIL222 APART55 AUTOCLOSE90 PLIMIT1.2 RISKPCT4.4 DD7.7/15.5 INITBAL2000.00 SIZE0.75`), `%RISK` size mode, `DIR BUY`, all test toggles, tool slots `POC/POCH3/FIBO/FIBH1/TFC1/BOS/NEWS` (with 6 news objects), panel offset `(21,23)`, zoom `284x622`, collapsed section 1; OBJECTS reset visible/gray; news replotted from shared cache; flat `0/0`. A force-killed terminal earlier lost unsaved state; #113 adds `GlobalVariablesFlush()` and graceful restart persistence was then verified.
- **Drag/free scroll:** after #112, panel drag shifted BG `-1,8 -> 26,26`; DD drag shifted DDH `1442,819 -> 1402,789` (all DD objects shifted, panel unaffected); DD offset session-only and reset on baseline, panel drag offset persisted across restart. FREE ON set `scalefix=1`, `fixed_min=1`, `fixed_max=6000`; PageUp moved visible range to prior data and `autoscroll 1->0`; End returned current range and `autoscroll 0->1`.
- **Hide/show and panel header fix (#116/#117):** live hide/show first exposed a clone bug: recreated `PPUI_BG`/`PPUI_HEAD` backgrounds covered the four header controls (`ABF_OBJ_BTN`, `ABF_SHIFTMARK`, `ABF_TELEGRAM_TAG`, `ABF_TOGGLE_BTN`), making OBJECTS/HIDE PANEL invisible/unclickable after show/zoom renders. Final #117 `PanelRender` recreates the four header controls last and gives non-rectangle controls higher click priority. Final live verification on the updated build: HIDE removed the panel body leaving the four headers + DD overlay (`SHOW PANEL` label), SHOW restored full panel; `674` objects; header controls visible/clickable; zoom `-` to level 1 `284x727` and `+` back `312x785` preserved visible header controls; no orders/alerts. Final capture showed clone `674` objects, BG `312x785`, header controls with click priority `100`, SOUND green, no setup, no temporary test objects.
- **Zoom key isolation (#114) and Q-011:** the clone previously wrote its `0..5` zoom index to the reference shared `ABF_PANELSCALE` key; the recorded reference baseline had `ABF_PANELSCALE=90.0000`. Clone now persists zoom in account-scoped `ABF_<symbol>_<account>_panelzoom`; reference `ABF_PANELSCALE` was restored to `90.0000` with the other 92 reference `XAUUSD_l` baseline keys recorded in the local baseline snapshot. Reference panel shape stayed `170x436` at both `0.0` and `90.0` on reattach, so the exact reference zoom trigger was not established from that key alone; only the key-isolation and restoration facts are claimed.

## Controlled-test disclosures, residuals and non-claims

1. **PROFIT LIMIT day-baseline setup:** a temporary local MQL script set the account day baseline so displayed daily profit exceeded the panel threshold; original day-baseline keys were backed up and restored afterward. The script and temporary files were deleted; no repo script exists. This is test setup only and does not claim a market-generated daily profit move.
2. **Auto-close R-ladder sizing:** the clone live run used `0.02` lots at `60%` (partial `0.01`, break-even stop) because available sizing/account balance was lower after test losses. Reference fixtures C260/C261 prove `0.04` lots at `45%` and level-1/level-2 behavior; clone level-2 partial closure was **not** re-exercised live on this run and remains a bounded verification residual, not a claimed live-verified case.
3. **Build/time provenance:** selective close, earlier trailing/risk-free success, auto-close, and earlier multi-TF captures were executed on earlier same-day clone builds before some later unrelated PRs; final #114-#117 UI/persistence/header/zoom fixes were verified on the final sequence. All tests were on the same implementation tree after their relevant PR merged; no claim is made that every exit case was re-run again after #117.
4. **Quick-RR capture timing:** the later MARKET setup run verified button highlight, lock toggle/persistence and re-lock recomputation; because live ticks moved during the multi-second capture dump, some captured R:R labels drifted from the click-time target (the click-time formula was snapshotted at 1.00/2.00 on stable captures); the earlier controlled R-11 reference fixture remains the exact anchor. No order was sent.
5. **FR-034 no-enforcement** was verified by a live accepted-and-cancelled pending order at low Daily/Max thresholds (`0.1`/`0.1`) with no block; this matches reference R-32 and is not extended to hypothetical untested DD enforcement paths.
6. **Reference restoration scope:** final baseline state keys for reference `XAUUSD_l` and `ABF_PANELSCALE` were restored from the recorded baseline snapshot; no reference trading/alerts were triggered during final clone verification. No claim is made about exact reference visual zoom encoding beyond Q-011.
7. **Other bounded residuals unchanged:** R-25 trendline tolerance/selection, RSI recency/scale label, FVG/IFVG score/filter/DASH, OB score/grade/selection, supply/demand lookback, key-level MN1/future D1, untested hotkey modifier values, R-36 owner-layout caveat, and untested `InpHotkeyMod` values remain as recorded in feature specs/matrix and are not promoted to parity claims.

## Cleanup and final baseline

- Final live check via MT5 API and terminal logs: **0 positions / 0 orders**, trading allowed, no open dialogs/alerts.
- Clone baseline restored: `674` objects, `PPUI_BG 312x785`, header controls visible/clickable, panel fields `SL100 TP1000 QR2.0 TRAIL150 PTRAIL300 APART45 AUTOCLOSE4.8 PLIMIT0.5 RISKPCT3.0 DD5/12 SIZE0.01 DIR SELL`, SOUND green, KEYS OFF, tools off, setup empty, no temporary test objects (`ABFZTEST_*` removed), final `FINAL-AFTER-FIXES` capture verified.
- Journal counts restored: **48 PNG / 51 files**; no raw captures, temporary state files or test scripts remain in the terminal folder.
- Temporary local helper scripts/files removed (`ABFRefScale.mq5/.ex5`, globals dump, day-control/chart-info temp files); local raw logs/captures remain uncommitted.
- Release status remains `unreleased`; **no `v1.0.0` tag**. Next gates: update sanitized evidence/state/docs/traceability packets, fresh independent non-implementer re-audit on the updated main, final release-commit CI green, and only then owner/release closure.
