# Capture Protocol v1 — ABF Expert Reference Dataset

Status: DRAFT for owner review. No capture session is authorized by this
document alone; each session runs under the safety gates in section 6.

## 1. Purpose

Build a clean, reproducible evidence dataset from the licensed reference
expert (ABF_Expert_96, account-bound) so that the clone can be implemented
against recorded behavior instead of guessed behavior. This protocol covers
**non-trading captures only** (panel inventory and chart tools). Trading
behavior captures require a separate protocol amendment and explicit owner
authorization per session (section 8).

Starting point is zero: no code, document, compiled binary, or screenshot
from the previous attempt is inherited. Anything the dataset needs from the
reference is re-captured under this protocol.

## 2. Principles

1. **Evidence before interpretation.** Captures record raw facts (object
   dumps, bar series, screenshots, logs). Algorithm hypotheses live in
   separate analysis dossiers and must cite capture IDs.
2. **One variable at a time.** Each capture changes exactly one thing
   relative to its baseline (one toggle, one input, one timeframe button).
3. **Append-only.** Capture files are never overwritten. Corrections are new
   captures with a note in the session manifest.
4. **No invention.** Anything not observable in the dataset is recorded as
   `OPEN-xxx` in the coverage matrix. It is never filled in with a
   "standard" definition.
5. **Safety first.** The reference runs on a live account. Non-trading
   captures must be provably non-trading (section 6) before any automation
   runs.

## 3. Environment freeze

Every session records and fixes:

| Item | Rule |
|---|---|
| Terminal | MT5 build recorded by the capture tool; single instance, maximized |
| Screen | 1920x1080, 100% DPI (recorded; a change aborts the session) |
| Layout | One chart visible; Navigator, Market Watch, Toolbox hidden |
| Chart | Symbol `XAUUSD_l`, timeframe per session plan; template recorded |
| Expert | Reference expert attached once, default preset saved as `.set` |
| Preset | SHA-256 recorded in the manifest; variations get named presets |
| AlgoTrading | Terminal state recorded; must be OFF (section 6) |
| Market state | Recorded (open/closed) from chartinfo |

The expert binary itself is never hashed or copied into evidence storage;
its filename is recorded with the account suffix redacted
(`ABF_Expert_96_<account>.ex5`).

## 4. Capture tool (to be written from scratch, next step)

