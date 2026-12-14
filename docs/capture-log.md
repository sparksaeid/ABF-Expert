# Capture Log

Sanitized session summaries. Raw captures live in the private evidence
vault outside Git (`ABF-Expert-Evidence\`); nothing here contains account,
balance, ticket, or license data.

## CAP-CALIB-20261210 — calibration smoke test (2026-12-10)

Goal: prove the capture pipeline end to end (dump script -> object CSV ->
GUI click -> verification dump) before any formal Phase A capture.

- Environment as found: MT5 build 6380, chart `XAUUSD_l` M1, terminal
  maximized 1920x1080 @ 100% DPI. Navigator / Market Watch / Toolbox were
  visible and many chart tabs were open (freeze deviations, see below).
- Reference expert already attached; panel state as persisted from prior
  use (not a fresh default preset). One automated-feature toggle
  (PROFIT LIMIT) was armed in the panel; no positions were open, so it
  stayed inert.
- Baseline dump via `AbfCaptureScript`: 376 chart objects, plus bar CSVs
  (5000 bars x M1/M5/M15/M30/H1), chartinfo and chart screenshot.
  `chartinfo`: terminal_trade_allowed=1, account_trade_allowed=1,
  positions_total=0, orders_total=0.
- Panel geometry sample (dump): `PPUI_BG` at (-1, 8) size 312x800;
  OBJECTS button `ABF_OBJ_BTN` at (175, 10) size 66x24. All button
  geometries and tooltips are in the dump's `tooltip`/`text` columns.
- Calibration click: OBJECTS button center at screen (417, 92), derived
  from chart-window rect (197, 41, 1733x880) plus panel offset estimated
  from `PPUI_BG`. Result verified by dump diff: only the OBJECTS row
  changed (color/state), plus the license-countdown text rolling over one
  minute. Positions/orders remained 0. Clicked again to restore.
- Evidence: 16 files in private vault `CAP-CALIB-20261210\`
  (`CAP-CALIB-baseline\`, `CAP-CALIB-after-objects1\`).

Deviations from the frozen environment (protocol section 3), to fix before
the formal Phase A baseline: side panels visible, extra chart tabs open,
panel state not reset to the default preset, AlgoTrading was already ON as
found (formal sessions must record and gate this explicitly, section 6).

Result: capture + GUI automation loop proven. Formal Phase A (frozen
environment, default preset) is next.

## CAP-20261210-001 — Phase A freeze + baseline C001 (2026-12-10)

Same terminal/chart as above. Steps executed under owner supervision:

- Closed all extra chart tabs (tester leftovers and one H1 chart); only
  `XAUUSD_l` M1 remains.
- Hid Market Watch (Ctrl+M) and Toolbox (Ctrl+T). Navigator stays visible
  (needed to run the capture script; `ChartScreenShot` is unaffected).
- Saved the attach-time inputs from Expert Properties as preset
  `CAP-20261210-asfound.set` (3704 bytes, in the private vault; SHA-256 in
  the vault manifest). Note: with the Persian keyboard layout active the
  typed filename was garbled; renamed cleanly from the shell afterwards.
  Future dialog typing should use clipboard paste (Ctrl+V) instead of
  synthetic keystrokes.
- Removed the reference expert (Experts dialog) and re-attached it fresh
  from the Navigator. Finding: the panel objects remain on the chart after
  removal, and on re-attach the expert restores the previous panel state
  (field values and armed toggles) from terminal global variables — a
  fresh attach is therefore **not** a return to compiled panel defaults.
- Baseline capture `CAP-20261210-001-C001` via the capture script:
  376 objects, bar CSVs for M1/M5/M15/M30/H1 (5000 bars each), chart
  screenshot, chartinfo with positions_total=0 and orders_total=0,
  terminal_trade_allowed=1, account_trade_allowed=1 (AlgoTrading was ON as
  found; the OFF state's tool responsiveness is a separate later test).
- Evidence in private vault `CAP-20261210-001\` (baseline-C001\, presets\,
  manifest.json with SHA-256 of every file).

Result: frozen Phase A baseline recorded. Next: Phase A panel experiments
(section collapse/expand, zoom steps, OBJECTS/HIDE PANEL, shortcuts
button), one variable at a time, each verified by dump diff.

### Phase A panel experiments C002–C024 (2026-12-10, same session)

Each experiment: one GUI action -> capture script dump -> positions/orders
verified 0 -> dump diff vs previous state. All artifacts in the vault
session folder; the vault manifest lists every capture with hashes.

- **OBJECTS** (C002/C003): only the OBJECTS button row changes.
- **Sections** (C004–C007): `- ALL` collapses all (panel objects 142->31,
  background height 800->193; section contents are *deleted*, not hidden).
  `+ ALL` restores byte-identical geometry. Collapsing SIZE alone removes
  its 27 objects and shifts everything below up; its header stays put.
- **Zoom** (C008–C011): `-` steps the whole panel through discrete scales
  (background 312x800 -> 284x727 -> 256x654, fonts shrink with it); `+`
  walks back through the same sizes to an exact restore.
- **HIDE PANEL** (C012/C013): panel objects are removed (142->8), leaving
  OBJECTS + SHOW PANEL buttons; SHOW PANEL restores exactly.
- **KEYS** (C014/C015): only the button state changes — tooltip texts are
  generated once at build time and still say shortcuts are OFF.
- **FREE SCROLL** (C016/C017): toggles chart Scale Fix with the input
  min/max (1 / 6000), visibly squashing the price axis; button state only
  changes in the object dump.
- **SOUND** (C018/C019): button state only.
- **Panel drag** (C020–C024): dragging the title moves every panel object
  by the drag delta (anchor stays top-left). The down-drag crossed the
  SIZE header and also collapsed it (flagged two-variable capture).
  Small/fast drags lose their last steps in MT5 mouse-move events; a slow
  staged drag restored the exact baseline position (-1, 8).
- One transient: in C007 the TRAIL STOP button text was blank in the dump
  (redraw timing); it was back in C008.

Privacy note: raw dumps also contain `autotrade*` on-chart history label
objects from the reference account's past trades (ticket ids, prices,
profits). These must be stripped before any external sharing; the vault
manifest carries this redaction note.

Phase A panel experiments complete. Next: Phase B chart tools, isolated,
one tool at a time (baseline OFF -> ON -> OFF per tool).

## CAP-20261210-002 — Phase B chart tools C025–C097 (2026-12-10, paused)

Per tool: toggle ON -> capture -> toggle OFF -> capture (dump diff vs the
C024 baseline must return to ~zero, license-countdown text aside).
Multi-timeframe tools were captured for the group button (current
timeframe) and each M5/M15/M30/H1 sub-button. All evidence in the private
vault session folder with a manifest (73 captures, SHA-256 per file).

Completed and verified clean ON/OFF cycles: Trendlines (group/M5/M15/M30/
H1: 2 lines + touch-count row labels), EMA (group = 5 periods as segment
objects, 1888 chart objects total; sub-buttons draw only EMA1 of that
timeframe), Fibonacci (7 levels + texts + legend, golden zone), POC
(single line + label), Candles (group label is not a button — clicking it
is a no-op; sub-buttons draw 30 higher-TF candles x 3 objects), FVG
(M5-based `FVGQS_` objects), IFVG, BOS/CHOCH (shared `ABFSTR_` pool split
by index), Order Block (`FM_OB_MT5_` zones with MID/TEXT).

No-draw observations: RSI 3-Push drew nothing (button toggles only; no
divergence found in this data / RSI window input is off). KEY LEVELS
button toggles (with lag) but drew no line objects in this context.
SESSIONS never drew session bands despite repeated clicks/waits.
ICHIMOKU button state changed only in this attempt (no cloud/lines drawn).

Toggle lag quirk (bottom panel rows): SUPPLY/DEMAND, CANDLE TIMER,
KEY LEVELS and SESSIONS respond laggy/inconsistently to synthetic clicks —
extra clicks and 65–70 s waits were sometimes needed, and the first
CANDLE TIMER click turned SUPPLY/DEMAND on instead (C089), the second
turned the timer on (C090, relabeled), the third turned it off (C091
clean). Long mouse holds (450–700 ms) worked more reliably than the
default 90 ms clicks for these buttons.

Safety incident: from C093 onward the shared live account shows external
activity (2 positions, orders fluctuating 0/2) — not caused by our clicks
(no trade controls were ever clicked; verified by screenshots and dump
diffs). During the LEVELS attempts the persisted PROFIT LIMIT toggle
fired its daily-profit alert once (no positions existed then) and the
chart view scrolled to the series start once (restored with End). GUI
automation was paused at C097 pending the owner's decision; CANDLE TIMER
is still ON in the panel, everything else tool-wise is off.

Remaining for Phase B completion: SESSIONS/ICHIMOKU successful ON captures
(retry with long-hold clicks + waits or manual clicks), final restore
capture (timer off, diff vs C024 ~zero), then input-variation captures per
tool under named presets.

### Phase B retries after terminal restart (C098–C108)

The owner restarted MT5 after expert lag. Persisted tool states
(ICHIMOKU, SESSIONS, KEY LEVELS, CANDLE TIMER on) rendered after restart;
C098 captures that all-on state (652 `ABFICH_` objects; SESSIONS/LEVELS
drew no objects on M1 in that state). Panel geometry had shifted (zoom -1
step, OBJECTS hidden, panel offset) and was restored stepwise: OBJECTS
visible (C100), zoom `+` back to 312x800 (C101), panel dragged back to
(-1, 8) (C108). Retries with long-hold clicks (450–700 ms) worked where
90 ms clicks were swallowed:

- **ICHIMOKU** on (C102: the same 652 `ABFICH_` segment objects isolated),
  off (C103 clean).
- **SESSIONS** on (C104: 39 `PP_SESS_<day>_<idx>` rectangles; the mint
  chart tint is those rectangles), off (C105 clean).
- **RSI 3-Push** retry on (C106: 3 `PP_RSIDIV_BULL_` objects — L1/L2/LBL),
  off (C107 clean). The earlier no-draw result was a swallowed click /
  lag, not absence of the feature.
- **KEY LEVELS**: still no line objects on M1 in any capture (button
  toggles with lag; C092/C099). On the H1 chart after restart, dashed
  level lines with `Asia L` / `NY L | PDL` labels were visible in
  screenshots but no dump was captured there (menu switching lagged);
  retry in the input-variation session.
- CANDLE TIMER was left ON from the C090 lag episode; it is off in the
  final state (C103–C108 buttons grey, no `DDH_CTIMER`).
- Final restore C108 vs Phase A baseline C024: panel geometry identical
  (-1, 8, 312x800); remaining diffs are the absent zero-size `PP_RGRID_*`/
  `PP_ZONE_*`/`PP_PFLOCK` objects, PROFIT LIMIT now latched `LOCKED`
  (fired during the session), DD overlay values, license countdown text
  and the scroll-shift mark position.
- External account activity appeared intermittently from C093 onward
  (positions 0–3, orders 0–2 in chartinfo; shared live account, employer
  trading) — never caused by our clicks (no trade controls clicked).
  Repeated PROFIT LIMIT alerts fired during volatile gold moves and were
  dismissed with the dialog Close button.

Phase B default-input captures complete (C025–C108, 84 captures in the
vault manifest). Next: input-variation captures per tool under named
presets, then Phase C (themes/news/screenshot), then the Phase D trading
protocol amendment.

### Phase B input variations + Phase C (C109–C132, 2026-12-10/11)

Input edits were made in the Expert Properties dialog (clipboard paste;
the Persian keyboard layout garbles synthetic keystrokes), each restored
to its default after capture:

- **EMA** `InpEMA1` 20->50 (C109/C110): box + line labels show 50.
- **Fibonacci** `InpFibExtendBars` 25->100 (C111/C112): level lines extend
  to ~100 bars past the swing end.
- **Candles** `InpTFCandleCount` 30->10 (C113/C114): 10 candles (30
  objects) instead of 30.
- **POC** `InpPOCBars` 100->300 (C115/C116): POC price moves to the
  300-bar volume peak.
- **Trendlines** `InpTLShowTouches` true->false (C117/C118): lines only,
  no touch-count row labels (2 objects vs 4).
- **Sessions** `InpTokyoOpen` 9->7 (C119/C120): session rectangles shift.
- **Ichimoku** `InpIchiTenkan` 9->20 (C121/C122): cloud/lines change.
- **KEY LEVELS on H1** (C130/C131): 5 dashed level lines + labels
  (`ABFKL_L_*`/`ABFKL_T_*`; PDH/NY H/Lon H/Lon L/PDL family). On M1 the
  same toggle draws no objects (C092/C099) — levels are outside the
  visible price range there, but no objects are created either.

Phase C:

- **TV Dark** (C123): chart colors recorded in chartinfo (background
  2234131, up 10135078, down 5264367, grid 2957854, ...).
- **TV Light** (C124) and back (C125): the pre-existing default chart
  colors are exactly the TV Light set (verified equal in chartinfo).
- **FF News** (C126–C128): with the URL not allowlisted, the expert logs
  `news WebRequest failed (error 4014)` every ~5 minutes and names the
  expected URL. After adding `https://nfs.faireconomy.media` in
  Tools > Options > Expert Advisors, the next fetch succeeded:
  `news loaded - 23 event(s) plotted from
  https://nfs.faireconomy.media/ff_calendar_thisweek.json` and 36
  `PP_NEWS_*` objects were drawn. The endpoint exception is closed.
- **Screenshot button** (C129): four long-hold clicks produced no file
  and no journal line in this session (an older reference screenshot
  exists in the terminal Files folder from a previous session, not
  captured by us). Retry with a manual click.
- Final restore C132 on M1: diff vs C108 is only DD overlay values,
  license countdown text and the scroll-shift mark. Panel geometry
  identical (-1, 8, 312x800). External positions/orders fluctuated
  during the session (shared live account); none were caused by our
  clicks (no trade controls clicked).

Dataset status: Phase A complete, Phase B default + variations complete
for the tools above (tools without inputs — FVG/IFVG/BOS/CHOCH/OB/RSI/
SUPPLY-DEMAND/CANDLE TIMER — have default captures only; context
variations on other timeframes/symbols remain), Phase C complete except
the Screenshot file. Phase D (trading) is not captured yet and needs its
own protocol amendment with the owner present.

### Phase D (weekend session, C133–C141, 2026-12-12)

Authorized by the owner (protocol amendment above). Saturday — the gold
market is closed, which shaped the session:

- Pre-state (C133): 1 external (employer) position, 0 orders; our panel
  state untouched by it. SCREENSHOT toggle is ON (journal semantics from
  its tooltip: screenshot at every ENTRY and EXIT into
  `MQL5\Files\ABF_Journal` — hence no file when merely toggling it).
- **P.BUY setup** (C134): entry/SL/TP lines, R-grid labels, RR label and
  zones drawn; MARKET button state changes with the mode.
- **Line drag** (C135): dragging the SL line moves its price and updates
  the RR label; the SL edit box still shows the typed value (100), i.e.
  drag does not rewrite the edit box.
- **Edit box** (C136): typing 200 into SL updates the box but does not
  move the already-drawn line (applies to future setups).
- **SET pending** (C137): broker rejects with retcode 10018
  "market closed" (journal + Alert captured); setup lines remain.
- **Setup cancel** (C138): clicking P.BUY again removes all setup lines;
  the edited SL value (200) persists in the panel.
- **MARKET mode** (C139–C140): SL/TP lines + PFLOCK around live price;
  SET market attempt fails identically (10018, journal saved).
- **Final restore** (C141): SL edit back to 100; diff vs pre-state is
  only the MARKET button state, DD/license texts. Positions/orders back
  at pre-test counts (1 external position, 0 orders) throughout — no
  expert-magic order was ever placed (market closed).

Deferred to the next open-market session (`OPEN`): successful pending
placement + cancel, market entry, entry/exit screenshot files, RISK
FREE, TRAIL STOP/PROFIT TRAIL dynamics, AUTO CLOSE ladder, partial
closes, SCALP DRAG live drag, dialog flows (high-risk warning), and
drawdown/profit-limit/RISK GUARD live triggers on the test position.

Tooltips: the dump's `tooltip` column holds every object's tooltip
(103 objects in C132), including edit-field tooltips that only appear
on hover over the input box in the UI (e.g. `PPUI_EDIT_SL`,
`PPUI_EDIT_PLIMIT`) — dataset-complete without hover tours.

Redacted dataset copy regenerated after C141
(`ABF-Expert-Evidence-Redacted`, verification clean).

### Phase D open-market session (C142–C154, 2026-12-12/14)

Monday open-market trading captures (LOT 0.04 for the market tests,
SL/TP edits restored afterwards; every test cleaned up and verified):

- Pre-state C142: 1 external position. PROFIT LIMIT was latched LOCKED
  (daily profit over the limit) — toggled off for the tests (C143),
  back on at the end (re-latched immediately, C154 final restore diff
  vs C142 is only DD/license/shiftmark texts).
- **Pending BUY STOP** (C144/C145): setup lines at ask+SL distance;
  SET filled immediately because price was already above entry in the
  volatile open; SL hit ~17 s later. Journal screenshots copied:
  `ENTRY_BUY` and `EXIT_LOSS` PNGs (naming
  `<Symbol>_<TF>_<YYYYMMDD_HHMMSS>_ENTRY|EXIT_<SIDE|WIN|LOSS>_<ticket>.png`).
- **MARKET BUY** (C148): filled, SL hit ~68 s later (EXIT_LOSS).
- **RISK FREE** click after that SL close (C149) was a no-op state; the
  Experts journal shows earlier risk-free/modify attempts on the
  external position being skipped as not owned / too close to market —
  the expert filters by its own magic.
- **High-Risk Warning dialog** (C150 entry): with SL 500 at 0.04 lot the
  order risks 2.32% > 2.00% threshold; SET blocks on a Yes/No dialog
  (`Open it anyway?`). Yes proceeded.
- **MARKET SELL + AUTO CLOSE/TRAIL STOP on** (C150/C151): price ran to
  TP (1000 pt) in ~3 min; journal: `trade closed - Trail Stop and
  Profit Trail switched OFF` + EXIT_WIN screenshot. No trail/auto-close
  modify lines were observed before TP, so trailing dynamics and the
  at-R partial ladder remain `OPEN` (needs a slower tape or wider TP).
- **Partial + full close** (C152/C153, SL 500 / TP 3000): 50% button
  closed half (`closed 50% on 1 position(s)`, EXIT_LOSS screenshot for
  the partial), 100% button closed the remainder (`closed 100%`,
  EXIT_LOSS screenshot). Entry/exit screenshots copied to the vault.
- Restore (C154): LOT 0.01, SL 100, TP 1000, AUTO CLOSE off, PROFIT
  LIMIT on/locked — diff vs C142 prestate is only DD/license/
  shiftmark texts. No expert-magic order/position remains; external
  activity on the shared account fluctuated independently throughout.

Deferred `OPEN` from Phase D: pending-order rest-and-cancel (filled
immediately here), trailing-stop step dynamics, AUTO CLOSE at-R ladder
with partials, CLOSE PROFIT/LOSS selective behavior with mixed
win/loss positions, SCALP DRAG live drag, and PROFIT LIMIT / RISK GUARD
/ DD-auto-close live triggers on the test position (their locked/alert
states and tooltips are captured; live trigger timing needs a dedicated
session). Redacted dataset regenerated after C154 (verification clean).

### Phase D completion cycles (C155–C166, 2026-12-14)

Continued until the dataset was complete, per owner instruction:

- **Mixed hedge pair** (C155/C156): MARKET BUY + MARKET SELL (0.01,
  SL 1000 / TP 3000). After price separated them (BUY losing, SELL
  winning): CLOSE PROFIT first closed 0 (none in profit at click
  instant, journal `closed 0 position(s) in profit, 2 left open`),
  then after SELL turned profitable closed exactly the SELL
  (`closed 1 position(s) in profit, 1 left open`, C158). CLOSE LOSS
  then closed the BUY loser (C159, journal `closed 1 position(s) in
  loss`). Selective-close semantics proven live.
- **AUTO CLOSE ladder level 1** (C160/C161): with AUTO CLOSE on (45%)
  and TRAIL STOP on, a SELL 0.04 (SL 500/TP 10000) auto-closed at 1R:
  journal `auto close: 45% x 1 level(s) -> 0.01 lots closed` (45% of
  0.04 rounds down to the 0.01 step), partial EXIT_WIN screenshot,
  remainder later exited with `trade closed - Trail Stop and Profit
  Trail switched OFF` + EXIT_WIN. No CTrade modify lines for trail
  steps appear in the Experts log, so step-by-step SL trailing is
  evidenced by the profit-locked exit, not per-step logs (`OPEN` for
  exact trail step cadence). Level 2+ of the ladder not observed.
- **RISK FREE**: journal shows `1 position(s) set risk-free (SL moved
  to spread-safe breakeven)` in the messy multi-position window and
  `skipped - too close to market/broker stop level` when clicked right
  at entry (BE level inside stop distance). Clean single-position RF
  timing remains partially `OPEN`.
- **SCALP DRAG** (C162/C163): two chart drags placed two resting
  pending orders (orders_total=2, no PP_LINE objects — broker-side
  pendings with the Quick comment family); CANCEL removed both
  (journal `2 pending order(s) cancelled by the CANCEL button`).
- **Restore** (C164/C166): SL 100 / TP 1000 / LOT 0.01, AUTO CLOSE off,
  PROFIT LIMIT on (re-latched LOCKED), DIR SELL. Final diff vs the
  C146 prestate is only DD/license texts and the DIR button state bit.
  Positions/orders 0 at the end; no expert-magic order remains.

Phase D is complete except the noted `OPEN` dynamics (trail step
cadence, auto-close levels 2+, clean RF timing, live DD/RISK GUARD
triggers on a test position). Redacted dataset regenerated after C166
(verification clean).
