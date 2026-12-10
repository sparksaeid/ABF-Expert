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