A small capture EA runs on a separate, harmless chart (its own chart must
never carry the reference expert). It serves one target chart ID (the
reference chart) and writes into `MQL5\Files\ABF_Capture\<session_id>\`.

Triggering: the EA polls on a 100 ms timer for a trigger file
`ABF_Capture\trigger_<seq>.txt` in the common Files folder. The GUI
automation creates the file, then waits for `done_<seq>.txt`. A one-shot
Script version of the same dump logic is kept as a manual fallback. If the
file trigger does not work, the operator may control the mouse directly:
attach the capture EA by dragging it from the Navigator, and run the Script
version by double-clicking it in the Navigator. Mouse fallback changes
nothing about the safety gates in section 6.

Per trigger, the tool writes one capture set:

- `objects.csv` — every object on the target chart: sequence, name, type,
  anchor corner, X/Y distance, X/Y size, time/price anchors 1 and 2,
  color, background color, style, width, font, font size, text, tooltip,
  hidden flag, Z-order, back flag, selectable, state (OBJPROP_STATE).
- `bars_<TF>.csv` per required timeframe (current chart TF, M5, M15, M30,
  H1): time, open, high, low, close, tick volume, spread, real volume,
  requested as 5000 bars from the latest bar.
- `chartinfo.txt` — terminal build, symbol, period, digits, point, spread;
  chart visible time range; counts of open positions and pending orders
  on the account (counts only, no tickets, no account data); terminal and
  account trade-allowed booleans; number of experts on the target chart.
- `<capture_id>.png` — `ChartScreenShot` of the target chart, 1920x1080.

## 5. GUI automation

UI Automation cannot see the expert panel (it is drawn on the chart
canvas), so toggling is done with Win32 mouse input (`SendInput` /
`SetCursorPos`) at computed coordinates:

1. Focus the terminal window and the target chart.
2. Read panel button rectangles from the latest `objects.csv`
   (X/Y distance and size + anchor corner).
3. Click point = chart-client screen origin + button center. The origin is
   calibrated once per session on a harmless control (theme button or
   section collapse): predicted point -> click -> verify from the next
   dump that exactly the intended object's state/background changed and
   nothing else. The learned offset is stored in the session manifest.
4. Wait the settle time (default 1 s; 3 s for heavy tools; recorded per
   action), then trigger a capture.
5. Verify: positions/orders counts unchanged, target object state changed
   as intended. Any mismatch aborts the session (section 6).

Keyboard hotkeys, where the reference supports them, are sent with Win32
keyboard input after focusing the chart. Tool buttons that are click-only
are never simulated by hotkey.

An abort is always available: moving the mouse to the top-left corner of
the screen or pressing Esc stops the automation run immediately.

## 6. Safety gates (GO / NO-GO)

Before the first action of every session, all must hold:

- [ ] Terminal AlgoTrading state is recorded in `chartinfo.txt`. Captures
      start with AlgoTrading OFF. If the reference tools do not respond in
      that state, the operator may turn AlgoTrading ON (owner decision,
      2026-12-10) only after all of the following hold:
      - Every chart other than the reference chart and the capture chart
        is closed, or its experts are provably unable to trade; only the
        reference expert and the capture tool remain active.
      - A baseline capture exists and a fresh panel screenshot/dump has
        been reviewed: the reference automated features (trailing stops,
        auto-close, risk guard, profit limit, drawdown auto-close) are
        visibly OFF.
      - Positions/orders counts are recorded immediately before enabling.
      - The no-click list below still applies in full: enabling
        AlgoTrading never authorizes clicking any trade control.
      - AlgoTrading is turned OFF again at the end of the session and the
        final state recorded.
      If the tools still do not respond with AlgoTrading ON under these
      conditions, STOP the session and preserve the evidence.
- [ ] Baseline capture exists; positions/orders counts recorded.
- [ ] Click target list for this session approved; **no-click list** always
      includes every trade-entry and trade-exit control (BUY, SELL, SET,
      P.BUY, P.SELL, MARKET, CANCEL, CLOSE *, partials, TRAIL *, RISK
      FREE, AUTO CLOSE, SCALP DRAG).
- [ ] The owner is present for the first-ever calibration session.
  Automation takes over the mouse; it runs only when the owner is away
  from the machine and has been notified.
- [ ] Screen is 1920x1080 at 100% DPI; terminal maximized; single chart.

During the session, after every action: positions/orders counts must be
unchanged. Any change, any unexpected object-state change, or any dialog
appearance aborts the run, preserves all files, and requires owner review
before continuing. On the live account, captures may run with pre-existing
positions/orders from other activity only if the counts stay identical for
the whole session; the manifest must say so explicitly.

## 7. Session and capture naming

- Session: `CAP-YYYYMMDD-NNN` (one terminal session, one environment).
- Capture: `<session>-C###`, strictly increasing, never reused.
- Files per capture carry the capture ID; the manifest (`manifest.json`)
  lists every action, its before/after captures, predicted click point,
  settle time, verification result, and SHA-256 of every output file.
- Journal excerpts: the operator copies the relevant Experts-journal lines
  for the session window into the session folder (account data redacted
  before storage).

Manifest minimum fields: protocol version, session id, terminal build,
broker/server names, chart symbol/timeframe, preset file + SHA-256, screen
and DPI, terminal window rectangle, calibration offset, AlgoTrading state,
positions/orders before and after, market open/closed, action list,
capture list with hashes, exceptions encountered.

## 8. Capture phases

### Phase A — Panel inventory (no trading controls clicked) — DONE 2026-12-10

Fresh attach with the as-found preset; baseline capture C001. Then, one
variable at a time (C002–C024, see capture log): every control's geometry,
colors, fonts and tooltip (from the dump); section collapse/expand
(`- ALL`/`+ ALL` and the SIZE header); panel zoom steps (`-`/`+` through
312x800 -> 284x727 -> 256x654 and back); OBJECTS and HIDE PANEL buttons;
keyboard-shortcuts, sound and free-scroll toggles; panel drag by title.
The license line is recorded as-is in the reference dump; the clone design
removes that row entirely by owner decision (title, OBJECTS and HIDE PANEL
remain). Deferred Phase A items: DD-overlay drag, global-variable reset
behavior, AlgoTrading-OFF responsiveness test.

### Phase B — Chart tools, isolated — default inputs DONE 2026-12-10 (C025–C108)

For each tool (trendlines, EMA, Fibonacci, POC, candles, FVG, IFVG, BOS,
CHOCH, order block, RSI 3-push divergence, supply/demand, candle timer,
key levels, sessions, Ichimoku): baseline OFF capture -> toggle ON (group
button or timeframe sub-button as applicable) -> settle -> capture -> toggle
OFF -> capture. Minimum per tool: one isolated capture, one capture with a
changed input (named preset), one capture in a different market context
(different visible range/symbol/timeframe). The bars CSVs anchor the
algorithm; the visible range anchors screenshot parity.

Still pending from Phase B: different-context captures (other
symbol/timeframe windows) for the tools without inputs. Done since:
input variations for EMA/Fibonacci/Candles/POC/Trendlines/Sessions/
Ichimoku (C109–C122) and the KEY LEVELS dump on H1 (C130). Bottom-row
toggles (SUPPLY/DEMAND, CANDLE TIMER, KEY LEVELS, SESSIONS, ICHIMOKU)
lag synthetic clicks by one cycle — use 450–700 ms mouse holds and
verify by screenshot before capturing.

### Phase C — Themes, news, screenshot — DONE 2026-12-11 (except screenshot file)

TV dark/light: chart color properties recorded in chartinfo (C123–C125;
terminal default equals the TV Light set). FF News: endpoint recovered
from the expert journal —
`https://nfs.faireconomy.media/ff_calendar_thisweek.json` — after
allowlisting it in Tools > Options > Expert Advisors the fetch succeeds
(23 events, 36 `PP_NEWS_*` objects, C127). Screenshot button: four
synthetic clicks produced no file/log in this session (C129); retry with
a manual click. The exception for the news endpoint is closed; the
robot-sound exception stands.

### Phase D — Trading behavior (amendment authorized 2026-12-12)

Authorized by the owner on 2026-12-12. Scope and safety rules:

- The reference expert manages only magic 990011; employer magic-0
  positions/orders are never touched by our clicks (panel CANCEL/CLOSE
  controls act on the EA's own magic only — verified via tooltips).
- Lot mode stays LOT 0.01 for every test. Every test ends with cleanup
  (CANCEL pendings / close expert positions) and a verification capture
  showing positions/orders back at the pre-test counts.
- SCREENSHOT journal toggle is ON: every entry/exit is expected to drop
  a chart PNG into `MQL5\Files\ABF_Journal\`; each new file is copied
  into the vault capture folder (filename/timing recorded).
- Sequence: pre-state capture -> P.BUY line setup -> line drag -> SL/TP
  edit-box edits -> SET (pending) -> CANCEL -> P.SELL cycle -> MARKET
  mode + SET attempt -> (if market open) RISK FREE / TRAIL STOP /
  AUTO CLOSE / partial closes on the test position -> close all ->
  final restore capture vs the C108 baseline.
- If the market is closed (weekend), market-order attempts are still
  captured (failure mode + journal), pending-order paths are captured
  and cancelled same-session, and open-market behaviors are deferred to
  the next open session as `OPEN` items.
- Journal excerpts per test are saved redacted (digit runs >= 6 chars
  masked) next to the captures; raw logs stay in the terminal folder.
- Stop conditions: any expert-magic position/order left after cleanup,
  any unexpected dialog that is not the known profit-limit alert, or
  positions/orders counts changing *during* a single test step in a way
  not explained by that step's own order.

Status 2026-12-12 (weekend session, C133–C141): setup lines, line drag,
edit-box semantics and both SET failure modes (pending + market, broker
10018 market closed) captured; no order was placed (market closed).
Successful order lifecycle captures (placement, fills, exits, trailing,
auto-close, partials, SCALP DRAG live, entry/exit screenshot files)
remain for the next open-market session.

Status 2026-12-14 (open-market sessions, C142–C166): pending fill +
SL exit, market BUY/SELL entries, High-Risk Warning dialog (Yes),
50% partial close, 100% close, entry/exit journal screenshots,
CLOSE PROFIT/CLOSE LOSS selective closes on a mixed hedge pair,
AUTO CLOSE level-1 partial (45% -> 0.01 lot step), trailed profit
exit, SCALP DRAG resting pendings + CANCEL, and final restore
captured. Still `OPEN`: trailing-stop step cadence (no per-step logs),
AUTO CLOSE levels 2+, clean single-position RISK FREE timing, and
live DD/RISK GUARD triggers on a test position.

## 9. Declared exceptions

- **Robot sound:** trigger moments may be recorded; the audio assets are
  inside the EX5 and are not capturable. No clone or simulation of the
  sound is in scope unless the dataset proves a recoverable source.
- **FF News endpoint:** recovered in Phase C (see above). Remaining
  unknown: the exact request headers/query beyond the path; the fetched
  JSON itself was not captured (only the plotted objects).
- **License row:** removed by design in the clone (owner decision). All
  other panel geometry is captured exactly as-is.

## 10. From analysis to specification

Raw captures are not a specification. After each phase:

1. Build/refresh the evidence index from the manifests (coverage matrix:
   every feature x required captures x status).
2. For each tool/feature, write an algorithm dossier: observed objects,
   hypothesized rule, supporting capture IDs, counterexamples, and open
   questions. Hypotheses that fit one capture but fail another are
   rejected in the dossier, not in code review.
3. Only when a feature's row is fully covered does it enter the SRS, with
   every requirement citing its capture IDs. The SRS is then split into
   Spec Kit feature specs. Implementation acceptance for a feature is a
   machine comparison against its golden captures (object dump diff within
   recorded tolerances), verified by someone other than the implementer.

## 11. Storage and redaction

- Evidence lives in a private vault outside Git during capture. Nothing is
  committed until redaction is verified: no account numbers, balances,
  tickets, license data, or local user paths in any stored file.
- Screenshots are chart-only (`ChartScreenShot`), but any incidental
  account/license text is redacted before the file enters the vault index.
- The reference `.ex5` binary is never copied into the vault or the repo.

## 12. Reset checklist (executed only on explicit owner go-ahead)

- [x] Remove previous-attempt binaries from the terminal
      (`MQL5\Experts` and `MQL5\Scripts` remnants of the old clone and its
      test/dump ex5 files). Reference expert binaries untouched.
- [x] Delete the old repository (local + remote) and its tag/release.
      Remote verified gone (GitHub API 404).
- [x] Create the new workspace/repository with the same project name and
      move this protocol in as its first document. New remote is private;
      visibility can be changed by the owner later.
- [x] Write the capture tool from scratch (section 4) and compile it with
      the MetaEditor CLI. `tools/capture/` (CaptureDump core, timer EA
      with file trigger, one-shot script) compiles 0 errors / 0 warnings.
      Deployment into the terminal MQL5 folders happens at the first
      session.
- [x] First session (calibration) with the owner present: capture pipeline
      and GUI click calibration proven (2026-12-10, see
      `docs/capture-log.md`).
- [x] Phase A freeze + baseline `CAP-20261210-001-C001` captured under the
      frozen layout (single chart, Market Watch/Toolbox hidden, fresh
      attach with the as-found preset). Deviations recorded in the vault
      manifest and capture log.
