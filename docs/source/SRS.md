# Software Requirements Specification — ABF Expert (clean-room clone)

**Version 3.13 (evidence closure pass)** · Document and code language: English · UI language: English (reference labels verbatim) · Release target: `1.0.0` (§16.3)

---

## 1. Document control and conventions

### 1.1 Purpose and scope

This SRS defines the behavior of **ABF Expert**, a manual/semi-automated MetaTrader 5 trading assistant (control panel, order entry, trade management, drawdown protection, chart tools), to be rebuilt in MQL5 as a **clean-room clone** of a licensed reference expert. Only *observed behavior* of the reference is specified. No source or decompiled code exists or is claimed.

This document is the **product baseline**. Feature-level spec/plan/tasks belong in Spec Kit (§16.2), not here.

### 1.2 Reference and evidence

| Item | Value |
|---|---|
| Reference build | `ABF_Expert_96_<account>.ex5`, MT5 build 6380, LiteFinance-MT5-Live, `XAUUSD_l` M1 (primary evidence chart; some tools also captured on H1) |
| Dataset | 166 captures in two sessions. `CAP-20261210-001` = C001–C024 (panel). `CAP-20261210-002` = C025–C166 (tools, trading, themes, news). Redacted copy in the handoff ZIP; sanitized summaries in `docs/capture-log.md` |
| Runtime evidence (closure pass) | Read-only local MT5 runtime: Experts/terminal logs 2026-12-09…14, account history, `ABF_Journal` screenshot files, reference global-state dump, FF news cache. Sanitized summary: `docs/verification/runtime-evidence-2026-12-14.md`; raw evidence stays outside Git |
| Citing captures | Short form `001-C012` / `002-C135` (full: `CAP-20261210-001-C012`). C001–C024 are always session `001`; C025–C166 always `002` |
| Capture files | Object dumps `*_objects.csv`; bar series `*_bars_<TF>.csv` (5000 bars per TF per capture) |
| Session scopes | 001: panel inventory, OBJECTS, sections, zoom, hide, keys, free scroll, sound, drag. 002: tool defaults (C025–C108), input variations (C109–C122), themes/news/screenshot (C123–C129), Key Levels H1 (C130–C132), weekend trading failures (C133–C141), open-market lifecycle (C142–C166) |
| Dataset limits | The handoff ZIP contains journal excerpts only for C126/C127 (FF News) and C137/C140 (SET failures). A read-only runtime-evidence pass (2026-12-14) additionally harvested the local MT5 Experts/terminal logs for 2026-12-09…14, account history comments, original `ABF_Journal` screenshot files, reference global-state dump and FF news cache; sanitized summary in `docs/verification/runtime-evidence-2026-12-14.md`. Raw evidence stays outside Git. License texts are `<redacted>` and MUST stay redacted |

### 1.3 Normative language and status values

- RFC 2119 **MUST / SHOULD / MAY** are normative.
- Every requirement (`FR-*`, `FR-ENV-*`, `FR-PRC-*`, `FR-TST-*`, `NFR-*`, `SEC-*`, `OPS-*`) is written **once**, in this document, with *Acceptance*, *Source* and *Status*. There is no separate register to keep in sync; the previous revision's separate register was merged into the requirements.
- **Status values**
  - `proven` — directly observed in the cited captures or runtime evidence.
  - `ASM-nnn` — owner-ratified assumption (blanket owner authorization 2026-12-14, §17): a documented safe default is implemented, but parity is not proven until the listed verification closes it. ASM items are not OPEN blockers.
  - `ASSUMED` — other owner/agent default awaiting ratification (§4).
  - `process` / `policy` / `gate` — rule imposed by the owner or toolchain, not by captures.
- A requirement marked `proven / ASM-nnn` has a proven part (stated in the text) and an owner-ratified assumption remainder; ASM items are non-parity until their verification row passes.
- **v3.13 closure:** all former ASM items are closed by evidence/owner layout ADR (Appendix E); no `ASM-nnn` assumption remains active in this SRS. Bounded internal algorithm limits are stated explicitly in the affected FRs and are not parity claims.

### 1.4 Process core (owner toolchain)

The following five skills/rules are mandatory for every implementing, reviewing or verifying agent, and are detailed in §15–§16:

- **professional-engineering** (v2.x): tier the work T0–T3 first, Phase 0 before product code, durable state, traceability, separation of duties, live/financial safety gates, redaction.
- **Codebase Memory**: graph-first structural discovery with project/freshness/coverage checks and the STOP RULE if unavailable; MQL5 parser limitation uses documented source fallback.
- **REA**: use where it can answer artifact/runtime/behavioral questions; record target support and limitations; the reference `.ex5` is recorded unsupported, so runtime captures are the evidence fallback — never claim recovered source.
- **Ponytail `full`**: smallest complete change, reuse existing mechanisms, no speculative abstraction; minimalism never justifies guessing evidence.
- **Spec Kit**: archive this SRS with its hash, write the constitution, split features small, and run `specify → clarify → plan → tasks → analyze → implement` with mechanical traceability.

These rules bind the process; they do not replace product evidence. Every requirement's `Source`, `Acceptance` and `Status` remain authoritative in the requirement blocks and Appendix B.2.

---

## 2. Product vision, goals and non-goals

**Vision.** A trader who knows the reference can use the clone without relearning it: same panel, order entry, trade management, risk behavior, chart tools and diagnostics (owner goal: exact clone, maximum practical parity).

**Goals**

| ID | Goal |
|---|---|
| G1 | Pixel- and behavior-parity panel (geometry, labels, colors, tooltips, states) at all zoom steps |
| G2 | Order-entry parity: sizing modes, line setup, pending/market/scalp entries, comments, failure modes |
| G3 | Exit-management parity: partials, selective closes, risk-free, trailing, auto-close ladder |
| G4 | Drawdown/risk parity: DD overlay math, PROFIT LIMIT latch, RISK GUARD, AUTO-CLOSE DD, entry blocking |
| G5 | Chart-tool parity per tool: activation, inputs, object families, labels, redraw/cleanup |
| G6 | Evidence-backed releases: no `1.0.0` tag until §16.3 gates pass against golden fixtures |

**Non-goals**

| ID | Non-goal |
|---|---|
| NG1 | Autonomous signal generation or auto-trading. The reference is a manual assistant; the clone MUST NOT invent signal logic |
| NG2 | License emulation or display (no license row/countdown — D-03) |
| NG3 | Reproducing the robot voice; audio assets live inside the EX5 and are unrecoverable (D-04) |
| NG4 | Claims of decompiled/recovered source. REA cannot parse the EX5; parity is behavioral only |
| NG5 | Broker-specific hacks beyond the observed LiteFinance / `XAUUSD_l` context. Other brokers/symbols surface as `OPEN`, not silent assumptions |

---

## 3. Context, architecture and environment

### 3.1 Users

- **Trader (primary):** manual/semi-automated MT5 trader (single user, single terminal, hedging account observed). Places entries from panel/lines, manages exits, watches drawdown, uses chart tools.
- **Owner/maintainer:** builds the clone with AI agents under §15. Sole authority for release tags, repository visibility and live-test authorization.
- **Platform:** MetaTrader 5 build ≥ 6380 (chart objects, `OrderSend` semantics, WebRequest allowlist, Strategy Tester limits).
- No multi-user, tenancy or authentication exists. `SEC-*` covers privacy of *evidence and publication*, not product auth.

### 3.2 Architecture

```
MT5 chart (one chart per symbol/TF)
 └─ ABFExpert.mq5 (OnInit / OnTick / OnChartEvent / OnTimer)
     ├─ Panel module   — all PPUI_* / ABF_* label objects, sections, zoom, drag
     ├─ Entry module   — sizing, line setup, SET/CANCEL, scalp drag, order send
     ├─ Exit module    — partials, selective closes, RISK FREE, TRAIL, AUTO CLOSE
     ├─ Risk module    — DD overlay, PROFIT LIMIT, RISK GUARD, AUTO-CLOSE DD, entry blocks
     ├─ Tools engine   — per-tool draw/cleanup on new bar and toggle, OBJECTS visibility
     ├─ News module    — WebRequest fetch (allowlisted URL) + PP_NEWS_* plotting
     └─ State module   — panel/tool persistence (globals), journal screenshots
External: broker server (orders/deals); faireconomy JSON feed (HTTPS, allowlisted)
```

Observed event flow: panel clicks/edits/drags change chart objects; tools draw on toggle-on and refresh when the chart advances to a new bar; exit/risk controls act only on this EA's positions (**magic 990011**). Refresh cadence of the DD overlay, spread text and candle timer is **ASSUMED** per-tick/second (not timed in captures).

### 3.3 Technology constraints

- MQL5 only (`.mq5` + `.mqh`). No DLL imports. No network beyond the single WebRequest in FR-054. No new dependency without an owner-approved ADR.
- MetaEditor CLI compile: 0 errors, 0 warnings (OPS-001).
- Tests: pure-logic unit tests plus a **fixture-diff parity harness** against golden captures (primary). Strategy Tester cannot be the oracle: verified R-09 (reference runs there, but license-gated controls are disabled).
- Target repository layout:

```
specs/state.json, specs/traceability.md (generated — do not hand-edit)
specs/NNN-<feature>/{spec,plan,tasks}.md
docs/product/SRS.md  (archived verbatim to docs/source/ at Phase 0)
docs/verification/, docs/open-questions.md, docs/adr/
src/ABFExpert.mq5, src/**/*.mqh   (<300 lines/file, split by responsibility)
tests/   (pure-logic tests + fixture-diff harness + fixtures)
tools/capture/   (evidence tooling — NOT product code)
scripts/ (check_traceability.py, check_state.py, build/test helpers)
```

### 3.4 Reference environment and inputs

#### FR-ENV-001 Reference environment
The reference environment is MT5 build 6380, broker LiteFinance, server `LiteFinance-MT5-Live`, symbol `XAUUSD_l`, M1 for primary captures. Account, license and balance data MUST NOT appear in any tracked file.
- **Acceptance:** chartinfo/manifest records the build, server and symbol; tracked-file scan finds no secret data.
- **Source:** capture manifests, chartinfo `terminal_build=6380`. **Status:** proven.

#### FR-ENV-002 Expert inputs
The expert MUST expose exactly **88 inputs**, in the declaration order of the saved preset (`presets/CAP-20261210-asfound.set`, SHA-256 in its manifest), with identical names and defaults (Appendix A). Order MUST be preserved for preset compatibility.
- **Acceptance:** preset check — 88 inputs; names/defaults/order identical.
- **Source:** preset file, count- and order-verified. **Status:** proven. All inputs now have captured behavior or a bounded observation (Appendix C); no inert-default ASM-027 inputs remain.

---

## 4. Decisions and assumptions

| # | Decision | Status | Note |
|---|---|---|---|
| D-01 | SRS is written from the dataset by the implementing agent and converted to Spec Kit by that agent (supersedes an earlier chat-model brief, 2026-12-14) | CONFIRMED (owner) | §16.2 |
| D-02 | Dataset-complete first: no SRS finalization before Phase D open-market captures | CONFIRMED (owner) | C142–C166 |
| D-03 | License row removed entirely in the clone; title, OBJECTS, HIDE PANEL remain; panel shortens by that row | CONFIRMED (owner) | R-36 owner layout ADR + derived fixture (not reference-proven post-removal) |
| D-04 | Robot sound not cloned or simulated (trigger moments may be recorded) | CONFIRMED (owner exception) | NG3, FR-060 |
| D-05 | SCREENSHOT is a journal toggle (screenshot at every ENTRY/EXIT), not a take-now action | CONFIRMED (proven) | C145/C152/C153 |
| D-06 | FF News endpoint is `https://nfs.faireconomy.media/ff_calendar_thisweek.json` | CONFIRMED (proven) | 002-C127 |
| D-07 | Codebase Memory mandatory; stop development if unavailable | CONFIRMED (owner) | FR-PRC-004/005 |
| D-08 | REA mandatory where supported; EX5 unsupported is a recorded limitation | CONFIRMED (owner) | FR-PRC-007/008 |
| D-09 | Module layout mirrors observed object families; files <300 lines; pure math separated from drawing | ASSUMED | Ratify in first plan.md; NFR-002 is SHOULD until then |
| D-10 | State persistence via terminal global variables keyed by `ABF_<symbol>_<account>_<state>`; account-scoped initial balance uses `ABF_ACC_<account>_<magic>_initbal`; no chart id | CONFIRMED (observed) | Runtime evidence R-05 (195-global dump); restore behavior proven; OBJECTS visibility resets visible on restart |
| D-11 | Performance budgets: tool toggle <200 ms warm, full redraw <1 s | ASSUMED | No timing captures; measure, then tighten by ADR |
| D-12 | News: fetch on toggle-on, retry ≈5 min on failure | CONFIRMED (proven cadence) | Journal timestamps, 002-C126 |
| D-13 | Blanket owner ratification (2026-12-14): remaining former OPEN items became owner-ratified assumptions (ASM-002..034); v3.13 evidence pass closed all ASM items (Appendix E) | SUPERSEDED by v3.13 closures | ?17, Appendix E, runtime R-21..R-36 |

---

# Part II — Functional requirements

## 5. Panel

The panel is made of chart label objects anchored top-left. Geometry, labels, colors and tooltips MUST match Appendix B (generated from the redacted `001-C001` dump) at zoom 1.0.

#### FR-001 Panel frame
The panel is made of chart label objects anchored top-left. Reference geometry, labels, colors and tooltips MUST match Appendix B at zoom 1.0, with the D-03 license-row exception resolved by the R-36 owner layout ADR/fixture: omit `PPUI_LIC`, `PPUI_LIC_BIG`, `PPUI_LIC_DIM` (3 objects), shorten `PPUI_BG` to 312x785, and shift every remaining `PPUI_*` object with ydistance >42 up by 15 px (`PPUI_SPREAD` at y=42 stays; `DDH_*` overlay and header controls unchanged). The derived 139-object clone fixture is `docs/verification/evidence/R-36-panel-post-license-layout.tsv`; this is an owner-decision-derived fixture, not reference-observed post-removal behavior. The panel MUST render background `PPUI_BG`, title row `PPUI_TITLE` "ABF EXPERT"; zoom `-`/`+` (`PPUI_BTN_ZM/ZP`); `ABF_OBJ_BTN` OBJECTS; `ABF_TOGGLE_BTN` HIDE PANEL; plus `ABF_SHIFTMARK` and `ABF_TELEGRAM_TAG`; visibility survives hide/show and re-attach (FR-006).
- **Acceptance:** reference dump diff against Appendix B, excluding the three license objects, matches at zoom 1.0; clone dump matches the 139-object R-36 fixture; visual contact sheet (license data absent) reviewed at release gate.
- **Source:** 001-C001, 001-C024, 002-C108, D-03/D-13, runtime evidence R-05/R-17/R-36. **Status:** proven reference panel inventory / ASM-034 closed by owner layout ADR + derived fixture (not reference-proven post-removal; contact-sheet gate remains).

#### FR-002 Collapsible sections
Sections, in order: SIZE + SL/TP + ORDER ENTRY, TRADE EXIT, DRAWDOWN PROTECTION, CHART TOOLS; each collapses via its header (`PPUI_SEC_0..3`). Collapsing MUST **delete** (not hide) the section's objects and shift everything below up. All-collapsed `PPUI_BG` height is 193. `- ALL` collapses all, `+ ALL` expands all and restores the captured geometry.
- **Acceptance:** C004/C006 collapse diffs reproduced; `+ ALL` restores geometry (C007 has a transient blank TRAIL STOP text, not a geometry change).
- **Source:** 001-C004–C007. **Status:** proven.

#### FR-003 Zoom
`-`/`+` MUST step the whole panel (fonts and every control) through scales; the three dumps C008–C011 captured `312×800 → 284×727 → 256×654`, and live R-12 shows further `-` clicks continue shrinking the panel through at least five additional steps (no no-op after the third scale). Restoring with the same number of `+` clicks returns exactly to the starting panel interior bbox.
- **Acceptance:** object dumps show the exact scale ladder `312×800 → 284×727 → 256×654 → 227×582 → 199×509 → 170×436`; a further `-` at 170×436 is a no-op (minimum); five `+` clicks restore `312×800` exactly. This extends C008–C011 and closes R-12. R-17 lists every level and object count.
- **Source:** 001-C008–C011, runtime evidence R-12/R-17. **Status:** proven (all six levels + minimum + restore).

#### FR-004 Hide / show panel
HIDE PANEL MUST remove all panel objects except four (`ABF_OBJ_BTN`, `ABF_SHIFTMARK`, `ABF_TELEGRAM_TAG`, `ABF_TOGGLE_BTN`; 138 → 4) and leave the DD overlay (4 `DDH_*` objects) untouched. SHOW PANEL MUST restore the panel exactly.
- **Note:** the 155-row redacted C001 dump = 138 panel + 4 DDH + 13 transient `PP_*` setup objects; Appendix B lists the 142 static panel/overlay objects.
- **Acceptance:** hide/show diffs match. **Source:** 001-C012/C013, 001-C001. **Status:** proven.

#### FR-005 Drag
The panel MUST be draggable by its title/head; every panel object shifts by the drag delta (anchor stays top-left).
- **Acceptance:** staged drag shifts all objects by the delta. Fast synthetic drags lose final mouse-move steps, so capture automation uses slow staged drags. C020 is a two-variable capture (drag crossed the SIZE header and collapsed it).
- **Source:** 001-C020–C024. **Status:** proven.

#### FR-006 State persistence of the panel
Field values, armed toggles, zoom, position and collapsed sections MUST survive expert re-attach and terminal restart. A fresh attach is **not** a return to compiled defaults. Mechanism (D-10, observed): terminal global variables keyed by `ABF_<symbol>_<account>_<state>`; no chart id; account-scoped initial balance uses `ABF_ACC_<account>_<magic>_initbal`.
- **Acceptance:** re-attach and restart restore the captured state; the reference global-state dump shows the panel/tool state suffixes; OBJECTS returns visible after restart (C098), is manually hideable (C099) and restores via C100.
- **Source:** capture-log (fresh attach), 002-C098–C100/C108, runtime evidence R-05. **Status:** proven.

#### FR-061 Free scroll
Button `PPUI_BTN_FREE` (text `=`) MUST toggle chart *Scale fix* ON with Fixed maximum/minimum from `InpFreeScrollMax=6000.0` / `InpFreeScrollMin=1.0`. Tooltip: "FREE SCROLL: switches Scale fix ON with the Fixed maximum / Fixed minimum from the EA inputs (6000 / 1), the same as doing it by hand in the chart properties."
`InpAutoScrollOffInPast=true` (default) turns chart auto-scroll OFF when the chart is scrolled into past: live helper set `CHART_AUTOSCROLL=1`, PageUp?20 moved the visible window to prior day and `chart_auto_scroll` became 0, and the past window stayed after waiting (C223?C225). With `InpAutoScrollOffInPast=false`, `chart_auto_scroll` stayed 1 and the visible window remained at the latest bars after PageUp?20 (C226?C228). The helper/probe scripts and captures are summarized in R-31/R-32.
- **Acceptance:** button state/color and price-axis compression match C016?C017; true clears auto-scroll when scrolled into past and stays there; false keeps auto-scroll on/current.
- **Source:** 001-C016/C017, tooltip, preset, runtime evidence R-31/R-32. **Status:** proven.

## 6. Order entry

### 6.1 Sizing and SL/TP/RR inputs

#### FR-007 Sizing modes
Modes LOT / % RISK / $ RISK, one numeric edit `PPUI_EDIT_SIZE` and `-/+` steppers (`PPUI_STP_SIZE_M/P`). Respecting broker volume step/min/max is observed by flooring to the symbol volume step. The `+`/`-` stepper changes LOT by 0.01; at 0.01 further `-` clicks leave 0.01 unchanged (R-13). Typed edit text is not filtered at entry: R-16/R-32 typed `0`, `-1`, `1000` and non-numeric characters into the LOT edit and each was displayed verbatim with no journal/Alert. Action behavior is observed: nonpositive/zero LOT falls back to the broker minimum 0.01 lots; `1000` is clamped to the broker volume_max 100.00 lots (SET then shows the High Risk Warning dialog; No aborts); non-numeric text leaves the previous armed setup's state until re-arm; editing while a setup is armed does not redraw the existing lines. The formulas are:
- LOT: edit value is the lot size directly (clamped to broker volume min/max at action time).
- %RISK: `lots = floor_to_step( (riskPct/100) * accountEquity / (SL_points * valuePerPointPerLot) )`.
- $RISK: `lots = floor_to_step( riskUSD / (SL_points * valuePerPointPerLot) )`.

Observed examples on the evidence account with SL=100 points: `%RISK=0.50` produced 0.04 lots and a displayed `SL -$4.00`; `$RISK=10.00` produced 0.10 lots and a displayed `SL -$10.00` / `TP +$100.00` at TP=1000. The displayed dollar risk uses the floored lot size.
- **Acceptance:** the three modes reproduce the observed `0.04` and `0.10` lots for the stated inputs; percentages/amounts and setup text match the floored lots; LOT 0/-1 -> 0.01, 1000 -> 100.00 clamp, high-risk dialog with No abort.
- **Source:** 001-C001, preset, runtime evidence R-08/R-13/R-16/R-32. **Status:** proven.
#### FR-008 SL and TP boxes
`PPUI_EDIT_SL/TP` accept values in points (captured panel 100/1000; input defaults 500/500). Typing a new SL while a setup is drawn MUST change the box but **not** move drawn lines (C136: SL 100?200, line unchanged); the edited value persists after the setup is removed (C138). The `+` steppers increment by 10 points (observed SL 100?110, TP 1000?1010; R-13); the matching `-` steps restore the values. Typed `0` or negative values are accepted by the box; the next fresh setup falls back to `InpDefaultSL=500` / `InpDefaultTP=500` instead of rejecting or clamping to zero (C076?C093, R-32). Very large strings (`1000000`) are also displayed verbatim at entry with no reject/journal.
- **Acceptance:** SL box 200 leaves line prices unchanged; next setup uses the new value (or input default fallback for nonpositive values); SL/TP `+` increment 10 points and `-` decrement 10 points.
- **Source:** 001-C001, 002-C135/C136/C138, preset, runtime evidence R-13/R-32. **Status:** proven behavior, fallback and 10-point stepper.
#### FR-009 RR box
`PPUI_EDIT_QR` (default 2.0) is independent: it MUST NOT resize SL/TP lines. It feeds SCALP DRAG TP (FR-020) and the R:R labels. Tooltip: "SCALP DRAG: take profit in R (2 = the TP is 2 x the distance between the entry and the stop)". The `+` stepper increments by 0.5 (observed 2.0?2.5; R-13), and `-` returns 2.5?2.0. Raw typed text is accepted verbatim (`0`, `-1` displayed at entry); when a scalp drag is armed with QR=0, the TP uses the input fallback `InpQuickDefaultR=2.0` (C206: entry3712.78, SL3711.12, TP3717.36 = 2?1.66 + 3?0.42).
- **Acceptance:** RR box independent of line geometry; +/- steps 0.5; QR=0 falls back to InpQuickDefaultR=2.0 on scalp TP; raw text displayed verbatim.
- **Source:** 001-C001, 002-C135, runtime evidence R-13/R-32. **Status:** proven behavior, 0.5 stepper and invalid-value fallback.
#### FR-010 High-risk warning
When planned risk is at/above `InpRiskWarnPct` (observed threshold 2.00 % of balance), SET MUST block on a modal dialog; proceeding requires Yes. Exact observed lines (values placeholder):
```text
This order risks <risk%> of your balance ($ <riskUSD>) if SL is hit.
That is above your <threshold%> warning threshold.

Open it anyway?
```
Yes proceeds; dismissing the dialog (No) sends no order (verified by absence of any order/deal after a dialog sequence). The dialog itself emits no separate Alert or journal line.
- **Acceptance:** at/above threshold SET blocks; only Yes proceeds; abort sends no order; C150/C160 plus runtime log dialog sequences.
- **Source:** 002-C150/C160 manifests, local Experts log 2026-12-09, runtime evidence R-01, preset. **Status:** proven.

#### FR-011 Magic number and comments
Orders MUST carry magic `InpMagic` = 990011 (preset and `PPUI_FOOT`). Observed entry comments:
- market entry: `ABF-Market#<suffix>`
- pending buy: `ABF-PendBuy#<suffix>`
- scalp drag: `ABF-Quick#<suffix>`

The suffix equalled the last four digits of the evidence account. Only one account was observed, so the general suffix rule is **proven on this account / ASSUMED to generalise**. EA-created close orders carry an empty comment; the broker records close reasons as `[sl <price>]` / `[tp <price>]`. `ABF-PendSell#` inherits the pending-buy family but was not directly exercised.
- **Acceptance:** history entries match the three observed patterns; close orders have no EA comment; suffix is account-last4 on the evidence account.
- **Source:** preset, 001-C001, runtime evidence R-03. **Status:** proven (one account) / ASSUMED suffix generalization.

### 6.2 Entry modes, SET and CANCEL

#### FR-012 P.BUY / P.SELL setup
Draw entry/SL/TP lines (`PP_LINE_ENTRY/SL/TP`), zones (`PP_ZONE_SL/TP`), R-grid labels (`PP_RGRID_*`), texts (`PP_TXT_*`) and the RR label. With `InpPendingOffset=0`: entry = live price ∓ SL distance; SL = entry ∓ SL points; TP = entry ± TP points. Clicking the active mode again removes the whole setup.
- **Acceptance:** C134 reproduced — entry 3731.77, SL 3730.77, TP 3741.77 at SL 100 / TP 1000; C138 removal.
- **Source:** 002-C134, C138. **Status:** proven.

#### FR-013 Draggable lines
Lines are draggable. Dragging SL MUST move its price and recompute RR labels from the new distances; the SL edit box MUST stay unchanged.
- **Acceptance:** C135 — SL 3730.77→3729.33, RR label 7.73→3.61.
- **Source:** 002-C135, runtime evidence R-02/R-03. **Status:** proven (live-price R:R formula; no extra spread/cost term).

#### FR-014 MARKET mode and DIR
MARKET draws SL/TP lines around live price (no entry line) plus `PP_PFLOCK`. DIR toggles BUY/SELL and the button text shows the current direction.
- **Source:** 002-C139 (MARKET SELL), C141, C166 (final restore differs by the DIR state bit). **Status:** proven.
- **Acceptance:** MARKET mode objects show SL/TP lines + PP_PFLOCK, DIR SELL; DIR toggles state bit

#### FR-015 SET
SET places once from the current setup: pending STOP orders from P.BUY/P.SELL lines, a market order in MARKET mode. On broker rejection the setup lines MUST remain and an Alert plus journal line MUST report the broker answer, e.g. for 10018:
`ABF Expert: the order was NOT placed - the broker answered: market closed (code 10018) - the market is closed for this symbol.`
- **Acceptance:** C137/C140 reproduced; pending fill + immediate SL exit observed in C145.
- **Source:** 002-C137/C140/C144/C145, runtime evidence R-01/R-02. **Status:** proven; observed broker failures 10016/10018/10031 and validation failures; unknown codes use verbatim fallback.

#### FR-016 CANCEL
CANCEL MUST delete **all** pending orders of this EA (magic 990011) on this symbol, and nothing else (never magic-0 or foreign orders).
- **Acceptance:** C162 placed 2 scalp pendings (`orders_total=2`); C163 cancelled both (`orders_total=0`); journal template `ABF Expert: <n> pending order(s) cancelled by the CANCEL button / its keyboard shortcut.` observed verbatim (2 pending orders cancelled).
- **Source:** 002-C162/C163, capture-log, runtime evidence R-01/R-10. **Status:** proven.

#### FR-017 Invalid stops
Invalid-stop handling is observed. Exact pattern:
```text
ABF Expert: the order was NOT placed - the broker answered: invalid stops (code 10016) - the entry / SL / TP is too close to the market price. This broker needs at least <n> points.
```
A matching `Alert:` line is emitted. The clone MUST NOT silently fix or retry with invented prices; unknown retcodes use the same verbatim broker-text fallback.
- **Acceptance:** invalid stops leave the setup lines and emit the exact message/Alert; observed in the 2026-12-09 runtime session.
- **Source:** 002-C137/C140 pattern, runtime evidence R-01/R-02. **Status:** proven.

### 6.3 Live R:R label

#### FR-018 R:R label, lock and quick-RR buttons
`PP_RRLBL` (with `PP_RRLOCK`, the `PP_RR_1..5` cluster, and `PP_PFLOCK` in MARKET mode) is present in setup and market captures (`R:R 7.73` in C134, `R:R 4.31` in C139). `PP_RRLOCK` tooltip: "Click to lock the TP at its current R:R (stays locked for all next trades)".
- The live label formula is `RR = (TP - P) / (P - SL)` for BUY and `RR = (P - TP) / (SL - P)` for SELL, where `P` is live market price (R-02/R-03).
- Quick-RR buttons `1..5` set the TP so the live label becomes exactly `1.00..5.00`; the clicked button highlights purple. Observed for every n in 1..5: TP point distance from entry = `184, 326, 468, 610, 752` at SL=100 and spread=42, i.e. 142 points per RR step (consistent with the live-price formula using the click-time price).
- `PP_RRLOCK` toggles green (locked) and locks the current R:R: a new setup armed after toggling P.BUY off/on kept the locked R:R (TP recomputed for the new setup). Clicking a quick-RR button while locked moves TP and updates the locked R:R to that n. Clicking the green lock again clears the lock (button gray); the next setup uses the input TP/RR defaults again (observed new setup: TP 1000 pt, `R:R 6.75`).
- Toggling the active entry mode off/on removes/recreates the setup; no order is sent by arming, quick-RR or lock.
- **Acceptance:** all five quick-RR buttons set `R:R` to n.00 and move TP; lock persists across new setups, can be retargeted by quick-RR, and clears on second click; next setup returns to input defaults.
- **Source:** 002-C134/C135/C139, 001-C001 tooltips, runtime evidence R-02/R-03/R-11. **Status:** proven.

#### FR-019 `InpShowLiveRR`
Default `true` shows the open-trade `PP_RTXT_RR_<ticket>` live R:R label (e.g. `R:R  -0.41R   /   target 9.63R`). `InpShowLiveRR=false` hides only that RR label and leaves `PP_RTXT_SL_<ticket>`, `PP_RTXT_TP_<ticket>` and their `_H` labels visible (C112/C113, R-32).
- **Source:** preset, 002-C134/C139, runtime evidence R-32. **Status:** proven.
- **Acceptance:** true draws the RR label; false omits only PP_RTXT_RR while SL/TP labels remain.
#### FR-020 Scalp drag
A toggle (button, and `Q` when keys are on). Armed: press on chart = entry price, release = SL price; `InpQuickSnapPx=8`, `InpQuickMinPx=6`. A drag shorter than `InpQuickMinPx` (e.g. dy4px at default6) is ignored and SCALP stays ON; dy8px places one pending order and switches SCALP DRAG OFF. With `InpQuickMinPx=20`, dy12 is ignored. TP = `entry ? (R ? |entry ? SL| + (R+1) ? spread_price)` for BUY/SELL respectively, where `R = PPUI_EDIT_QR` (default 2.0) and `spread_price = spread_points ? point` (42 pts = 0.42 price on XAUUSD_l): default R=2 gives extra spread cost `3?0.42=1.26` and R=3 gives `4?0.42=1.68`. Live C186 sample: entry3711.22, SL3709.62 (risk1.60), TP3715.68 (TP-entry4.46 = 2?1.60+3?0.42), comment `ABF-Quick#<suffix>`.
- **Acceptance:** C162 produced two resting buy-limit orders with `ABF-Quick#<suffix>`: entry 3688.56 / SL 3686.62 / TP 3693.70 and entry 3693.53 / SL 3691.27 / TP 3699.31; orders_total=2 then C163 CANCEL returns to0; C186 formula and drag thresholds match.
- **Source:** 001-C001 tooltips, 002-C162/C163, preset, runtime evidence R-02/R-03/R-32. **Status:** proven.
#### FR-021 Resting scalp pendings
Pending orders from scalp drag rest until filled/cancelled; their chart lines are draggable to modify them. Dragging the resting **entry** line moves entry, SL and TP together (C189: 3711.22/3709.62/3715.68 ? 3711.78/3710.18/3716.24, all +0.56; earlier 3708.94/3707.56/3712.96 ? 3710.02/3708.64/3714.04) and preserves the `ABF-Quick#<suffix>` comment in order metadata. Dragging the **SL** line moves only SL while entry and TP stay unchanged (earlier live journal: SL 3707.56?3707.69, TP unchanged). CANCEL cancels all EA pending orders with the exact template.
- **Acceptance:** resting pending survives until cancel/fill; entry-line drag shifts all three prices and preserves comment suffix; SL-line drag changes only SL; CANCEL template matches.
- **Source:** 001-C001 tooltip, 002-C162, live journal 2026-12-15, runtime evidence R-32. **Status:** proven.

## 7. Trade exit management

All exit controls act only on this EA's magic positions on the chart symbol.

#### FR-022 Partial close 25/50/75/100 %
Close that share of each open position, floored to the volume step; a below-minimum result sends nothing and logs the skip template. The share is applied to the position's **current** volume at click time.
- **Acceptance:** verbatim log lines `ABF Expert: closed 25% on 1 position(s).`, `ABF Expert: closed 50% on 1 position(s).`, `ABF Expert: closed 75% on 1 position(s).`, `ABF Expert: closed 100% on 1 position(s).`; live 0.04-lot position: 25% closes 0.01 (0.03 left), 75% on the 0.03 remainder closes 0.02 (0.01 left), 25% on the 0.01 remainder sends nothing and logs `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).`, 100% closes 0.01; C152/C153 match 50/100.
- **Source:** 002-C152/C153, runtime evidence R-01/R-10. **Status:** proven (all four buttons + below-minimum skip).

#### FR-023 CLOSE PROFIT / CLOSE LOSS
CLOSE PROFIT closes only positions in profit; CLOSE LOSS only those in loss; the journal reports counts with these exact templates:
`ABF Expert: closed <n> position(s) in profit, <m> left open.`
`ABF Expert: closed <n> position(s) in loss, <m> left open.`
- **Acceptance:** hedged pair (BUY loser, SELL winner): C157 closes 0; C158 closes the profitable SELL (`positions_total=1`); C159 closes the losing BUY (`positions_total=0`); runtime log lines match.
- **Source:** 002-C155–C159, runtime evidence R-01. **Status:** proven.

#### FR-024 RISK FREE
Move each owned position's SL to a spread-safe break-even (tooltip: "Move the SL of the open trades to a spread-safe break-even"). Cost inputs `InpCommissionPerLot` / `InpExtraCostPoints` default 0. C149 after SL close is a no-op; not-owned / too-close positions are skipped. Exact templates:
`ABF Expert: <n> position(s) set risk-free (SL moved to spread-safe breakeven).`
`ABF Expert: <n> position(s) skipped - too close to market/broker stop level, or not owned by this EA.`
- **Acceptance:** C149 no-op; runtime log shows risk-free success and skip templates; no foreign position is modified.
- **Source:** 001-C001 tooltip, 002-C149/C160/C161, runtime evidence R-01/R-02. **Status:** proven.

#### FR-025 TRAIL STOP
Trails SL behind favorable price by the distance in the TRAIL edit box (captured 150 points; live runs also tested 50 points). On a SELL, SL updates while price moves favourably and sits near market + distance; updates happen on new favourable prices, not on a fixed timer, and a no-op modification is skipped. Trailing occurs immediately behind favourable ticks even while the position is at a floating loss and does not require PROFIT TRAIL (C138/C148, R-33). On trade close the expert reports `ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.` and the trail toggles return to OFF (C151/C161).
- **Acceptance:** trail distance follows the TRAIL box; SL updates on favourable ticks and skips no-op modifies; post-close log/toggles as above.
- **Source:** 001-C001, 002-C151/C161, runtime evidence R-01/R-02/R-33. **Status:** proven.
#### FR-026 PROFIT TRAIL
Distance box captured 300; tooltip "Profit trail ON / OFF (starts after the profit in the box)". Live gate behavior (R-33): with TRAIL STOP ON, PROFIT TRAIL does not delay trailing ? TRAIL STOP behaves immediately regardless of the profit box. With TRAIL STOP OFF and PROFIT TRAIL ON, no SL move occurs while floating profit in points is below the PTRAIL box value (C134: profit90 < box300), and when profit reaches the box the SL is moved using the TRAIL distance (C150/C151: PTRAIL box1, profit?1 pt moved SL; closing reset both toggles). PROFIT TRAIL is therefore a profit-threshold gate/enabler for trailing, not inert.
- **Acceptance:** controls/tooltip present; PTRAIL alone blocks trailing below box and moves SL after box; both-ON behaves as immediate TRAIL STOP; close resets toggles.
- **Source:** 001-C001 tooltip, live journals C134/C138/C148/C150/C151, runtime evidence R-33. **Status:** proven.
#### FR-027 AUTO CLOSE
Toggle + percent edit (captured 45). Tooltip contract: at every R level below final TP (1R, 2R, ...) close that percent of the position and move the remainder's stop to the previous R level (1R->break-even, 2R->1R, ...).
- **Observed level arithmetic (R-01/R-02/R-33):** for BUY BE=entry+spread, for SELL BE=entry-spread; subsequent stop levels are `(nR)=BE +/- n*(BE - initialSL)` (BUY plus, SELL minus). Exact logs: `ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even|1R|2R)` and `ABF Expert auto close: <pct>% x <n> level(s) -> <vol> lots closed (ticket <ticket>)`.
- **Level 1:** 2026-12-15 SELL 0.04 entry3717.12 SL3718.40 spread0.42 moved to BE3716.70 and logged `45% x 1 level(s) -> 0.01 lots closed`; remaining0.03 protected at BE; later stopped. BUY 2026-12-09 entry3806.99 SL3804.99 spread0.42 gave BE3807.41 and later stop levels3809.83 (1R)/3812.25 (2R).
- **Level >=2 (proven live C260/C261, R-33):** SELL 0.04 entry3710.60 SL3711.28 spread0.42: first trigger moved SL to BE3710.18 and closed0.01 leaving0.03; second R-level trigger logged `stop ... moved to 3709.08 (1R)` and `45% x 1 level(s) -> 0.01 lots closed`, leaving volume 0.02 with SL3709.08 (=BE-(SL_initial-BE), 1R) and TP unchanged3705.68. The 45% of remaining0.03 (0.0135) is floored to broker volume step0.01; each level event closes pct of current remaining volume floored to step (skip sub-minimum partials while still moving stop); stop moves to previous R level. C261 capture confirms live position metadata.
- **Acceptance:** level-1 and level-2+ partials and R-level arithmetic verified (C260/C261 objects/probe + journal); no orders left after cleanup.
- **Source:** 001-C001 tooltip, 002-C161, live journal/captures C257/C260/C261, runtime evidence R-01/R-02/R-33. **Status:** proven.

#### FR-028 Auto-close percent default
`InpAutoPartialPct=50.0` is the input default, while the captured reference panel shows 45 because persisted panel state (`ABF_<symbol>_<account>_acpct`/`autoclose` family, R-05) overrides the input default on re-attach; applying a preset with `InpAutoPartialPct=50.0` did not overwrite the displayed 45 in live tests. The auto-close percent edit accepts typed raw values with no entry filter; its action value is used floor-to-volume-step for partial closes (R-10/R-32).
- **Acceptance:** Input default 50.0 preserved; persisted panel value 45 restored across re-attach; raw edit accepted; action value floored to volume step for partials.
- **Source:** preset, 002-C108, runtime evidence R-05/R-10/R-32. **Status:** proven persistence precedence and edit behavior (fresh-profile first-run initialization not separately observed; clean-state initial value follows input default).

## 8. Drawdown and risk protection

A separate bottom-right overlay (not part of the panel): box `DDH_BOX` 170×62 draggable (tooltip "Drag with the mouse to move this box (and the lines above it) anywhere on the chart"), grip `DDH_GRIP` (`::`), `DDH_DAILY`, `DDH_TOTAL`. Texts `Daily DD:  +0.00%` / `Total DD:  -9.97%` (two spaces after the colon); color follows profit/loss sign.

#### FR-029 DD display
Daily DD % and Total DD % MUST be computed and displayed continuously, sign and color following profit/loss. Observed formulas:
```text
TotalDD% = 100 * (Equity - InitBal) / InitBal
DailyDD% = 100 * (Equity - DayBal) / DayBal
```
`InitBal` is the displayed/account-scoped initial balance; `DayBal` is the account `DAYBAL` stored with `DAYKEY`. C001, C100 (with two open external positions, distinguishing equity from balance) and C108 fit these formulas. The exact roll-over instant of `DAYBAL` (server midnight vs first expert tick) is ASSUMED to be the first expert evaluation after the server date changes.
- **Acceptance:** C001, C100 and C108 DD values match the formulas within 0.01%; sign/color follows sign; C100 contains open positions and proves equity is the base.
- **Source:** 001-C001, 002-C100/C108, runtime evidence R-05/R-07. **Status:** proven formula / ASSUMED roll-over instant.

#### FR-030 PROFIT LIMIT
Toggle + % edit; input `InpDailyProfitLimit=3.0`, captured panel 0.5. Tooltip: "Allowed daily PROFIT (%). When reached: everything is closed and no new trade can be opened until the next day." LOCKED state is captured (`PPUI_BTN_PLIMIT` text `LOCKED`, state=1, C108). Live behavior is observed with exact templates:
`ABF Expert: daily profit <profit>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.`
`Alert: ABF Expert: daily profit limit reached (<profit>%) - all trades closed, no new trades today.`
`ABF Expert: the order was NOT placed - the daily profit limit (PROFIT LIMIT <pct>%) has been reached - new trades are blocked until the next trading day.`
`ABF Expert: daily profit is below the <pct>% limit - profit lock released.`
- **Acceptance:** C108 LOCKED; live close/alert/block/release sequences match the templates; no new entries while locked.
- **Source:** 001-C001, 002-C108, local Experts log 2026-12-09/11/14, runtime evidence R-01. **Status:** proven.

#### FR-031 RISK GUARD
Toggle (captured inactive, background 4471351), input `InpMaxLossPct=3.0`. Tooltip: "Risk Guard: when the TOTAL floating loss of the open trades (or a single trade) reaches this % of the balance, the trades are closed". Live trigger is observed with exact log:
`ABF Expert: risk guard closed ALL trades - total floating loss <loss>% of balance (limit <pct>%).`
- **Acceptance:** inactive default; live trigger closes all owned trades and logs the exact template (three observed firings).
- **Source:** 001-C001, preset, runtime evidence R-01. **Status:** proven.

#### FR-032 AUTO-CLOSE DD
`InpAutoCloseDailyPct=4.8`, panel edit `PPUI_EDIT_AUTOCLOSE`. Tooltip: "Allowed daily loss (%). When reached: everything is closed and no new trade can be opened until the next day." Live trigger is observed with exact templates:
`ABF Expert: daily loss <loss>% reached the <pct>% limit - all trades closed, new trades blocked until the next day.`
`Alert: ABF Expert: daily loss limit reached (<loss>%) - all trades closed, no new trades today.`
`ABF Expert: daily loss <loss>% is below the <pct>% limit - DD lock released.`
- **Acceptance:** live trigger/lock/release sequence matches templates; all owned trades close.
- **Source:** 001-C001, preset, runtime evidence R-01. **Status:** proven.

#### FR-033 Entry blocking while locked
While locked by FR-030/FR-032, entry paths (SET, scalp drag) MUST refuse. The LOCKED state is captured (C108) and live blocked attempts are observed:
`ABF Expert: the order was NOT placed - the daily profit limit (PROFIT LIMIT <pct>%) has been reached - new trades are blocked until the next trading day.`
`ABF Expert: the order was NOT placed - the daily loss limit (AUTO-CLOSE DD <pct>%) has been reached - new trades are blocked until the next trading day.`
- **Acceptance:** LOCKED state plus live block messages; no order is sent.
- **Source:** 002-C108, runtime evidence R-01. **Status:** proven.

#### FR-034 Daily / Max DD limits
Edits `PPUI_EDIT_DD_DAILY` (captured 5.0) and `PPUI_EDIT_DD_MAX` (captured 12.0) with labels "Daily limit %:" / "Max %:"; inputs `InpDailyDDLimit=5.0`, `InpMaxDDLimit=12.0`. Both values are editable raw text and persist per symbol+magic in global state (`ddd`/`ddm`); they survive preset reload until edited (R-05/R-32). Observed effect on entry/close/display: **none** at tested exceeded values. With default Max12 and displayed Total DD ?18.07% (and open owned positions persisting for minutes), no lock, Alert, journal message or chart-color change occurred and new pending orders were accepted. Editing Daily to0.1 with Daily DD ?0.36% and Max to0.1 with Total DD ?18.26% likewise produced no block/close/alert; C178 pending order was accepted; fields restored to5.0/12.0 C183. The earlier assumed entry-blocking/close semantics are contradicted and removed; clone must implement the two persisted controls without enforcing entry-block or auto-close from them.
- **Acceptance:** fields/defaults present and editable; persisted values survive re-attach; no entry-block, close or alert at displayed Daily DD below Daily limit or Total DD below Max limit in the observed reference.
- **Source:** 001-C001, preset, live raw captures C174?C183/C159/C230, runtime evidence R-05/R-32. **Status:** proven observed behavior (no-enforcement); no blocking claim.

## 9. Chart tools

### 9.1 Rules common to all tools

#### FR-035 Buttons and sub-buttons
Each tool is toggled by its panel button (coordinates in Appendix B at zoom 1.0). Active = green background 7457838; inactive = gray 4471351. Multi-timeframe tools have a group button plus independent sub-buttons. On an H1 chart the four sub-button texts are `H4`, `D1`, `W1`, `-` (no `MN1`; the meaning of `-` is unresolved).
- **Source:** 001-C001–C003/C014, 002-C025, C130. **Status:** proven.
- **Acceptance:** Button on/off colors and sub-button labels match dumps including H4/D1/W1/- on H1

#### FR-036 Draw, refresh, cleanup
Tools draw on toggle-on and refresh on each new bar of the chart timeframe. Toggle-off MUST delete exactly that tool's own objects (ON/OFF dump diffs return to baseline). Per-tool object **name prefixes are a contract** (OBJECTS visibility and cleanup key off them; fixtures compare names), so the clone MUST use the same prefixes.
- **Source:** 002-C025–C108. **Status:** proven toggle diffs.
- **Acceptance:** Each tool ON/OFF pair diff returns baseline; object names match prefixes

#### FR-037 Timeframe-slot naming (not uniform)
- EMA / FIBO / POC on an M1 chart: slot 0 = current chart TF, 1 = M5, 2 = M15, 3 = M30, 4 = H1.
- Trendlines: TF in the name (`ABFTL_M1_R`, `ABFTL_M5_R`).
- Higher-TF candles `ABFTFC`: slots 0..3 = first..fourth sub-button (M5/M15/M30/H1 on M1); no current-TF slot.
- **Source:** 002-C025/C027, C035/C037, C045/C047, C055/C057, C067/C073. **Status:** proven.
- **Acceptance:** Slot names verified per family: EMA/FIB/POC 0..4, TL TF names, ABFTFC 0..3

#### FR-038 Immediate toggling
In session 002 the bottom-row toggles (SUPPLY/DEMAND, CANDLE TIMER, KEY LEVELS, SESSIONS, ICHIMOKU) responded laggy to *synthetic* clicks (missed clicks; one click hit SUPPLY/DEMAND instead of CANDLE TIMER). This is not proven reference behavior. The clone MUST toggle immediately.
- **Source:** 002-C089–C091, C092/C094/C096/C099/C104/C106, manifests. **Status:** ASSUMED (ratify in the first plan).
- **Acceptance:** Clone toggles immediately; synthetic-click lag documented as harness artifact in plan

### 9.2 Core tools

#### FR-039 Trendlines (`PPUI_BTN_TLINES`, subs `PPUI_BTN_TLH0..3`)
One resistance ray `ABFTL_<TF>_R` and one support ray `ABFTL_<TF>_S` per enabled TF; trendline type 2 (ray), style 0, TF color/width; row labels `ABFTL_ROW_0/1` show `<TF> res  xN` / `<TF> sup  xN` (two spaces before `xN`, Segoe UI Semibold 9) iff `InpTLShowTouches=true` (C117/C118: labels omitted when false).
- **Fixture-verified rule (R-25):** use the exported closed bars (drop last forming row); strict ?3-bar fractal pivots; both anchors are same-side pivots with age <140 closed bars (observed range 137?141), resistance descending/support ascending; evaluate the line linearly in **bar index** over **all** closed bars, extrapolated both sides. Validity: max wick overshoot after anchor1 ? 2?T; max close overshoot after anchor2 ?0. Touch count = same-side pivots in last220 closed bars within `T = factor_tf ? ATR14_closed`; chosen factors M1 .20, M5 .16, M15 .16, M30 .16, H1 .15 (feasible intervals in R-25). Select maximum touch count (?2), tie-break most recent anchor2 then oldest anchor1. Reproduces 50/50 touch counts, 50/50 anchor pairs allowing the C003 closed-bar race (49/50 standard snapshot), 50/50 pivot/prices, 48/48 labels.
- **Acceptance:** Trendline rays and row labels match captures; 50/50 touch counts and anchors (C003 race explained); labels omitted when InpTLShowTouches=false C117.
- **Source:** 002-C025?C034, C117/C118, preset, runtime evidence R-25 + `R-25-trendlines-fit.tsv`. **Status:** proven with bounded ATR tolerance factors.
#### FR-040 EMA
The group button draws all five EMAs (`InpEMA1..5` = 20/60/100/200/400) on the current TF as per-bar segments `ABFEMA_0_<periodIdx 0..4>_<segIdx>` plus end labels `ABFEMA_0_<periodIdx>_T` (≈300 segments per period at `InpEMABars=300`; C035 has 1505 objects = 5×301) and a movable labels box `ABFEMB_BG`, `ABFEMB_GRIP`, `ABFEMB_C0..C4` (7 objects). A higher-TF sub-button draws **all five** EMAs of that TF (C037, M5: 320 objects = 5×63 segments + 5 `_T`; not EMA1 only). Changing `InpEMA1` 20→50 updates box and label names (C109). Colors are per-object from fixtures.
- **Source:** 002-C035–C044, C109/C110, preset. **Status:** proven.
- **Acceptance:** Group C035 objects and M5 sub-button C037 all-five-period objects match; EMA1→50 updates labels

#### FR-041 Fibonacci
Seven levels (0.000/0.236/0.382/0.500/0.618/0.786/1.000) on the last confirmed swing: `ABFFIB_<slot>_L0..L6`, texts `ABFFIB_<slot>_L<idx>T`, legend `ABFFIB_<slot>_LEG`, golden-zone rectangle `ABFFIB_<slot>_ZONE` between `InpFibGoldenFrom..To` (.618/.786) — 16 objects per slot (C045). Lines extend `InpFibExtendBars` bars past the swing end (C111: 25→100 verified).
- **Swing rule (proven by R-18 fixture fit):** use a strict fractal pivot with `InpFibSwing=8` bars on each side; choose the most recent confirmed high and low, which must be an opposite pair; direction is chronological (`low→high` or `high→low`); levels are interpolated from high at 0.000 to low at 1.000; the golden zone is the rectangle between the 0.618 and 0.786 levels. Across C045/M1, C047/M5, C049/M15, C051/M30 and C053/H1, both leg endpoints match the ±8-bar fractal pivots exactly. C111 (extend 25→100) changes line extension only.
- **Source:** 002-C045–C054, C111/C112, preset, runtime evidence R-18. **Status:** proven.
- **Acceptance:** 16 ABFFIB objects per slot; all seven levels/zone formulas; leg endpoints equal the last confirmed ±8-bar opposite fractal pair in all five timeframe fixtures; extend 25→100 changes line length only.

#### FR-042 POC
One horizontal POC line `ABFPOC_<slot>_L` + label `ABFPOC_<slot>_T` (text `POC` for current slot, `<TF> POC` for higher slots) per slot, slot0 = chart TF and slots1..4 = M5/M15/M30/H1.
- **Fixture-verified rule (R-26):** window = `InpPOCBars` bars (default100; C115 variation300) starting at object `time1` inclusive (live M1 snapshots can be one bar stale); `lo=min(low)`, `hi=max(high)`, `step=(hi-lo)/InpPOCBins` (default120); each bar's `tick_volume` is split equally among every integer bin from `floor((low-lo)/step)` to `floor((high-lo)/step)` inclusive (clamped `[0,B-1]`); POC price = `round(lo + (argmax_bin+0.5)*step, 2)`. Exact match 30/30 prices across fixture+live slots; other attribution methods fail. Geometry/colors: line type2 style0 width2 tooltip literal `\n`, time1=oldest window bar, time2=shared redraw/current timestamp; text type101 anchor4 Segoe UI 8; light colors slot0..4 `14440985,24535,13107360,3309568,2954440`, dark `16742697,37375,16466144,5490688,4462591`.
- **Acceptance:** 30/30 POC prices and objects match `R-26-poc-objects.tsv`; 100?300 bars moves POC price.
- **Source:** 002-C055?C064, C115/C116, preset, runtime evidence R-26. **Status:** proven.
#### FR-043 Higher-TF candles
Sub-buttons `PPUI_BTN_TFC0..3` overlay the last `InpTFCandleCount` (30) candles of that TF as triplets `ABFTFC_<slot>_<i>_B/L/U` (body/lower/upper), spaced by `InpTFCandleGapPct`, fill strength `InpTFCandleOpacity`. C113: count 30→10 yields 30 objects. The label `PPUI_L_TFC` is **not** a button (clicking the group row is a no-op, C065/C066); there is no current-TF candles button.
- **Source:** 002-C065–C074, C113/C114, preset. **Status:** proven.
- **Acceptance:** ABFTFC triplets count 30→10 =30 objects; label click no-op; slot 0..3 mapping verified

### 9.3 Price-action tools

#### FR-044 FVG and IFVG
FVG: zones `FVGQS_MT5_R_<id>`, labels `FVGQS_MT5_S_<id>`, `FVGQS_MT5_DASH` (`? <xx.xx> away`); tooltip template `FVG Quality Score: {total}/100 ({grade})\nDisplacement: {D}/25\nVolume Delta: {V}/25\nContextual: {C}/25\nStructural: {S}/25\nState: {state}`. IFVG: `ABFIFVG_F_<i>` zone, `ABFIFVG_L_<i>` label (`IFVG BULL  |  retests <n>`), `ABFIFVG_M_<i>` 50% line, `ABFIFVG_O_<i>` outline (4 objects per zone).
- **FVG fixture-verified rules (R-27):** source M1 only; 3-bar gap a=i-2,b=i-1,c=i: bull `low[c]>high[a]` (top=low[c],bottom=high[a]), bear `high[c]<low[a]` (top=low[a],bottom=high[c]); time1=a time, time2=last bar+20min; R rectangle type20 width1 style0, S label type101 anchor1 price1=midpoint Arial9, light/dark colors per R-27, build6380 label `A 67`, build6410 two leading spaces `  A 58`; grade A iff `C>=12 AND S>=15` else B (41/41); total=D+V+C+S verified; state fill after c (bull `(top-min(low_later))/(top-bottom)`, bear mirror): Fresh <=0, Tested 0<fill<=0.8616, PartiallyFilled cutoff bounded (0.862,0.911] (0.9 fits all), fill>=1 removed; V solved 41/41: R20=tick_volume[b]/mean(tick_volume of 20 bars ending at b inclusive), base 12/14/17/20 at R20 <1.0 / <1.5 / <2.0 / >=2.0, +5 iff vol[prev]<vol[a]<vol[b], V=min(25,base+bonus) (`R-27b-fvg-volume-delta.tsv`). **Bounded unresolved internals:** D values {12,13,14,15,16,17,19,22,25} strongest features gap/ATR14 r=.806, body/TR14 r=.772, efficiency*(gap+body)/ATR r=.869; C values 1..13 best EMA30-slope percentile/MACD/M5 CCI proxies RMSE~2; S values {0,4,8,10,12,15,17,18,20,25} capped25, M5 CCI r=.779; no exact D/C/S formula is claimed. Display suffix is 0-based index among last200 raw 3-bar gap candidates; all shown are unbroken and in-buffer (103/103), but 15 unbroken in-buffer candidates are excluded across captures and no exact residual filter was proven; `DASH` format/geometry exact, numeric value depends on snapshot price and is not derivable from bars.
- **IFVG fixture-verified rules (R-28, 28/28):** original M1 FVG opposite direction; inversion at first bar after pattern c whose close crosses far side (bear gap close>top -> bullish; bull gap close<bottom -> bearish), time1=inversion bar, bounds unchanged; invalidated by later close back beyond original side; retests = contiguous touch episodes on closed bars after inversion excluding snapshot forming bar (high>=lo && low<=hi), exact 28/28; F/O rectangles time2=last bar+40min, M 50% line type2 style2, L text `IFVG BULL  |  retests N` / `IFVG BEAR  |  retests N` anchor2/0 at time2-36min; exact tooltips/colors in R-28.
- **Acceptance:** FVG 14R+14S+DASH and IFVG 4 objects/zone match C075/C077; 41/41 detection/grade/state/V, 28/28 IFVG core; D/C/S/filter/DASH residuals bounded per R-27/R-28.
- **Source:** 002-C075-C078, live C003/C004/C007/C019/C020/C022/C023, runtime evidence R-27/R-27b/R-28. **Status:** proven source/detection/bounds/grade/V/state/IFVG; D/C/S component formulas, residual FVG display filter and DASH value bounded but not exact (not claimed parity-proven).

#### FR-045 BOS / CHoCH
Shared pool `ABFSTR_L_<i>` + `ABFSTR_T_<i>` (text `BOS` or `CHoCH`, exact mixed case). C079 BOS: indices {0,2,4,7,9,11,13,14,15}, line style 1, width 1, color 4536050. C081 CHoCH: disjoint set {1,3,5,6,8,10,12,16,17}, style 0, width 2, color 8493320. The pool is partitioned by index but **not by index parity**.
- **Definitions (tooltips, normative):** BOS — price *closes* beyond the last real swing high (uptrend) / low (downtrend), trend continues. CHoCH — price closes beyond the protected low (uptrend) / high (downtrend), trend changing.
- **Fixture-verified rules (R-20):** every one of the 18 C079/C081 lines starts at a strict ±5-bar fractal pivot (also ±3); the line ends at the first M1 bar whose close crosses that pivot price; direction is bullish for a close above the pivot high / bearish for a close below the pivot low. The BOS/CHoCH type matches running trend state across all 18 chronological indices: BOS continues the current trend, CHoCH flips it; at the start of this capture pool the running trend is bearish (index 0 is BOS bearish). Index assignment is chronological 0…17 across both styles.
- **Source:** 002-C079–C082, 001-C001 tooltips, runtime evidence R-20. **Status:** proven (objects/definitions + fixture-verified swing/break/type/index rules; initial trend carry-in is bearish at the observed pool start).
- **Acceptance:** BOS/CHoCH objects, exact text case and style/width/colors match C079/C081; all 18 lines match ±5 pivot start, first-close break bar, direction and BOS/CHoCH trend-state sequence in R-20.

#### FR-046 Order Block
`FM_OB_MT5_<i>_ZONE/MID/TEXT` per zone - 5 zones = 15 objects (C083). TEXT patterns: `BUY | C | 656 | FRESH`, `SELL | C | 577 | BROKEN`, `SELL | C | 473 | BROKEN`, `SELL | C | 485 | BROKEN`, `BUY | B | 1227 | TOUCHED x1 | COMBINED`.
- **Fixture/follow-up verified (R-29/R-35):** zone type20, MID type2, TEXT type101 anchor8 Tahoma8; mid=(top+bot)/2, bounds/text/time2/state FRESH/TOUCHED xN/BROKEN match 27/27 (non-combined state 24/24); every displayed raw member is a strict w=5 BOS candidate whose anchor is the extreme candle over [pivot..first close-break], anchor itself strict >=6-bar fractal pivot, pivot->break gap >=11 bars, anchor->break <=24 bars (18 members, 9 captures); combined zones = union bounds, earliest time1, additive member touch sum (C083 and C003 x1+FRESH=x1), appended last, combined score consistent with member sums. Exact grade/score/selection residuals: candidate universe 294-309 per capture, invariant funnel leaves 8-15 per direction vs 3 displayed raw per direction; single-feature thresholds, liquidity sweep, FVG confluence, top-3-by-displayed-score, latest-pivot/global-extreme/zigzag state machines and state cap do not explain shown/excluded sets; score static per zone with volume-dominated proxy (r=.970 vs avg leg volume, ratio~2.9, range2.37-3.32; no exact formula, RMSE~18-35); grade is not a static score threshold (same zone 1057 B->A, 904 C->B across captures) and correlates with rolling candidate-pool percentile of volume proxy (720-bar: A~100%, B~83-96%, C~0-73%) though exact thresholds/pool are unproven. These scoring/grading/selection residuals are bounded, not parity-proven.
- **Acceptance:** 15 OB objects with captured text strings; 27/27 geometry/bounds/state/text and 18/18 member invariants match; residuals recorded as bounded in R-29/R-35.
- **Source:** 002-C083/C084, live C003/C004/C022/C023, runtime evidence R-29/R-35. **Status:** proven objects/geometry/anchor-invariants/aggregation; exact score formula, dynamic grade thresholds and selection filter bounded but not proven.

#### FR-047 Supply / Demand
Per zone: `ABFZ_O_<i>` (mother-candle zone rectangle), `ABFZ_R_<i>` (rectangle), `ABFZ_T_<i>` (label, pattern `M1  DEMAND  B  x14`, tooltip `M1 DEMAND - mother candle zone - grade B (touched 14x)`) ? 17 each =51 objects (C087). Button tooltip: "Mother-candle zones on this timeframe and ALL higher ones: a strong candle, then an opposite-color candle fully inside it (grade A) or slightly out of it (grade B)?" (truncated in dump).
- **Fixture-verified rule (R-30):** all eight TF slots M1/M5/M15/M30/H1/H4/D1/W1; for bars i, mother=i, opposite=i+1, confirmation=i+2 (age lookback ?2400, observed cutoff in (2334,2489]) ? DEMAND mother bullish, opposite bearish, confirmation bullish closing above mother.close; SUPPLY mirror; bounds = mother high/low. Grade A iff opposite high?top and low?bottom; else grade B iff opposite body inside bounds, `out=max(0,opp.high-top,bottom-opp.low) ?0.25*(top-bottom)`, opposite body/range ?0.25. Strong-mother gates: mother body/range ?0.5; body ?0.7?ATR14; range ?1.0?ATR14; body ?1.3?avgbody20; opposite range ?mother range; mother tick_volume ?0.8?avgvol20; confirmation body ?0.45?ATR14 (ATR14/avgbody20/avgvol20 = simple SMA including mother). Active if no later bar closes below bottom (DEMAND)/above top (SUPPLY); touch episodes count contiguous overlapping bars j?i+3 with high?bottom and low?top, on bars before snapshot M1 bar (`time2?40min`); time2=snapshot+40min. Colors/styles/themes and labels match all142 instances; `R-30-supply-demand-zones.tsv` has all142 rows.
- **Acceptance:** 51 SD objects in C087; all 142 captured instances across 6 captures/TFs match bounds/grade/state/touch/geometry/colors; touch checks 90/90 M1..H1.
- **Source:** 002-C087/C088, 001-C001 tooltip, runtime evidence R-30 + `R-30-supply-demand-zones.tsv`. **Status:** proven with bounded lookback interval.
#### FR-048 RSI 3-Push Divergence
C106 draws `PP_RSIDIV_BULL_<thirdPivotEpoch>_L1/L2` type2 segments plus `_LBL` text `3-PUSH BULLISH DIV`; C085 draws nothing when no qualifying triplet exists. Bear equivalents `PP_RSIDIV_BEAR_*` draw `3-PUSH BEARISH DIV`.
- **Fixture-verified rule (R-22):** Wilder RSI(14) on M1 closes (C025 values match exactly; other periods fail); strict ?5-bar fractal pivots on closed bars; three consecutive pivot highs with strictly higher prices and strictly lower RSI values (bear) or pivot lows with strictly lower prices and strictly higher RSI (bull). Selected pattern is the latest qualifying triplet in the recent window (exact recency/lookback constant not uniquely pinned; C085 no qualifying triplet). Segments join consecutive pivot prices at exact RSI pivot points: style0 width2, color chart down `4536050` bear / chart up `8493320` bull (theme roles in R-21); label type101 at third pivot, bullet color matches, text exact. `InpShowRSIWindow=true` adds 5 objects: `_R0/_R1/_R2` labels at `RSI+3` (one-decimal RSI, Arial8, type101) and `_RL1/_RL2` segments joining exact RSI values (type2 style0 width2); default false draws only the 3 chart objects. `docs/verification/evidence/R-22-rsi-divergence.tsv` 34 rows all pass.
- **Acceptance:** C106 bullish anchors/objects; C025 bear + window objects; C003 bear; C085 no draw; sub-window appears only when input true.
- **Source:** 002-C085/C086, C106/C107, C025/C022/C003, preset, runtime evidence R-22. **Status:** proven (latest qualifying triplet observed; exact recency constant bounded/unresolved).

### 9.4 Overlays

#### FR-049 Candle Timer
When ON add `DDH_CTIMER` (text e.g. `Candle 00:54`, at 1456,800) above the DD overlay (C090); remove when OFF (C091). Per-second update is inferred, not timed.
- **Source:** 002-C089–C091. **Status:** proven object/text / ASSUMED cadence.
- **Acceptance:** DDH_CTIMER present with Candle MM:SS text C090, absent C091

#### FR-050 Key Levels
Key Levels behavior is timeframe-gated and now captured at M1, H1, H4 and D1 (R-19):
- **M1:** no `ABFKL` objects at all (C092/C099; live M1 capture C003 also has none).
- **H1:** five lines + five texts: `PDH`, `NY H`, `Lon H`, `Lon L`, `Asia L`; line 0 style 1 solid color 31671, lines 1–4 style 2 dashed color 8222311 (C130).
- **H4/D1:** eight lines: `PMH`, `PWH`, `PDH` (same price as `Asia H` in the captured session), `Asia H`, `Lon H`, `NY H`, `PWL`, `PML`; labels collapse co-located levels (H4: `Asia H | PDH`, `Lon H | NY H`; D1 additionally shows the Asia/Lon/NY merged label). Month colour 9456261, week colour 11564591, PDH colour 31671, session colour 8222311; styles 1 for PDH and 2 for the others.
- The tooltip's previous day/week/month and last Asia/London/NY level families are therefore all represented on H4/D1; H1 uses its smaller five-level set. Exact D1/MN1 future transitions remain captured only for D1; M1 is a definite no-draw.
- **Source:** 002-C092/C099, C130/C131, live captures C017 (H4) and C018 (D1), 001-C001 tooltip, runtime evidence R-19. **Status:** proven (M1/H1/H4/D1 gating and week/month levels).
- **Acceptance:** M1 no ABFKL; H1 ten objects/labels/styles match C130; H4 eight lines/six labels and D1 eight lines/five labels match C017/C018; no `ABFKA`/unknown level prefix.

#### FR-051 Sessions
Full-height shaded rectangles `PP_SESS_<dayOffset>_<0..2>` for Tokyo/London/New York from the hour inputs (`InpSessionStyle=0`, `InpSessionCountdown=true`, `InpSessionLocalDST=true`). Bands: 13 server days offsets ?3..+9 (39 rectangles), colors Tokyo16441037/London14216395/NY12903162. With `InpSessionLocalDST=true` (December, server UTC+2): Tokyo02:00?11:00, London10:00?19:00, NY15:00?next00:00; `InpSessionLocalDST=false` moves closes one hour earlier (02?10,10?18,15?23) while opens unchanged. `InpTokyoOpen` 9?7 shifts Tokyo open 02:00?00:00 (C119/C120); SESSIONS OFF removes all39.
- **Countdown (R-23):** when `InpSessionCountdown=true` and session remaining minutes ? `InpSessionCountdownMin` (default5), a `DDH_SESS` text type102 (Segoe UI Semibold 9, color16742697, x1440 above Daily DD) shows `<Session> closes in  MM:SS` with **two spaces** after `in`; minutes are not capped at two digits (`London closes in  209:35` C026), seconds update once per second; default min5 hides at ~73min, min600 shows at73:20, min70 hides at73:xx while min80 shows at72:17; `InpSessionCountdown=false` removes `DDH_SESS` while keeping39 bands.
- **Acceptance:** 39 bands offsets -3..+9 colors; InpSessionLocalDST=false closes one hour earlier; countdown text/format/threshold/per-second updates match R-23.
- **Source:** 002-C104/C105, C119/C120, C026?C029, C040?C044, preset, runtime evidence R-23 + `R-23-sessions-countdown.tsv` (47 rows). **Status:** proven.
#### FR-052 Ichimoku
Default values (`InpIchiTenkan=9`, `InpIchiKijun=26`, `InpIchiSenkouB=52`, `InpIchiBars=150`) draw `ABFICH_T_*` and `ABFICH_K_*` lines (150 segments each, points ending at latest M1 bar; p=(highest high+lowest low)/2 over respective period), `ABFICH_CA_*`/`ABFICH_CB_*` cloud lines (count `Bars+Kijun`; displaced forward by Kijun: displayed p(t)=raw span(t?K); A=(Tenkan+Kijun)/2, B=SenkouB; CA holds A(t),B(t), CB holds A(t),B(t+1); cloud colors = round(alpha*input+(1-alpha)*background) per channel in MT5 COLORREF order with alpha=IchiCloudOpacity/100 against current chart background; equality sign excluded when rounded equal). `InpIchiShowSpans=true` adds A/B lines (176 default; 76 at Bars50) colored exact `InpIchiColBull/Bear`; `InpIchiShowChikou=true` adds `H` line of `close(t+K)` (124 default=Bars?K; 24 at Bars50) colored `InpIchiColChikou`; current forming bar can differ by a tick from later exported close. `InpIchiDShowTenkan/ShowKijun/ShowCloud=false` suppress families; `InpIchiTenkan=20` updates T; Kijun30/SenkouB60 updates K/A/B; custom colors exact (C034). `R-24-ichimoku-variants.tsv` (74 rows; malformed fixture C102 CB rows with seconds excluded) reproduces default 652 objects and all variations.
- **Acceptance:** C102 652 objects and C121 Tenkan change match; non-default spans/chikou/hide/period/opacity/colors match R-24.
- **Source:** 002-C102/C103, C121/C122, C032?C035, preset, runtime evidence R-21/R-24. **Status:** proven.

## 10. Themes, FF News, screenshot journal, OBJECTS

#### FR-053 Themes
TV DARK THEME / TV LIGHT THEME apply chart color sets instantly. Captured values (11 chartinfo properties including `color_stop_level`):

| Property | Dark | Light |
|---|---|---|
| background | 2234131 | 16777215 |
| foreground | 12498354 | 2234131 |
| chart_line | 12498354 | 8813432 |
| up | 10135078 | 8493320 |
| down | 5264367 | 4536050 |
| grid | 2957854 | 16446448 |
| volume | 7890010 | 13153450 |
| bid | 5264367 | 4536050 |
| ask | 10135078 | 8493320 |
| last | 16777215 | 2234131 |
| stop_level | 5264367 | 4536050 |

The terminal default theme equals the TV Light set (C108/C124/C125). Under R-21 all tool/text/panel families recolor with the theme; complete light/dark pairs are in `docs/verification/evidence/R-21-theme-palettes.tsv` (e.g. active timeframe `14440985?16742697`, `24535?37375`, `13107360?16466144`, `3309568?5490688`, `2954440?4462591`; `ABFSTR` bull `8493320?7457838`, bear `4536050?3951847`; `ABFZ` 16 role pairs; `PP_SESS` 3; `PP_RSIDIV`/FVG/IFVG/EMA/TL/FIB/POC/TFC/ICH; panel/DD roles; families constant across themes recorded e.g. `PP_NEWS` 15871). Cloud opacity blend exact: `round(alpha*input+(1-alpha)*background)` per channel (dark background2234131, light16777215), explicit line colors unblended.
- **Acceptance:** 11 chart color keys match dark/light; all tool/text palettes match R-21; cloud opacity blend exact against current background.
- **Source:** 002-C108/C123?C125, live theme captures C022/C023/C032?C035/C057, runtime evidence R-21. **Status:** proven.
#### FR-054 FF News
The toggle fetches `https://nfs.faireconomy.media/ff_calendar_thisweek.json` via WebRequest (URL must be in Tools > Options > Expert Advisors allowlist); consumed JSON fields title/country/date/impact/forecast/previous (live feed observed impact counts High21/Medium14/Low96). Plot objects: `PP_NEWS_T_<i>` texts + `PP_NEWS_L_<i>` vertical lines per unique event timestamp.
- **Filter:** `InpNewsIncludeMedium=false` (default) plots High only: live C047 =33 objects =21 T +12 L exactly matching High=21 JSON count; `InpNewsIncludeMedium=true` plots High+Medium: C048 =56 objects =35 T +21 L =21 High+14 Medium; Low96 always excluded.
- **Failure:** exact log line `ABF Expert: news WebRequest failed (error 4014). In MT5 go to Tools > Options > Expert Advisors, tick "Allow WebRequest for listed URL" and add: https://nfs.faireconomy.media`; retries every ?301 s (105 failure events, n=102 deltas min300.76s/max302.33s/mean301.47s, logs 2026-12-08/10/11). **No Alert line** was emitted near any failure (0 news/WebRequest Alert lines in all logs); earlier assumed Alert is contradicted.
- **Success/cache:** `ABF Expert: news loaded - <N> event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json` on fresh fetch (observed 21/23 events, C127 36 objects =23 T +13 L), or `ABF Expert: news loaded - <N> event(s) plotted (shared cache, <M> min old).` on reload; 5 fresh vs 11 shared-cache success logs. During a ~10-minute live NEWS-ON session after fresh fetch, no automatic fresh refetch at ~301s was observed; subsequent preset/toggle reloads reused shared cache (ages0?11min). Prior assumed success refetch timer is corrected to observed cache reuse.
- **Acceptance:** C126/C127 36 objects = 23T+13L; live C047 High-only 33 objects (21T+12L) and C048 High+Medium 56 objects (35T+21L); failure retry ~301s with no Alert; cache reload cache-age logs.
- **Source:** 002-C126?C128/C047/C048, journal-news/feed JSON, runtime evidence R-06/R-32/R-34 + `R-34-news-feed-cadence.tsv`. **Status:** proven fetch/retry/filter/cache/log behavior (no Alert, no observed success timer refetch).
#### FR-055 SCREENSHOT journal
Default off in C001; ON in Phase D. When ON, save a screenshot at every trade ENTRY and EXIT into `MQL5\Files\<InpShotFolder>` (default `ABF_Journal`) after `InpShotDelayMs` (1200). Toggling itself produces no screenshot/log (C129: four long clicks, no file). Original filenames follow:
`<Symbol>_<TF>_<YYYYMMDD_HHMMSS>_<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>.png`
and the log line is `ABF Expert screenshot saved: <ABF_Journal>\<file>.png`.
- **Observed:** original ENTRY/EXIT pairs at 07:35:02/07:35:19, 14:49:13/14:49:22 (50 % partial) and 14:50:48 (remaining 100 %), 16:19:22/16:23:16; C145/C152/C153/C165 copies confirm partial-close and full-exit screenshots.
- **Acceptance:** toggle alone creates no file; entry, partial exit and full exit create files with the observed naming/log line.
- **Source:** 001-C001 tooltip, 002-C129, C145/C152/C153/C165 manifests, runtime evidence R-01/R-04. **Status:** proven.

#### FR-056 OBJECTS
Toggles visibility of **all** chart-tool objects at once; the tooltip enumerates FVG, IFVG, BOS, CHoCH, key levels, order blocks, supply/demand, sessions, session-close lines, news, … Button state/color toggles (C002/C003). Visibility is session-only: after the C098 terminal restart the button is inactive/visible with 691 tool objects present; C099 captures the manually hidden state and C100 restores visible.
- **Exact tool prefix list (proven, R-15):** `ABFTL`, `ABFEMA`, `ABFEMB`, `ABFFIB`, `ABFPOC`, `ABFTFC`, `FVGQS`, `ABFIFVG`, `ABFSTR`, `FM_OB`, `ABFZ`, `PP_RSIDIV`, `DDH_CTIMER`, `PP_SESS`, `ABFICH`, `PP_NEWS`, `ABFKL`. `ABFKL` is observed on H1 (C130; Key Levels draws no objects on M1); `ABFKA` does not occur in any redacted capture or in the live all-tools dump and is removed from the list. Panel controls (`ABF_OBJ_BTN`, `ABF_TOGGLE_BTN`, `ABF_SHIFTMARK`, `ABF_TELEGRAM_TAG`) and DD overlay objects (`DDH_BOX`, `DDH_GRIP`, `DDH_DAILY`, `DDH_TOTAL`) are never hidden; setup/trade controls are not tool-prefix objects.
- **Acceptance:** restart yields visible OBJECTS; hiding/restoring via button matches C098–C100; live all-tools dump (R-15) contains only the listed tool prefixes (no `UNKNOWN` tool objects, no `ABFKA`); M1 Key Levels draws none and H1 C130 draws `ABFKL`.
- **Source:** 001-C002/C003, 002-C098–C100, C130, tooltip, runtime evidence R-05/R-15. **Status:** proven.

## 11. Diagnostics, hotkeys, persistence, sound

#### FR-057 Hotkeys
Active only when the KEYS toggle is on (default off, `InpKeysDefaultOn=false`). Mapping (from per-button tooltips): B=P.BUY, S=P.SELL, M=MARKET, D=DIR, E=SET, 1?4=25/50/75/100 %, R=RISK FREE, T=TRAIL STOP, P=PROFIT TRAIL, A=AUTO CLOSE, Q=SCALP DRAG, C=CANCEL, W=CLOSE PROFIT, L=CLOSE LOSS. Toggling KEYS changes its own background/state and tooltip (ON/OFF); other buttons' tooltips stay static saying OFF. KEYS OFF (gray) ignores plain keys; KEYS ON (green) processes tooltip keys (plain D toggles DIR SELL?BUY, plain P toggles PROFIT TRAIL, plain Q toggles SCALP; no order created).
- **Modifier matrix (`R-31`):** `InpHotkeyMod=0` disables hotkeys; `1` requires Ctrl+Shift; `2` requires Alt; tested values ?3 (`3,4,5,6,7,8,16,17,31`) behave identically to default3: unmodified key only, tested Shift/Ctrl/Alt/pair/triple combos ignored (Ctrl+D opens the terminal Data Window). Values outside tested set are not claimed. The assumption that `InpHotkeyMod=3` is reserved/unenforced is removed.
- **Auto-repeat:** synthetic WM_KEYDOWN repeats (repeat-count2/3/5 with previous-state bit, no keyup) toggled DIR on every repeat message; a single repeat-count10 message toggled once. No auto-repeat rejection is observed; repeat count is ignored and each KEYDOWN activates the hotkey.
- **Acceptance:** Hotkey mapping/tooltip values match; KEYS ON enables plain tooltip keys, OFF ignores; InpHotkeyMod 0/1/2/>=3 tested behavior; each WM_KEYDOWN activates including repeats.
- **Source:** 001-C001, C014/C015, preset, runtime evidence R-14/R-31 + `R-31-hotkeys-inputs.tsv`. **Status:** proven mapping/toggle/modifier/auto-repeat behavior for tested values.
#### FR-058 State persistence
Same contract as FR-006, extended to tool toggles: survive re-attach and restart via terminal globals keyed by `ABF_<symbol>_<account>_<state>`; no chart id (D-10 observed). Panel position/visibility, section states, tool states, sizing/risk values and the account initial balance are present in the reference global-state dump.
- **Acceptance:** global-state dump exposes the state suffixes; re-attach/restart restore the captured values; OBJECTS resets visible.
- **Source:** capture-log, 002-C098/C108, runtime evidence R-05. **Status:** proven.

#### FR-059 Experts journal messages
Journal messages are part of the contract. All templates below are now verified verbatim from runtime logs:
```text
ABF Expert: closed <n>% on 1 position(s).
ABF Expert: closed <n> position(s) in profit, <m> left open.
ABF Expert: closed <n> position(s) in loss, <m> left open.
ABF Expert: <n> position(s) set risk-free (SL moved to spread-safe breakeven).
ABF Expert: <n> position(s) skipped - too close to market/broker stop level, or not owned by this EA.
ABF Expert: <n> position(s) skipped (below broker's minimum volume step, or not owned by this EA).
ABF Expert auto close: <pct>% x <n> level(s) -> <vol> lots closed (ticket <ticket>)
ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even|1R|2R)
ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.
ABF Expert: <n> pending order(s) cancelled by the CANCEL button / its keyboard shortcut.
ABF Expert screenshot saved: <ABF_Journal>\<file>.png
```
- **Acceptance:** generated messages use these exact templates for the same events.
- **Source:** runtime evidence R-01/R-02/R-04/R-10; 002-C126/C127/C137/C140 journals. **Status:** proven.

#### FR-060 Sound
`InpSoundOnSessions=true` and the sound button/tooltip exist (C018/C019 toggled the button only). Audio assets are unrecoverable; per D-04 the clone ships no sound emulation. The optional trigger audit is waived by the owner decision and is not a release blocker.
- **Acceptance:** no sound emulation shipped; sound button state persists; no release claim about audio.
- **Source:** preset, 001-C001, C018/C019, D-04. **Status:** owner decision D-04 / waived.

# Part III — Quality, interfaces and verification

## 12. Non-functional, security and operations requirements

#### NFR-001 Performance budget *(ASSUMED, D-11)*
Tool toggles SHOULD complete (draw + cleanup) within 200 ms warm on the evidence-class machine; heavy tools (EMA group ≈1500 objects) within 1 s.
- **Acceptance:** timings measured during implementation; budgets recorded/tightened by ADR.
- **Source:** D-11 ASSUMED budget (no timing capture)
- **Status:** ASSUMED D-11

#### NFR-002 Code structure *(ASSUMED, D-09)*
Source files SHOULD stay below 300 lines, split by responsibility; exceptions by ADR. Becomes MUST only if the owner ratifies D-09. No DLL imports; no network beyond FR-054; no new dependency without owner-approved ADR.
- **Acceptance:** compile, no-DLL and no-extra-network checks pass.
- **Source:** D-09 ASSUMED; §6/§17; skill owner defaults
- **Status:** ASSUMED D-09

#### NFR-003 No orders on ambiguity
The expert MUST NOT send an order on ambiguous validation (unknown mode, invalid stops beyond the broker's answer, locked state). Failures surface as Alert + journal (FR-015, FR-059), never as silent retries with invented prices.
- **Acceptance:** ambiguous-validation tests send no order and emit Alert/journal.
- **Source:** FR-015/FR-059; skill evidence-first-parity
- **Status:** proven design requirement

#### NFR-004 Testable money math
All money-path math (sizing, partial rounding, RR labels, DD %) MUST be pure functions testable without MT5.
- **Acceptance:** unit tests cover each money path without a terminal.
- **Source:** §18; skill testing-and-quality-gates
- **Status:** proven design requirement

#### SEC-001 No private data in artifacts
No account numbers, balances, tickets, license data, credentials or machine paths in tracked files, shared evidence, committed logs or chat reports. Shared evidence MUST pass the redaction scan (FR-PRC-020): strip `autotrade*` history objects, mask digit runs ≥ 6 in journal excerpts, replace license texts, exclude private screenshots. This SRS keeps license texts `<redacted>`.
- **Acceptance:** redaction scan + manual grep clean.
- **Source:** SEC-001; skill security-privacy/evidence-first-parity; redaction script
- **Status:** proven policy

#### SEC-002 Single outbound call
The only outbound network call is the FR-054 WebRequest GET to the allowlisted faireconomy host. No analytics, update checks or other services.
- **Acceptance:** network audit shows only that request.
- **Source:** §13/§17; FR-054; capture journal-news
- **Status:** proven policy

#### SEC-003 History scan before publication
Before any publication, scan the tree **and** history for private material (the predecessor repo was deleted and recreated twice over residual license metadata). A clean tree does not prove clean history.
- **Acceptance:** Tree + history scan clean before any publication; clean tree alone not accepted
- **Source:** §19 Phase 0 note; skill security-privacy
- **Status:** proven policy

#### SEC-004 Own positions only
The expert MUST act only on its own magic positions/orders; foreign positions are skipped. The entry-blocking lock contract (FR-030/FR-033) MUST NOT be bypassed.
- **Acceptance:** live tests show foreign / magic-0 positions untouched and locked state blocks entries.
- **Source:** FR-016/FR-030; capture-protocol §6; manifest safety notes
- **Status:** proven policy

#### OPS-001 Compile gate
MetaEditor CLI compile: **0 errors, 0 warnings** for any release candidate.
- **Acceptance:** MetaEditor CLI compile log shows 0 errors, 0 warnings
- **Source:** §6; capture-protocol compile gate · owner default
- **Status:** proven release gate

#### OPS-002 CI gate
CI MUST run `scripts/check_traceability.py --check`, `scripts/check_state.py` and the fixture-parity suite on every PR.
- **Acceptance:** CI job runs traceability --check, state check and fixture-parity suite
- **Source:** §18/§20; skill delivery-workflow CI gates
- **Status:** proven release gate

## 13. Interfaces

| Interface | Contract |
|---|---|
| MT5 trading API | `OrderSend`/CTrade (market, pending, modify, close); magic filtering; comments per FR-011; broker retcode texts surfaced verbatim in Alerts/journal (10016/10018/10031 and validation failures observed; unknown codes use the same fallback) |
| Chart objects | Buttons/edits are rectangle-label/edit-label objects (Appendix B); tools use trend/rectangle/hline/text objects (§9). **Object names are contract** |
| WebRequest | `GET https://nfs.faireconomy.media/ff_calendar_thisweek.json`, allowlist required (FR-054); consumed fields title/country/date/impact/forecast/previous as proven in R-32/R-34; failure/retry/cache logs in FR-054 |
| Files | Screenshot PNGs to `MQL5\Files\<InpShotFolder>\` (FR-055; original naming/log line proven). No other file I/O observed; persistence is globals-based (D-10) |
| Terminal clock | Server time drives day boundaries, sessions and candle timer (DD formulas and session band/DST conversion proven; countdown proven by R-23) |

## 14. Verification strategy

#### FR-TST-001 Fixture-parity diffing (primary acceptance)
For each golden capture, with the same bars and inputs, dump the clone's objects with the same capture tooling and diff against the reference dump: names/types exact; times bar-exact; prices within 1 tick; colors/fonts/styles exact; texts exact (license and countdown values masked). Tolerances are recorded per feature in its plan **before** implementation.
- **Acceptance:** fixture-diff report in CI.
- **Source:** skill evidence-first-parity.md; §18
- **Status:** proven process rule

#### FR-TST-002 Pure-logic unit tests
Cover sizing, partial-volume rounding (floor to step, sub-minimum skip), RR label and quick-RR/lock controls, DD percentages (formula proven) and session-time conversion and countdown (R-23). Tests encode *derived* rules with derivation notes — never the implementer's guess presented as reference truth.
- **Acceptance:** Pure-logic unit tests exist for each named money path once OPENs close
- **Source:** §18; skill testing-and-quality-gates
- **Status:** proven process rule

#### FR-TST-003 Live smoke tests
Open market, owner present, 0.01–0.04 lots, cleanup verified; cover fills, broker-side SL/TP, partial deals, screenshot file creation. The Strategy Tester is not a reference oracle (verified in R-09: the reference runs there with `LICENSE INACTIVE` and disabled controls).
- **Acceptance:** Live smoke test evidence recorded with cleanup counts; tester limitation verified (R-09)
- **Source:** §18; capture-protocol §6; runtime evidence R-09
- **Status:** proven process rule / verified tester limitation

#### FR-TST-004 Per-feature Definition of Done
Fixture diff green (or listed deviations), scoped gates green, state/traceability updated, risks/limitations recorded. Self-tests alone never close a parity feature.

- **Acceptance:** Feature DoD checklist includes fixture diff, gates, state/traceability, risks
- **Source:** §18; §21
- **Status:** proven process rule

# Part IV — Engineering process

## 15. Process requirements for implementing agents

Normative for every agent/model that implements, reviews or verifies this product. Toolchain: professional-engineering skill v2.x, REA, Codebase Memory, Spec Kit, Git/GitHub. Status of all `FR-PRC-*`: **process**.

### 15.1 Tiering

- **FR-PRC-001** Work is **Tier 3** (greenfield parity clone, money/order paths, multi-session). Phase 0 artifacts come first (constitution, this SRS archived verbatim with SHA-256 in `specs/state.json`, small feature specs/plans/tasks, traceability, CI), then one task at a time. Small fixes scale down, but never skip inspection, tests or evidence on order/risk/money paths.
  - **Acceptance:** tier stated in task/PR.
  - **Source:** skill v2.0.0 §1–2; delivery-workflow.md
  - **Status:** proven (process)
- **FR-PRC-002** Classify every change T0–T3 in one line before acting; escalate on any risk signal (money, security, irreversible operations, poorly understood behavior).
  - **Acceptance:** Change classified T0–T3; escalation recorded when risk signal present
  - **Source:** skill v2.0.0 §1
  - **Status:** proven (process)
- **FR-PRC-003** Ponytail `full`: smallest *complete* change, reuse existing mechanisms, no speculative abstraction. Minimalism never justifies guessing semantics or skipping evidence.
  - **Acceptance:** Task/PR records smallest complete change, reused mechanism, no speculative abstraction
  - **Source:** ponytail skill (full) via skill v2.0.0 §5
  - **Status:** proven (process)

### 15.2 Codebase Memory (graph-first)

- **FR-PRC-004** Structural discovery is graph-first (`search_graph`, `trace_path`, `get_code_snippet`, `query_graph`, `get_architecture`), after confirming the project/generation (`list_projects`/`index_status`) and coverage (`check_index_coverage`) of every cited path. Grep/source is the fallback for literals, configs and flagged gaps only.
  - **Acceptance:** Graph queries + project/freshness/coverage recorded before structural edit
  - **Source:** skill v2.0.0 §2/§4; codebase-memory skill; project abf-expert index_status ready 2026-12-14
  - **Status:** proven (process)
- **FR-PRC-005 (STOP RULE)** If Codebase Memory is unavailable, disconnected or its index cannot be verified fresh: **stop development and report the blocker.** Rebuilding the index is allowed; proceeding grep-only is not; never claim graph coverage you lack. *(Owner rule, 2026-12-14)*
  - **Acceptance:** Missing/blocked graph toolchain stops development and is reported, not bypassed
  - **Source:** owner rule D-07; skill v2.0.0 ?2/?4
  - **Status:** proven (process)
- **FR-PRC-006** Known limitation: the index may not expose MQL5 symbols (`.mq5/.mqh`). Verify per project; where the graph cannot expose MQL5 structure use source reads and say so in evidence. The stop rule covers toolchain unavailability, not this parser limitation. State at writing: project `abf-expert` exists, tools reachable, reindexed 2026-12-14 (2 nodes — no product source yet; `tools/` and `docs/` excluded).
  - **Acceptance:** MQL5 parser limitation recorded; source fallback disclosed in evidence
  - **Source:** FR-PRC-004 state check 2026-12-14; MQL5 parser coverage evidence (to be recorded)
  - **Status:** proven (process)

### 15.3 REA and anti-fabrication

- **FR-PRC-007** Use REA for artifact/runtime/behavioral evidence whenever it can answer. The reference `.ex5` is recorded **unsupported** by REA — document that, never waive it silently, never claim recovered source.
  - **Acceptance:** REA target support checked and limitation recorded; no fabricated REA claims
  - **Source:** skill evidence-first-parity.md; REA skill; target-support record (EX5 unsupported recorded)
  - **Status:** proven (process)
- **FR-PRC-008** Where REA cannot parse the reference, evidence comes from runtime observation under a frozen environment: isolated before/after captures (one variable at a time), object dumps, screenshots, journal excerpts, failure-mode captures. An assumption is not evidence.
  - **Acceptance:** Evidence cites frozen capture manifests/dumps; assumptions labelled
  - **Source:** skill evidence-first-parity.md; capture manifests
  - **Status:** proven (process)
- **FR-PRC-009 (Anti-fabrication)** If evidence does not determine a rule, record it as `OPEN-nnn`; an owner-ratified safe default is `ASM-nnn` (§17) and MUST be labelled non-parity until its verification passes. Presenting a generic/textbook version of an unobserved feature as proven parity is still fabrication, even if self-written tests pass.
  - **Acceptance:** Undetermined rule is OPEN and blocks feature/release claim
  - **Source:** skill evidence-first-parity.md; ?17 OPEN list
  - **Status:** proven (process)

### 15.4 Spec Kit

- **FR-PRC-010** Before product code: archive this file verbatim to `docs/source/` with SHA-256 in `specs/state.json`; write `.specify/memory/constitution.md` from §15–§16 and §4; then one small feature folder per capability `specs/NNN-name/{spec,plan,tasks}.md` (<150 lines each) copying requirement IDs from this SRS.
  - **Acceptance:** SRS archived with hash; constitution + feature specs/tasks created before product code
  - **Source:** skill delivery-workflow.md Phase 0; §20
  - **Status:** proven (process)
- **FR-PRC-011** Per-feature lifecycle: `specify → clarify → plan → tasks → analyze → implement` (+ `checklist`/`converge` when warranted). Unclear items become `[NEEDS CLARIFICATION]` plus rows in `docs/open-questions.md`, never invented facts.
  - **Acceptance:** Feature lifecycle stages recorded; unclear items become [NEEDS CLARIFICATION] + open-questions rows
  - **Source:** skill delivery-workflow.md; Spec Kit lifecycle
  - **Status:** proven (process)
- **FR-PRC-012** Traceability is mechanical: `scripts/check_traceability.py --write` generates `specs/traceability.md`; `--check` gates CI/pre-commit. Every `FR-*` reaches a task and a test; `scripts/check_state.py` gates state/schema/release consistency. A checked task without evidence is not done.
  - **Acceptance:** check_traceability.py --check and check_state.py pass in CI/pre-commit
  - **Source:** skill delivery-workflow.md; scripts/check_traceability.py/check_state.py (to be built)
  - **Status:** proven (process)

### 15.5 Git and GitHub

- **FR-PRC-013** One canonical checkout at the repo root for every harness/model (no per-harness worktrees/clones). `main` is the integration branch: short-lived task branches, private PRs by default, green CI, merge, delete branch, update `specs/state.json` (merge commit, CI run, exact next action). No force-push; no direct feature commits to `main` during implementation (evidence/documentation commits by the capture process are the recorded exception).
  - **Acceptance:** One canonical checkout; short-lived branch + PR + green CI + state updated; no force-push
  - **Source:** skill delivery-workflow.md / owner defaults
  - **Status:** proven (process)
- **FR-PRC-014** One Conventional Commit per task, with requirement IDs. Commit, merge, release tag, deployment and publication are separate gates (§16.3). Repository visibility is owner-set; the Phase 0 remote is **private**, and public visibility needs explicit owner authorization in `specs/state.json` (an earlier "currently public" claim had no decision entry and is withdrawn). Secrets, credentials, license data and licensed binaries MUST never be committed (scan tree and history before publication).
  - **Acceptance:** Tasks have Conventional Commit with requirement IDs; gates separated; no secrets in history
  - **Source:** skill delivery-workflow.md; owner defaults
  - **Status:** proven (process)
- **FR-PRC-015** CI runs the same commands as local, including traceability/state checks and the fixture-parity suite. A local pass is not CI evidence; CI green is not release qualification.
  - **Acceptance:** Same commands run locally and in CI; CI link recorded as evidence
  - **Source:** skill testing-and-quality-gates.md
  - **Status:** proven (process)

### 15.6 Verification, separation of duties, automation safety

- **FR-PRC-016** The implementer does not solely certify parity, release or done status. Reference-behavior acceptance is a machine diff against frozen golden captures, verified independently. Self-authored tests prove internal consistency only.
  - **Acceptance:** Parity acceptance is machine fixture diff or non-implementer verifier; self-tests not sole proof
  - **Source:** skill evidence-first-parity.md; §21
  - **Status:** proven (process)
- **FR-PRC-017** Release-status consistency is a hard gate: `specs/state.json`, board, README, CHANGELOG and git tag must agree; contradiction blocks tagging.
  - **Acceptance:** State/board/README/CHANGELOG/tag consistency check blocks tagging on contradiction
  - **Source:** skill delivery-workflow.md release-status consistency
  - **Status:** proven (process)
- **FR-PRC-018** UI automation: verify the foreground window/process before every action batch; verify each action's effect by independent observation (dump diff, screenshot, journal) before continuing; retry with longer holds/waits rather than assuming. Prefer clipboard paste over synthetic typing (non-Latin layouts corrupt typed text); read values back after editing.
  - **Acceptance:** UI automation verifies foreground/process and independent effect per action batch; clipboard paste used for non-Latin layouts
  - **Source:** skill §7; capture-log (Persian keyboard hazard, long-hold clicks)
  - **Status:** proven (process)
- **FR-PRC-019** Live/financial controls: explicit allowlist, owner authorization per session, smallest sizes (0.01–0.04 lot), cleanup after each test, before/after counts (positions/orders/files). External activity on shared accounts pauses automation. Never touch other owners' objects (e.g. magic 0) to make a test pass.
  - **Acceptance:** Live tests have allowlist, owner authorization, 0.01–0.04 lots, cleanup, before/after counts
  - **Source:** skill evidence-first-parity.md; capture-protocol.md §6; manifest safety notes
  - **Status:** proven (process)
- **FR-PRC-020** Evidence leaving this machine MUST be redacted first (account/ticket/license-adjacent data stripped, private screenshots excluded) and grep-verified clean (pattern: `tools/capture/Redact-Dataset.ps1`).
  - **Acceptance:** Shared evidence passes redaction scan; no license/account/ticket data in repo/chat
  - **Source:** skill evidence-first-parity.md; capture-protocol.md §11; Redact-Dataset.ps1
  - **Status:** proven (process)

## 16. Roadmap, Spec Kit mapping and release qualification

### 16.1 Phases

| Phase | Name | Demonstrable outcome |
|---|---|---|
| 0 | Spec Kit conversion | Constitution, state, traceability, CI green; SRS archived with hash |
| 1 | Panel + order entry | Panel parity at all zooms; sizing; line setup; pending/market SET/CANCEL fixture-green |
| 2 | Exits + risk | Partials, selective closes, RISK FREE, TRAIL/AUTO CLOSE (proven parts), DD overlay + locks fixture-green |
| 3 | Chart tools | Fixture-green per family: core (TL/EMA/FIBO/POC/Candles), price-action (FVG/IFVG/BOS/CHoCH/OB/SD/RSI), overlays (Levels/Sessions/Ichimoku/Timer) |
| 4 | Themes / news / screenshot / OBJECTS | Exact color sets; news fetch + plot; entry/exit screenshots |
| 5 | Parity closure + release | Full fixture suite green, contact sheet, release qualification, tag `v1.0.0` |

**Release policy (owner):** The first released version is `v1.0.0`, which is the complete clone of the reference expert covering every feature area and all ?16.3 qualification gates. No `0.x`, MVP, beta or partial public release is planned; intermediate phases are internal milestones only.

*History:* the predecessor attempt was deleted entirely (repo, tags, binaries) after self-certifying a guessed clone as 1.0.0 with contradictory status documents. This SRS + dataset restart exists so that failure mode cannot recur undetected (FR-PRC-009/016/017).

### 16.2 Spec Kit conversion and feature split

1. Archive this file verbatim to `docs/source/SRS.md`; record its SHA-256 in `specs/state.json` (`source` block, consumed by `check_state.py`).
2. Generate the constitution from §4 and §15 (evidence-first, anti-fabrication, no self-certification, live safety, redaction, status consistency, Ponytail, graph-first stop rule, REA limitation recording, Spec Kit lifecycle, English docs); one editable canonical source, checked-script mirror.
3. Proposed feature folders (refine by ADR; every requirement ID MUST map to a feature/task/test):

| Folder | Requirements |
|---|---|
| `000-process-and-foundations` | FR-PRC-001…020, FR-ENV-001/002, NFR-001…004, SEC-001…004, OPS-001/002, FR-TST-001…004 |
| `001-trade-panel-order-entry` | FR-001…FR-021, FR-061 |
| `002-trade-exit-management` | FR-022…FR-028 |
| `003-drawdown-protection` | FR-029…FR-034 |
| `004-chart-tools-core` | FR-035…FR-043 |
| `005-chart-tools-price-action` | FR-044…FR-048 |
| `006-chart-tools-overlays` | FR-049…FR-052 |
| `007-themes-news-screenshot` | FR-053…FR-056 |
| `008-diagnostics-persistence` | FR-057…FR-060 |

4. `spec.md` copies requirement IDs with Acceptance/Evidence/Status; `plan.md` holds HOW (modules from §3.2, fixture tolerances); `tasks.md` holds ordered ~1-hour tasks with `**Requirements**` and `**Status**` lines.
5. The v3.13 SRS has no active `ASM-nnn` assumptions. Explicit bounded residuals (R-22/R-25/R-27/R-28/R-29/R-31/R-35 and R-36 owner-layout fixture caveat) must be copied into feature specs as known limitations/bounded verifications, not silently upgraded to exact parity; a failing fixture/contact-sheet requirement is recorded as a known deviation, not hidden.
6. Run `check_traceability.py --write`, then Spec Kit `clarify` + `analyze` per feature before `implement`.
7. Ponytail `full` per task: smallest complete change, reused mechanisms, any `shortcut:` comment with upgrade trigger, a self-check/test. REA use records target support/limitations and why runtime observation is the fallback.

### 16.3 Release qualification (`1.0.0`)

A feature is done when its fixture diffs are green (or deviations are listed as OPEN with owner acceptance), scoped gates pass, traceability/state are updated and limitations recorded. `1.0.0` additionally requires:

- [ ] Every requirement in this SRS is proven or, where explicitly marked bounded/unresolved (FVG D/C/S/filter/DASH, OB score/grade/selection, trendline/RSI/LineSoft bounds, ASM-034 owner fixture), recorded with its bounded evidence/known-deviation status and owner acceptance in `specs/state.json`; no unratified `OPEN-nnn` blocker remains
- [ ] MetaEditor 0 errors / 0 warnings; CI green on the release commit (traceability + state + fixture suite + redaction scan)
- [ ] Independent verification evidence (fixture diff or non-implementer verifier) per feature
- [ ] Status consistency (FR-PRC-017): state, board, README, CHANGELOG and `v1.0.0` tag agree; tag only after qualification
- [ ] Redaction scan clean on everything published, tree **and** history (SEC-001/003)
- [ ] Visual contact sheet (reference vs clone, license row redacted) reviewed within recorded tolerances
- [ ] No leftover test orders/positions/files from capture sessions (verified counts)

---

# Part V — Open questions

## 17. Owner-ratified assumptions (formerly OPEN questions)

**Status: none remain (0 of 34).** All original OPEN items and all 17 v3.12 `ASM-*` items are closed by direct capture/runtime/fixture evidence or, for the post-license-row clone layout only, by the R-36 owner layout ADR + derived fixture (explicitly not reference-proven). See Appendix E for every resolution.

- Evidence closures from R-01..R-20 remain in force.
- The v3.13 pass closed the remaining 17 items with runtime evidence R-21..R-36 and sanitized evidence files under `docs/verification/evidence/`.
- Bounded evidence limits are not hidden assumptions: trendline ATR tolerance intervals (R-25), RSI recency/window constant bound (R-22), FVG D/C/S component proxies/residual display filter/DASH snapshot value (R-27/R-28), OB score/grade/selection bounds (R-29/R-35), `InpLineSoftPct` sampled curve/saturation (R-31), and `InpFontScalePct` no-effect host observation (R-31) are explicitly marked bounded/unresolved in their FRs and must not be presented as exact parity beyond the cited observations.

**Assumption handling:** no active `ASM-nnn`, `OPEN-nnn` or owner-ratified safe-default row remains. Further parity upgrades for bounded internals would require new direct evidence; none is treated as an implementation default.

# Appendices

## Appendix A — Expert inputs (88, declaration order)

Source: `presets/CAP-20261210-asfound.set` (88 `Inp*=` lines, count- and order-verified). Meanings are specified in §5–§11 where captured; inputs without captured behavior are in Appendix C / ASM-027.

| Group | Inputs (name = default) |
|---|---|
| Identity/limits | `InpMagic=990011` · `InpShowLiveRR=true` · `InpDailyProfitLimit=3.0` |
| EMA | `InpEMA1=20` · `InpEMA2=60` · `InpEMA3=100` · `InpEMA4=200` · `InpEMA5=400` · `InpEMABars=300` · `InpEMALabels=true` · `InpTFStyle=1` |
| Screenshot/candles | `InpShotFolder=ABF_Journal` · `InpShotDelayMs=1200` · `InpTFCandleCount=30` · `InpTFCandleOpacity=50` · `InpTFCandleGapPct=4` |
| Fibonacci | `InpFibSwing=8` · `InpFibGoldenFrom=0.618` · `InpFibGoldenTo=0.786` · `InpFibExtendBars=25` |
| Lines | `InpLineSoftPct=35` · `InpSLTPDotted=true` · `InpLineColEntry=4294967295` · `InpLineColSL=4294967295` · `InpLineColTP=4294967295` · `InpLineWidth=1` · `InpRRBasis=1` |
| Costs | `InpCommissionPerLot=0.0` · `InpExtraCostPoints=0.0` |
| Hotkeys | `InpHotkeyMod=3` · `InpHotkeys=B,S,M,D,E,1,2,3,4,R,T,P,A,Q,C,W,L` · `InpKeysDefaultOn=false` · `InpIconButtons=true` · `InpTradeOkSec=30` |
| Panel/misc | `InpAutoPartialPct=50.0` · `InpFontScalePct=0` · `InpLineFontSize=9` · `InpShowTradeSLTP=true` |
| Sessions | `InpSessionStyle=0` · `InpTLShowTouches=true` · `InpSoundOnSessions=true` · `InpSessionCountdown=true` · `InpSessionCountdownMin=5` · `InpSessionLocalDST=true` · `InpTokyoOpen=9` · `InpTokyoClose=18` · `InpLondonOpen=8` · `InpLondonClose=17` · `InpNYOpen=8` · `InpNYClose=17` |
| Scalp drag | `InpQuickDefaultR=2.0` · `InpQuickSnapPx=8` · `InpQuickMinPx=6` |
| Free scroll | `InpFreeScrollMax=6000.0` · `InpFreeScrollMin=1.0` · `InpAutoScrollOffInPast=true` |
| Ichimoku | `InpIchiTenkan=9` · `InpIchiKijun=26` · `InpIchiSenkouB=52` · `InpIchiShowTenkan=true` · `InpIchiShowKijun=true` · `InpIchiShowCloud=true` · `InpIchiShowSpans=false` · `InpIchiShowChikou=false` · `InpIchiBars=150` · `InpIchiCloudOpacity=28` · `InpIchiColTenkan=5264367` · `InpIchiColKijun=16736809` · `InpIchiColChikou=4694083` · `InpIchiColBull=6318103` · `InpIchiColBear=856200` |
| POC | `InpPOCBars=100` · `InpPOCBins=120` |
| Defaults/risk | `InpDefaultLot=0.01` · `InpDefaultRiskPct=0.5` · `InpDefaultRiskUSD=10.0` · `InpDefaultSL=500` · `InpDefaultTP=500` · `InpPendingOffset=0` · `InpRiskWarnPct=2.0` · `InpLockSLAfterEntry=false` · `InpShowRSIWindow=false` · `InpInitialBalance=0.0` · `InpDailyDDLimit=5.0` · `InpMaxDDLimit=12.0` · `InpAutoCloseDailyPct=4.8` · `InpNewsIncludeMedium=false` · `InpMaxLossPct=3.0` |


## Appendix B — Panel control and tooltip inventory

*Generated from capture `CAP-20261210-001-C001` (redacted copy; license texts shown as `<redacted>` per SEC-001). Coordinates are chart-object X/Y distance + size. Text for `PPUI_FOOT` restored from dump (`|`, not `/`). Newlines inside tooltips are rendered as spaces in this table; the CSV dump remains authoritative. Table covers the 142 static panel + DDH overlay objects; 13 transient `PP_*` setup objects from the same dump are specified in §6.2–§6.3.*

| Object | X | Y | W | H | Text | Tooltip |
|---|---|---|---|---|---|---|
| PPUI_HEAD | -1 | 8 | 312 | 29 |  |  |
| PPUI_BG | -1 | 8 | 312 | 800 |  |  |
| PPUI_BTN_ZM | 118 | 10 | 24 | 24 | - | Make the whole panel smaller |
| PPUI_BTN_ZP | 144 | 10 | 24 | 24 | + | Make the whole panel bigger |
| ABF_OBJ_BTN | 175 | 10 | 66 | 24 | OBJECTS | Show / hide ALL chart objects of the chart tools at once (FVG, IFVG, BOS, CHOCH, key levels, order blocks, supply/demand, sessions, session-close lines, news, |
| ABF_TOGGLE_BTN | 245 | 10 | 66 | 24 | HIDE PANEL |  |
| ABF_SHIFTMARK | 1075 | 10 | 16 | 18 | ? |  |
| PPUI_TITLE | 10 | 16 | 87 | 21 | ABF EXPERT |  |
| ABF_TELEGRAM_TAG | 10 | 22 | 120 | 13 | Telegram: @abf_expert | ABF Expert - https://t.me/abf_expert |
| PPUI_LIC | 10 | 42 | 156 | 15 | <redacted> |  |
| PPUI_SPREAD | 206 | 42 | 31 | 15 | 42 pts |  |
| PPUI_SEP0 | 10 | 60 | 286 | 1 |  |  |
| PPUI_SECB_0 | 10 | 64 | 286 | 21 |  | Click to expand / collapse this section |
| PPUI_SEC_0 | 17 | 67 | 177 | 15 | ?  SIZE + SL/TP + ORDER ENTRY | Click to expand / collapse this section |
| PPUI_BTN_LOT | 10 | 87 | 59 | 22 | LOT |  |
| PPUI_BTN_PCT | 74 | 87 | 59 | 22 | % RISK |  |
| PPUI_BTN_USD | 138 | 87 | 59 | 22 | $ RISK |  |
| PPUI_STP_SIZE_M | 201 | 87 | 17 | 22 | - | Decrease |
| PPUI_EDIT_SIZE | 220 | 87 | 57 | 22 | 0.01 | Lot size / % risk / $ risk (depends on the selected mode) |
| PPUI_STP_SIZE_P | 280 | 87 | 17 | 22 | + | Increase |
| PPUI_STP_SL_M | 34 | 111 | 17 | 22 | - | Decrease |
| PPUI_EDIT_SL | 53 | 111 | 70 | 22 | 100 |  |
| PPUI_STP_SL_P | 126 | 111 | 17 | 22 | + | Increase |
| PPUI_STP_TP_M | 175 | 111 | 17 | 22 | - | Decrease |
| PPUI_EDIT_TP | 194 | 111 | 84 | 22 | 1000 |  |
| PPUI_STP_TP_P | 280 | 111 | 17 | 22 | + | Increase |
| PPUI_L2A | 10 | 115 | 15 | 15 | SL: |  |
| PPUI_L2B | 151 | 115 | 16 | 15 | TP: |  |
| PPUI_SEP1 | 10 | 136 | 286 | 1 |  |  |
| PPUI_BTN_SCALP | 10 | 140 | 136 | 22 | SCALP DRAG | SCALP DRAG ON / OFF: press on the chart = entry, drag, release = stop loss, TP = the RR box. One drag = one trade, then it switches OFF. Esc = cancel a drag. S |
| PPUI_STP_QR_M | 175 | 140 | 17 | 22 | - | Decrease |
| PPUI_EDIT_QR | 194 | 140 | 84 | 22 | 2.0 | SCALP DRAG: take profit in R (2 = the TP is 2 x the distance between the entry and the stop) |
| PPUI_STP_QR_P | 280 | 140 | 17 | 22 | + | Increase |
| PPUI_L_QR | 151 | 143 | 17 | 15 | RR: |  |
| PPUI_L3 | 10 | 166 | 218 | 15 | ORDER ENTRY   (drag the lines, then SET) |  |
| PPUI_BTN_PBUY | 10 | 184 | 68 | 22 | P.BUY | Pending BUY: shows the entry / SL / TP lines. Drag or type them, then press SET. Shortcut: B   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_PSELL | 83 | 184 | 68 | 22 | P.SELL | Pending SELL: shows the entry / SL / TP lines. Drag or type them, then press SET. Shortcut: S   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_MARKET | 155 | 184 | 68 | 22 | MARKET | Market order: SL / TP lines around the live price. Then press SET. Shortcut: M   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_DIR | 228 | 184 | 68 | 22 | SELL | Direction of the market order: BUY / SELL. Shortcut: D   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CANCELP | 10 | 209 | 69 | 24 | CANCEL | CANCEL: deletes ALL pending orders of this EA on this symbol. Shortcut: C   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_SET | 84 | 209 | 212 | 24 | SET (place order from lines) | Place the order from the lines (entry, SL, TP, lot size). Shortcut: E   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_SECB_1 | 10 | 240 | 286 | 21 |  | Click to expand / collapse this section |
| PPUI_SEC_1 | 17 | 243 | 80 | 15 | ?  TRADE EXIT | Click to expand / collapse this section |
| PPUI_BTN_CLOSE25 | 10 | 263 | 68 | 22 | 25% | Close 25% of the open position(s) of this symbol. Shortcut: 1   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CLOSE50 | 82 | 263 | 68 | 22 | 50% | Close 50% of the open position(s) of this symbol. Shortcut: 2   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CLOSE75 | 153 | 263 | 68 | 22 | 75% | Close 75% of the open position(s) of this symbol. Shortcut: 3   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CLOSE100 | 225 | 263 | 68 | 22 | 100% | Close 100% of the open position(s) of this symbol. Shortcut: 4   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CLOSEWIN | 10 | 287 | 140 | 22 | CLOSE PROFIT | CLOSE PROFIT: closes ONLY the positions that are in profit right now. Shortcut: W   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_CLOSELOSS | 154 | 287 | 142 | 22 | CLOSE LOSS | CLOSE LOSS: closes ONLY the positions that are in loss right now. Shortcut: L   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_RISKFREE | 10 | 312 | 86 | 22 | RISK FREE | Move the SL of the open trades to a spread-safe break-even. Shortcut: R   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_BTN_APARTIAL | 100 | 312 | 77 | 22 | AUTO CLOSE | Auto close ON / OFF: at every R level below the final TP (1R, 2R ...) the % in the box is closed; at the same time the stop of what is left moves to the level |
| PPUI_STP_AP_M | 182 | 312 | 17 | 22 | - | Decrease |
| PPUI_EDIT_APARTIAL | 200 | 312 | 77 | 22 | 45 | Auto close: the % of the position closed at EVERY R level (1R, 2R ...) below the final TP; the stop of the rest follows (1R -> break-even, 2R -> 1R ...) |
| PPUI_STP_AP_P | 280 | 312 | 17 | 22 | + | Increase |
| PPUI_BTN_TRAIL | 10 | 336 | 66 | 22 | TRAIL STOP | Trailing stop ON / OFF (the distance is in the box). Shortcut: T   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_STP_TRAIL_M | 78 | 336 | 17 | 22 | - | Decrease |
| PPUI_EDIT_TRAIL | 97 | 336 | 33 | 22 | 150 | Trailing stop distance (points) |
| PPUI_STP_TRAIL_P | 132 | 336 | 17 | 22 | + | Increase |
| PPUI_BTN_PTRAIL | 152 | 336 | 68 | 22 | PROFIT TRAIL | Profit trail ON / OFF (starts after the profit in the box). Shortcut: P   (keyboard shortcuts are OFF - click the keyboard button) |
| PPUI_STP_PTRAIL_M | 222 | 336 | 17 | 22 | - | Decrease |
| PPUI_EDIT_PTRAIL | 241 | 336 | 33 | 22 | 300 | Profit trail: start after this profit (points) |
| PPUI_STP_PTRAIL_P | 276 | 336 | 17 | 22 | + | Increase |
| PPUI_SECB_2 | 10 | 364 | 286 | 21 |  | Click to expand / collapse this section |
| PPUI_SEC_2 | 17 | 368 | 165 | 15 | ?  DRAWDOWN PROTECTION | Click to expand / collapse this section |
| PPUI_STP_BAL_M | 129 | 388 | 17 | 22 | - | Decrease |
| PPUI_EDIT_INITBAL | 148 | 388 | 130 | 22 | <redacted> |  |
| PPUI_STP_BAL_P | 280 | 388 | 17 | 22 | + | Increase |
| PPUI_LIC_DIM | -1 | 390 | 312 | 37 |  |  |
| PPUI_L6C | 10 | 391 | 76 | 15 | Initial balance: |  |
| PPUI_LIC_BIG | 6 | 400 | 161 | 25 | <redacted> |  |
| PPUI_STP_DDD_M | 89 | 411 | 17 | 22 | - | Decrease |
| PPUI_EDIT_DD_DAILY | 108 | 411 | 37 | 22 | 5.0 |  |
| PPUI_STP_DDD_P | 148 | 411 | 17 | 22 | + | Increase |
| PPUI_STP_DDM_M | 215 | 411 | 17 | 22 | - | Decrease |
| PPUI_EDIT_DD_MAX | 233 | 411 | 37 | 22 | 12.0 |  |
| PPUI_STP_DDM_P | 273 | 411 | 17 | 22 | + | Increase |
| PPUI_L6A | 10 | 414 | 69 | 15 | Daily limit %: |  |
| PPUI_L6B | 171 | 414 | 39 | 15 | Max %: |  |
| PPUI_BTN_RISKGUARD | 10 | 435 | 66 | 22 | RISK GUARD |  |
| PPUI_STP_RISK_M | 78 | 435 | 17 | 22 | - | Decrease |
| PPUI_EDIT_RISKPCT | 97 | 435 | 33 | 22 | 3.0 | Risk Guard: when the TOTAL floating loss of the open trades (or a single trade) reaches this % of the balance, the trades are closed |
| PPUI_STP_RISK_P | 132 | 435 | 17 | 22 | + | Increase |
| PPUI_BTN_PLIMIT | 152 | 435 | 68 | 22 | PROFIT LIMIT |  |
| PPUI_STP_PL_M | 222 | 435 | 17 | 22 | - | Decrease |
| PPUI_EDIT_PLIMIT | 241 | 435 | 33 | 22 | 0.5 | Allowed daily PROFIT (%). When reached: everything is closed and no new trade can be opened until the next day. |
| PPUI_STP_PL_P | 276 | 435 | 17 | 22 | + | Increase |
| PPUI_BTN_AUTOCLOSE | 10 | 459 | 128 | 22 | AUTO-CLOSE DD |  |
| PPUI_STP_AC_M | 142 | 459 | 17 | 22 | - | Decrease |
| PPUI_EDIT_AUTOCLOSE | 161 | 459 | 117 | 22 | 4.8 | Allowed daily loss (%). When reached: everything is closed and no new trade can be opened until the next day. |
| PPUI_STP_AC_P | 280 | 459 | 17 | 22 | + | Increase |
| PPUI_SECB_3 | 10 | 488 | 286 | 21 |  | Click to expand / collapse this section |
| PPUI_SEC_3 | 17 | 491 | 95 | 15 | ?  CHART TOOLS | Click to expand / collapse this section |
| PPUI_BTN_TLINES | 10 | 511 | 92 | 22 | TRENDLINES | Automatic trendlines (resistance through swing highs, support through swing lows) on the CURRENT timeframe. |
| PPUI_BTN_TLH0 | 107 | 511 | 44 | 22 | M5 | Show the trendlines of this higher timeframe (independent of the others) |
| PPUI_BTN_TLH1 | 155 | 511 | 44 | 22 | M15 | Show the trendlines of this higher timeframe (independent of the others) |
| PPUI_BTN_TLH2 | 204 | 511 | 44 | 22 | M30 | Show the trendlines of this higher timeframe (independent of the others) |
| PPUI_BTN_TLH3 | 252 | 511 | 44 | 22 | H1 | Show the trendlines of this higher timeframe (independent of the others) |
| PPUI_BTN_EMA | 10 | 535 | 92 | 22 | EMA | EMA lines of the CURRENT timeframe. A small movable box with the EMA numbers appears on the chart (the numbers are set in the EA inputs). |
| PPUI_BTN_EMAH0 | 107 | 535 | 44 | 22 | M5 | EMA lines of this higher timeframe (independent of the others) |
| PPUI_BTN_EMAH1 | 155 | 535 | 44 | 22 | M15 | EMA lines of this higher timeframe (independent of the others) |
| PPUI_BTN_EMAH2 | 204 | 535 | 44 | 22 | M30 | EMA lines of this higher timeframe (independent of the others) |
| PPUI_BTN_EMAH3 | 252 | 535 | 44 | 22 | H1 | EMA lines of this higher timeframe (independent of the others) |
| PPUI_BTN_FIBO | 10 | 559 | 92 | 22 | FIBO | Fibonacci levels + GOLDEN ZONE on the last swing of the CURRENT timeframe. |
| PPUI_BTN_FIBH0 | 107 | 559 | 44 | 22 | M5 | Fibonacci + golden zone of this higher timeframe (independent of the others) |
| PPUI_BTN_FIBH1 | 155 | 559 | 44 | 22 | M15 | Fibonacci + golden zone of this higher timeframe (independent of the others) |
| PPUI_BTN_FIBH2 | 204 | 559 | 44 | 22 | M30 | Fibonacci + golden zone of this higher timeframe (independent of the others) |
| PPUI_BTN_FIBH3 | 252 | 559 | 44 | 22 | H1 | Fibonacci + golden zone of this higher timeframe (independent of the others) |
| PPUI_BTN_POC | 10 | 583 | 92 | 22 | POC | POC (point of control): the price level with the most volume in the last candles of the CURRENT timeframe. The profile length and the number of price levels ar |
| PPUI_BTN_POCH0 | 107 | 583 | 44 | 22 | M5 | POC of this higher timeframe (independent of the others) |
| PPUI_BTN_POCH1 | 155 | 583 | 44 | 22 | M15 | POC of this higher timeframe (independent of the others) |
| PPUI_BTN_POCH2 | 204 | 583 | 44 | 22 | M30 | POC of this higher timeframe (independent of the others) |
| PPUI_BTN_POCH3 | 252 | 583 | 44 | 22 | H1 | POC of this higher timeframe (independent of the others) |
| PPUI_BTN_TFC0 | 107 | 608 | 44 | 22 | M5 | The candles of this higher timeframe drawn over the chart (independent of the others) |
| PPUI_BTN_TFC1 | 155 | 608 | 44 | 22 | M15 | The candles of this higher timeframe drawn over the chart (independent of the others) |
| PPUI_BTN_TFC2 | 204 | 608 | 44 | 22 | M30 | The candles of this higher timeframe drawn over the chart (independent of the others) |
| PPUI_BTN_TFC3 | 252 | 608 | 44 | 22 | H1 | The candles of this higher timeframe drawn over the chart (independent of the others) |
| PPUI_L_TFC | 14 | 611 | 51 | 15 | CANDLES |  |
| PPUI_BTN_FVG | 10 | 632 | 68 | 22 | FVG |  |
| PPUI_BTN_IFVG | 83 | 632 | 68 | 22 | IFVG | Inverse Fair Value Gap: a gap that price closed through, now acting as the opposite support / resistance |
| PPUI_BTN_BOS | 155 | 632 | 68 | 22 | BOS | Break Of Structure: price CLOSES beyond the last real swing high (uptrend) / swing low (downtrend) - the trend continues |
| PPUI_BTN_CHOCH | 228 | 632 | 68 | 22 | CHOCH | Change Of Character: price CLOSES beyond the PROTECTED low (uptrend) / protected high (downtrend) - the trend is changing |
| PPUI_BTN_OB | 10 | 656 | 140 | 22 | ORDER BLOCK |  |
| PPUI_BTN_RSIDIV | 154 | 656 | 142 | 22 | RSI 3-PUSH DIV |  |
| PPUI_BTN_ZONES | 10 | 680 | 140 | 22 | SUPPLY/DEMAND | Mother-candle zones on this timeframe and ALL higher ones: a strong candle, then an opposite-color candle fully inside it (grade A) or slightly out of it (grad |
| PPUI_BTN_CTIMER | 154 | 680 | 142 | 22 | CANDLE TIMER |  |
| PPUI_BTN_NEWS | 10 | 704 | 92 | 22 | FF NEWS |  |
| PPUI_BTN_SHOT | 107 | 704 | 92 | 22 | SCREENSHOT | ON: a screenshot of the chart is saved at every trade ENTRY and EXIT, for your journal. Folder (inside MQL5\\Files): ABF_Journal |
| PPUI_BTN_ICHI | 204 | 704 | 92 | 22 | ICHIMOKU | Ichimoku on the chart: ON / OFF. Which parts are drawn (Tenkan, Kijun, cloud, span lines, Chikou), the periods and the colours are in the EA inputs. |
| PPUI_BTN_LEVELS | 10 | 729 | 140 | 22 | KEY LEVELS | Previous day / week / month high-low and the last Asia / London / NY session high-low |
| PPUI_BTN_SESSIONS | 154 | 729 | 142 | 22 | SESSIONS |  |
| PPUI_BTN_TVDARK | 10 | 753 | 131 | 22 | TV DARK THEME | TradingView dark chart theme |
| PPUI_BTN_FREE | 143 | 753 | 20 | 22 | = | FREE SCROLL: switches Scale fix ON with the Fixed maximum / Fixed minimum from the EA inputs (6000 / 1), the same as doing it by hand in the chart properties. |
| PPUI_BTN_TVLIGHT | 165 | 753 | 131 | 22 | TV LIGHT THEME | TradingView light chart theme (lines, bands and texts switch to light-friendly colors) |
| PPUI_BTN_SOUND | 144 | 779 | 26 | 17 | ?? | Robot voice ON (green) / OFF (grey = silent) |
| PPUI_BTN_KEYS | 173 | 779 | 26 | 17 | ? | Keyboard shortcuts: OFF (click to switch ON) Shortcuts:   P.BUY  =  B   P.SELL  =  S   MARKET  =  M   BUY/SELL  =  D   SET  =  E   CLOSE 25%  =  1   CLOSE 50% |
| PPUI_SECX_OPEN | 206 | 779 | 44 | 17 | + ALL | Expand every section |
| PPUI_SECX_CLOSE | 252 | 779 | 44 | 17 | - ALL | Collapse every section (only the headers stay) |
| PPUI_FOOT | 10 | 781 | 136 | 13 | XAUUSD_l  \|  Magic 990011 |  |
| DDH_BOX | 1442 | 819 | 170 | 62 |  | Drag with the mouse to move this box (and the lines above it) anywhere on the chart |
| DDH_GRIP | 1594 | 823 | 6 | 15 | :: |  |
| DDH_DAILY | 1456 | 829 | 99 | 15 | Daily DD:  +0.00% |  |
| DDH_TOTAL | 1456 | 853 | 94 | 15 | Total DD:  -9.97% |  |


### Appendix B.2 — Feature × primary evidence coverage

This matrix complements per-requirement Source fields. It is deliberately redundant: it gives reviewers one place to see whether every feature area has baseline, action, undo and failure evidence, and which OPEN items remain. Bounded residuals are explicitly stated in FR-044/FR-046 and their R-evidence; no open context gap remains.

| Feature area | Requirement IDs | Primary evidence | Residual gaps |
|---|---|---|---|
| Process / toolchain / environment | FR-PRC-001…020, FR-ENV-001/002 | skill v2.x, preset `CAP-20261210-asfound.set`, manifests, Codebase Memory project `abf-expert` ready (2 nodes/1 edge, 2026-12-14) | none for process; EX5/REA support record to retain |
| Panel frame, sections, zoom, hide, drag, persistence | FR-001…FR-006, FR-061 | 001-C001–C024; 002-C098/C108; runtime R-05/R-17 | none (R-36 owner layout ADR + derived fixture; contact-sheet release gate) |
| Sizing, SL/TP, RR, R:R label | FR-007?FR-009, FR-013, FR-018, FR-019 | 001-C001; 002-C134?C139; runtime R-02/R-03/R-08/R-11/R-16/R-31/R-32 | none (typed/action clamp-fallback proven; R:R/ShowLiveRR/lines inputs observed) |
| High-risk warning | FR-010 | 002-C150/C160 manifests; capture-log; preset; runtime R-01 | none (dialog/Yes/abort proven) |
| Entry modes, SET/CANCEL, scalp | FR-011?FR-017, FR-020, FR-021 | 002-C134?C145, C162/C163; 001-C001 tooltips; runtime R-01/R-02/R-03/R-10/R-31/R-32 | none (drag thresholds, TP formula, resting-line modify and comment preservation proven) |
| Exit management | FR-022?FR-028 | 002-C145?C161 manifests; 001-C001 tooltips; runtime R-01/R-02/R-10/R-33 | none (PROFIT TRAIL gate and AUTO CLOSE levels1/2+ proven) |
| Drawdown / risk protection | FR-029?FR-034 | 001-C001; 002-C100/C108; runtime R-01/R-05/R-07/R-32 | none (Daily/Max controls observed persisted, no entry-block/close enforcement) |
| Trendlines, EMA, Fibonacci, POC, candles | FR-035?FR-043 | 002-C025?C074, C109?C118; runtime R-18/R-25/R-26 | none (trendline/POC/fib algorithms fitted; trendline tolerance bounded) |
| FVG/IFVG, BOS/CHoCH, OB, S/D, RSI | FR-044?FR-048 | 002-C075?C088, C085/C086, C106/C107; runtime R-20/R-22/R-27/R-27b/R-28/R-29/R-30/R-35 | bounded residuals only: FVG D/C/S formulas/filter/DASH and OB score/grade/selection |
| Timer, Key Levels, Sessions, Ichimoku | FR-049?FR-052 | 002-C089?C091, C092/C099, C102?C105, C119?C122, C130/C131; runtime R-19/R-23/R-24 | none (sessions/countdown and all Ichimoku options proven) |
| Themes, FF News, screenshot, OBJECTS | FR-053?FR-056 | 001-C001?C003; 002-C098?C100, C123?C129, C130, C145/C152/C153/C165 manifests; runtime R-01/R-04/R-06/R-15/R-21/R-32/R-34 | none (theme palettes/cloud opacity, news fields/filter/retry/cache with no Alert/success timer proven) |
| Diagnostics, hotkeys, persistence, sound | FR-057?FR-060 | 001-C001, C014/C015, C018/C019; 002-C098/C108; runtime R-01/R-05/R-14/R-31 | none for tested InpHotkeyMod values/auto-repeat; values outside tested set unclaimed |
| Non-functional, security, operations, testing | NFR-001…004, SEC-001…004, OPS-001/002, FR-TST-001…004 | skill v2.x, capture-protocol §6/§11, CI plan, redaction script | live/financial smoke evidence required before release |


## Appendix C ? Input semantics register

Preset `CAP-20261210-asfound.set` has 88 `Inp*=` inputs in declaration order; Appendix A lists all names/defaults, verified exact (order preserved). Every input now has captured behavior or a bounded observation; exact remaining bounds are called out in the referenced requirement/evidence:

- **Directly varied in capture pairs/live runs:** `InpEMA1` (C109/C110), `InpFibExtendBars` (C111/C112), `InpTFCandleCount` (C113/C114), `InpPOCBars` (C115/C116), `InpTLShowTouches` (C117/C118), `InpTokyoOpen` (C119/C120), `InpIchiTenkan` (C121/C122), `InpShowLiveRR`, `InpShowTradeSLTP`, `InpTFStyle`, `InpLineSoftPct`, `InpSLTPDotted`, `InpLineColEntry/SL/TP`, `InpLineWidth`, `InpLineFontSize`, `InpRRBasis`, `InpIconButtons`, `InpTradeOkSec`, `InpFontScalePct`, `InpAutoScrollOffInPast`, `InpLockSLAfterEntry`, `InpHotkeyMod`, `InpShowRSIWindow`, `InpNewsIncludeMedium`, `InpIchiKijun`, `InpIchiSenkouB`, `InpIchiShowSpans`, `InpIchiShowChikou`, `InpIchiBars`, `InpIchiCloudOpacity`, `InpIchiColTenkan/Kijun/Chikou/Bull/Bear`, `InpIchiShowTenkan/Kijun/Cloud`, `InpQuickMinPx`, `InpRiskWarnPct` (dialog test), `InpDefaultSL/TP` fallback observed via zero edits. Evidence R-21/R-22/R-23/R-24/R-31/R-32 and raw C036?C058/C112?C255.
- **Covered by tooltip/panel/capture behavior or explicit requirement:** all remaining inputs are listed in Appendix A and specified in ?5??11, including `InpMagic` (FR-011), `InpDailyProfitLimit` (FR-030), `InpEMA1..5`, `InpEMABars`, `InpEMALabels` (FR-040), `InpShotFolder`, `InpShotDelayMs` (FR-055), `InpCommissionPerLot`, `InpExtraCostPoints` (FR-024), `InpHotkeys`, `InpKeysDefaultOn` (FR-057), `InpAutoPartialPct` (FR-028 persistence precedence), `InpSessionStyle`, `InpSessionCountdown`, `InpSessionLocalDST`, `InpTokyoOpen/Close`, `InpLondonOpen/Close`, `InpNYOpen/Close` (FR-051), `InpSoundOnSessions` (FR-060, owner-waived audio), `InpQuickDefaultR`, `InpQuickSnapPx` (FR-020), `InpFreeScrollMax`, `InpFreeScrollMin` (FR-061), `InpPOCBins` (FR-042), `InpDefaultLot`, `InpDefaultRiskPct`, `InpDefaultRiskUSD` (FR-007), `InpPendingOffset` (FR-012), `InpInitialBalance`, `InpDailyDDLimit`, `InpMaxDDLimit`, `InpAutoCloseDailyPct`, `InpMaxLossPct` (FR-029?FR-034; Daily/Max non-enforcement observed R-32), `InpNewsIncludeMedium` (FR-054).
- **No `ASM-027` inert-default inputs remain.** All 16 formerly unobserved inputs were varied in R-31/R-32: `InpShowLiveRR`, `InpTFStyle`, `InpLineSoftPct`, `InpSLTPDotted`, `InpLineColEntry/SL/TP`, `InpLineWidth`, `InpRRBasis`, `InpIconButtons`, `InpTradeOkSec`, `InpFontScalePct`, `InpLineFontSize`, `InpShowTradeSLTP`, `InpAutoScrollOffInPast`, `InpLockSLAfterEntry`. Two responses are only bounded: `InpLineSoftPct` has sampled color values and saturation at ?80 on light theme (exact continuous interpolation not fitted); `InpFontScalePct` showed no effect at 5/50/150 on the 1920?1080 test host.

## Appendix D — Changelog

### v3.13 (evidence closure pass - all remaining ASM items closed)

- Closed ASM-033, ASM-016, ASM-019, ASM-032 with R-21/R-22/R-23/R-24: full light/dark theme palettes + cloud blend; RSI(14) 3-push bear/bull/window; sessions DST/countdown; all Ichimoku options.
- Closed ASM-011, ASM-013 (core), ASM-015 (core), ASM-017 with R-25/R-26/R-27/R-27b/R-28/R-29/R-30/R-35: trendline bar-index/tolerance/selection fit 50/50; exact POC 30/30, FVG detection/bounds 41/41, grade 41/41, state 103/103, V formula 41/41, IFVG core 28/28; Order Block invariants/aggregation; Supply/Demand full rule 142/142. Bounded residuals recorded explicitly: trendline ATR factor intervals, FVG D/C/S formulas/residual display filter/DASH, Order Block score/grade/selection formulas.
- Closed ASM-002, ASM-006, ASM-027, ASM-010 with R-16/R-31/R-32: raw typed entry behavior and action clamp/fallback (LOT 0/-1->0.01, 1000->100.00, SL/TP fallback500, QR0->R2, no reject); scalp TP formula with spread cost, drag thresholds, resting entry/SL modify with comment suffix preservation; all 16 formerly unobserved inputs varied including exact AutoScroll behavior (sampled LineSoft curve/FontScale no-effect bounded); Daily/Max DD controls observed persisted but non-enforcing (assumption contradicted).
- Closed ASM-007 and ASM-008 with R-33: PROFIT TRAIL is a profit-threshold gate for trailing (not inert); live C260/C261 proved AUTO CLOSE level>=2 partial (0.04->0.03 BE ->0.02 at 1R stop, exact templates, floor-to-step) after level1.
- Closed ASM-021 with R-32/R-34: FF News fields/impact counts, High-only vs High+Medium object counts, ~301s failure retry with no Alert line, fresh-fetch/shared-cache reload behavior (assumed success timer/Alert corrected).
- Closed ASM-022 with R-14/R-31: hotkey modifier matrix for tested InpHotkeyMod values (0 disabled,1 Ctrl+Shift,2 Alt,>=3 unmodified-only) and no auto-repeat rejection (every WM_KEYDOWN activates).
- Closed ASM-034 with R-36 owner layout ADR + derived 139-object fixture for post-license-row geometry; explicitly not reference-proven, visual contact-sheet gate remains.
- Added evidence R-21..R-36 under `docs/verification/` and sanitized TSVs under `docs/verification/evidence/`. No raw live captures/account/ticket data committed. Remaining ASM count: **0** (all 17 closed; bounded internals explicitly not claimed as exact parity).

### v3.12 (BOS/CHoCH fixture closure pass)

- Closed ASM-014 with R-20: all 18 C079/C081 structure lines were fitted against M1 bars; every start is a strict ±5-bar fractal pivot, every end is the first close through that level, direction follows break side, and BOS/CHoCH matches running trend state (BOS continues, CHoCH flips; pool starts bearish) with chronological indices. Remaining ASM count: 17.

### v3.11 (Key Levels gating closure pass)

- Closed ASM-018 with R-19: live H4/D1 captures show the eight-level week/month/day/session set; H1 C130 shows the five-level set; M1 draws no ABFKL objects. Labels merge co-located levels; colours/styles recorded. Remaining ASM count: 18.

### v3.10 (Fibonacci swing closure pass)

- Closed ASM-012 with R-18: strict ±8-bar fractal pivots reproduce both leg endpoints for C045/M1, C047/M5, C049/M15, C051/M30 and C053/H1; direction is the last confirmed opposite pair; levels and golden zone match; C111 extend-bars variation changes extension only. Remaining ASM count: 19.

### v3.9 (zoom-range closure pass)

- Closed ASM-026 with R-17: object dumps at every zoom level show the exact ladder `312×800 → 284×727 → 256×654 → 227×582 → 199×509 → 170×436`, a no-op at 170×436, and exact restore to 312×800 after five `+` clicks. Remaining ASM count: 20.
- Restored panel/OBJECTS gray/account flat after the test; the temporary hide caused by a misclick during restore was corrected and verified.

### v3.8 (typed-field observation pass)

- Added R-16: typing into the LOT edit (`0`, `-1`, `1000`, and non-numeric characters) is not filtered at entry; the field displays the raw text with no journal/Alert, and the value was restored to `0.01`. ASM-002 is corrected to state that raw entry is unfiltered and action-time bounds/validation remain unverified; steppers stay as observed (R-13).

### v3.7 (OBJECTS prefix evidence pass)

- Closed ASM-020 with R-15: a live all-tools-ON object dump (all tool families active; 3,887 objects including panel/DD and unrelated autotrade objects) contained exactly the listed tool prefixes and no unknown tool prefix; `ABFKA` does not occur in any capture and was removed; `ABFKL` is confirmed by H1 C130. Remaining ASM count: 21.
- Live terminal was restored to tools OFF, OBJECTS gray/visible, and flat account; the heavy all-tools test was performed slowly and verified after cleanup.

### v3.6 (hotkey evidence pass)

- FR-057 narrowed/resolved for the plain-key path with R-14: KEYS ON turns the footer button green; plain `D` toggles DIR `SELL↔BUY`; `Shift+D` does not; no order/position created; KEYS OFF is gray. `InpHotkeyMod=3` exact semantics and auto-repeat rejection remain ASM-022.

### v3.5 (stepper evidence correction pass)

- Corrected ASM-002 and FR-007/008/009 with live R-13 observations: LOT stepper is 0.01 with a 0.01 floor (clicking `-` at 0.01 leaves it unchanged), RR stepper is 0.5 (2.0→2.5 and back), and SL/TP steppers are **10 points** (not the assumed 1 point): SL 100→110, TP 1000→1010. Values restored; no order sent.

### v3.4 (zoom-range correction pass)

- Corrected ASM-026 / FR-003: live R-12 shows zoom `-` does **not** stop after three scales; five further shrink steps were observed and `+` restored the original panel size exactly. The old no-op default was falsified; ASM-026 now records the regular intra-scale shrink pattern and leaves exact geometry/lower bound for verification. No blocker introduced. Panel restored to baseline; account remained flat.

### v3.3 (RR lock / quick-RR live evidence pass)

- Closed ASM-004 with read-only arming of entry setups (no order sent): quick-RR buttons 1–5 each set the live `R:R` label to n.00 and moved TP; lock persisted across a new setup, quick-RR retargeted the locked value, and a second lock click cleared it.
- Updated FR-013 (live-price formula proven, no ASM), FR-018 (controls proven), FR-TST-002 and the coverage matrix. Remaining ASM count: 22. Account remained flat; setup cleared and panel restored.

### v3.2 (25/75 partial-close live evidence pass)

- Closed ASM-030 with a controlled 0.04-lot live SELL: 25% closed 0.01; 75% of the 0.03 remainder closed 0.02; 25% of the 0.01 remainder was skipped with the below-minimum-step log; 100% closed the remainder. Positions/orders returned to zero; risk values, size, SL and the LOCKED profit-limit panel state were restored.
- Updated FR-016 (CANCEL journal wording proven), FR-022 (all four partial buttons and below-minimum skip proven), and FR-059 (added the below-minimum skip template). Remaining ASM count: 23.

### v3.1 (Strategy Tester verification pass)

- Closed ASM-025 with R-09: an isolated portable MT5 instance ran the reference `.ex5` in Strategy Tester (one-day M1 non-visual test passed; visual test started), but the reference showed `NOT AVAILABLE IN STRATEGY TESTER` and `LICENSE INACTIVE`; trading controls were unresponsive while header buttons still worked. Strategy Tester is therefore not a valid oracle for license-gated trade/risk controls.
- Remaining 24 ASM items stay owner-ratified assumptions; trade/risk verification targets must be live or fixture-based, not tester-based.

### v3.0 (decision-complete SRS)

- Owner blanket authorization (2026-12-14, D-13) ratified all 25 remaining former OPEN items as `ASM-nnn` assumptions with explicit safe defaults (§17). No `OPEN-*` blocker remains in the active table; ASM items are explicitly not parity-proven.
- Closed-by-evidence items remain in Appendix E and keep their evidence status. All 97 requirements retain Acceptance/Source/Status metadata.
- Spec Kit conversion now has no OPEN blockers: ASM assumptions must be copied into feature specs as assumptions with their verification rows; failures are recorded as non-parity deviations.

### v2.3 (live UI sizing pass)

- Closed OPEN-001 from a read-only panel observation: LOT direct, %RISK and $RISK formulas verified with SL=100 (0.04 lots at 0.50% and 0.10 lots at $10); step/bounds remain OPEN-002.
- This pass did not place a successful 25/75 partial test; live probes closed at their broker brackets before the control could be captured. No account identifiers/balances are recorded here. The remaining trade-control items stay OPEN.

### v2.2 (runtime evidence closure pass)

- Closed OPEN-003, OPEN-005, OPEN-009, OPEN-023, OPEN-024, OPEN-028, OPEN-029, OPEN-031 from read-only local MT5 runtime evidence. Narrowed OPEN-004/006/007/008/010/019/021/030 to their residual sub-questions.
- Updated D-10 to the observed symbol+account global keying; updated FR-006, FR-010, FR-011, FR-017, FR-020, FR-022–FR-034, FR-055, FR-056, FR-058, FR-059 and FR-060 with exact messages/formulas.
- Added `docs/verification/runtime-evidence-2026-12-14.md` and Appendix E. No account/ticket/balance data is stored in the SRS or the evidence summary.

### v2.1 (completion pass on v2.0)

- Completed per-requirement metadata: every one of the 97 requirements now has `Acceptance`, `Source` and `Status`; the v2.0 claim is now true rather than aspirational. `FR-PRC-001…020` gained compact metadata sub-bullets; NFR/SEC/OPS/FR-TST blocks gained their missing fields; FR-017/FR-021 gained capture evidence; 44 FR blocks gained the missing Acceptance criterion.
- Restored the feature × primary evidence matrix as Appendix B.2 (v2.0 had removed it even though the SRS brief asks for coverage).
- Fixed stale cross-references after renumbering: OPEN-020 now points to §9, Appendix B note points to §6.2–§6.3, and historical §23 references are described as the previous revision's register.
- Added §1.4 Process core summary so professional-engineering, Codebase Memory, REA, Ponytail and Spec Kit remain visible before product requirements while the detailed normative rules stay in §15–§16.
- Renamed requirement metadata field `Evidence` to `Source` to match the SRS brief vocabulary.

### v2.0 (this rewrite of v1.1)

**Structure**
- Reorganized into five parts: overview, functional requirements, quality/verification, engineering process, open questions. Product requirements (§5–§11) are no longer interleaved with agent-workflow rules (now §15–§16).
- Merged the previous revision's separate Requirement Register into the requirements: every requirement is now written once with *Acceptance / Evidence / Status*; the "inline text vs register, register wins" rule is gone because there is no duplicate.
- Removed v1.1 Appendix B.2 (feature × evidence matrix; redundant with per-requirement evidence) and the old Appendix D correction log from v1.0→v1.1 (history-in-the-spec noise). Capture/session summary moved to §1.2.
- Normalized heading numbering and cross-references; Appendix numbering: A inputs, B panel inventory (was A), C input semantics, D changelog.

**Content**
- Removed "correction to earlier draft" remarks from normative text; facts kept, history dropped.
- Split compound paragraphs into short statement / acceptance / evidence / status blocks; observed values kept verbatim (names, counts, colors, texts, capture IDs).
- Tables replace prose for goals, non-goals, interfaces, themes (dark vs light) and feature-folder mapping.
- FR-058 explicitly cross-referenced to FR-006 (same behavior: implement once).
- **No requirement IDs, OPEN items, decisions (D-01…D-12) or evidence references were added, removed or renumbered.** OPEN table (§17) and Appendices A–C data are carried over unchanged.

### v1.1
Source-prefix fixes on captures, dataset-mismatch corrections (C134 prices, session day offsets, BOS/CHoCH styles, Key Levels labels, H1 sub-buttons, SD/OB/FVG/Ichimoku families, HIDE PANEL counts, KEYS tooltip, EMA sub-buttons, ABFTFC slots, dark-theme wording); unverifiable claims replaced by OPEN-026…034; Source added to every FR; register, coverage matrix and input register added.

## Appendix E — Closed OPEN items (runtime-evidence pass)

Closed in the v2.2 pass using read-only evidence R-01…R-07 in `docs/verification/runtime-evidence-2026-12-14.md`. Items marked *narrowed* in §17 retain their IDs for the remaining sub-question.

| ID | Resolution | Evidence |
|---|---|---|
| ASM-014 (was OPEN-014) | BOS/CHoCH fixture fit: all 18 lines start at strict ±5-bar fractals, end at first close crossing the pivot, direction by break side; BOS/CHoCH matches trend-state rule (BOS continues, CHoCH flips; initial pool trend bearish at index 0), chronological indices 0…17 | R-20 + `docs/verification/evidence/R-20-bos-choch-fit.tsv` |
| ASM-018 (was OPEN-018) | Key Levels gating/week-month levels: M1 no objects; H1 five levels (PDH/NY H/Lon H/Lon L/Asia L); H4 and D1 eight levels (PMH/PWH/PDH/Asia H/Lon H/NY H/PWL/PML) with captured colours/styles and merged labels | R-19 + `docs/verification/evidence/R-19-keylevels-h4.tsv` |
| ASM-012 (was OPEN-012) | Fibonacci swing selection: strict ±8-bar fractal pivots; last confirmed opposite high/low pair; chronological direction; levels high=0.000 to low=1.000; zone .618–.786; exact leg endpoints match C045/M1, C047/M5, C049/M15, C051/M30, C053/H1; extend-bars variation C111 only changes line extension | R-18 + `docs/verification/evidence/R-18-fib-swing-fit.tsv` |
| ASM-026 (was OPEN-026) | Zoom ladder/limits: exact object dumps at baseline, five further `-` steps and a no-op step show `312×800 → 284×727 → 256×654 → 227×582 → 199×509 → 170×436`; further `-` no-op at 170×436; five `+` clicks restore 312×800 exactly | R-17 + `docs/verification/evidence/R-17-zoom-levels.tsv` |
| ASM-020 (was OPEN-020) | OBJECTS prefix list verified by live all-tools object dump (C003-equivalent) plus H1 C130: exact tool prefixes are ABFTL, ABFEMA, ABFEMB, ABFFIB, ABFPOC, ABFTFC, FVGQS, ABFIFVG, ABFSTR, FM_OB, ABFZ, PP_RSIDIV, DDH_CTIMER, PP_SESS, ABFICH, PP_NEWS, ABFKL; no unknown prefixes and no ABFKA in any capture; hiding/restore via C098–C100 unchanged | R-15 + `docs/verification/evidence/R-15-object-prefixes.tsv` |
| ASM-004 (was OPEN-004) | RR controls live evidence: quick-RR buttons 1–5 each set the live R:R label to n.00 and moved TP (clicked button purple); lock turned green and persisted across a new P.BUY setup (TP recomputed with locked R:R); quick-RR while locked retargeted and kept lock; clicking lock again cleared it and the next setup returned to input defaults; no orders sent | R-11 + `docs/verification/evidence/R-11-rr-lock.png` / `R-11-rr-lock-new-setup.png` |
| ASM-030 (was OPEN-030) | 25/75 partial live evidence: 25% of 0.04 closed 0.01; 75% of the 0.03 remainder closed 0.02; 25% of the 0.01 remainder sent nothing and logged `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).`; 100% closed the remainder; exact 25/75/100 log templates captured; account returned flat and panel state restored | R-10 + `docs/verification/evidence/R-10-partial-log.txt` |
| ASM-025 (was OPEN-025) | Strategy Tester verification: the reference loads and runs in an isolated portable tester (non-visual day test passed; visual test started), but the panel shows `NOT AVAILABLE IN STRATEGY TESTER` and a red `LICENSE INACTIVE` banner, chart-tools section is absent, and click tests on trading controls (P.BUY, 25%) produced no action while header controls (OBJECTS, HIDE PANEL) worked. Tester cannot be the parity oracle for license-gated controls | R-09 + `docs/verification/evidence/R-09-tester-panel.png` |
| ASM-002 | Typed/action validation observed: raw text accepted unfiltered; LOT 0/-1 -> 0.01, 1000 -> 100.00 clamp + High Risk dialog (No aborts); SL/TP 0/-5 -> InpDefaultSL/TP=500 fallback; QR 0 -> InpQuickDefaultR=2.0 scalp TP; armed edits do not redraw lines; no reject journal/Alert (earlier assumption contradicted) | R-16/R-32 + `R-32-live-inputs-orders-news.tsv` |
| ASM-006 | Scalp drag TP formula `entry +/- (R*abs(entry-SL) + (R+1)*spread_price)` exact (C186 4.46 = 2*1.60+3*0.42); snap8/min6 thresholds; resting entry-line drag translates entry/SL/TP and preserves `ABF-Quick#` comment, SL-line drag changes only SL; CANCEL template | R-32/R-02/R-03 + `R-32-live-inputs-orders-news.tsv` |
| ASM-007 | TRAIL STOP trails immediately by TRAIL-box distance even at floating loss; PROFIT TRAIL ON alone gates trailing until floating profit reaches PTRAIL box (C134 box300 profit90 no move; C150/C151 box1 profit>=1 moved SL); both ON behaves as immediate TRAIL STOP; close resets toggles | R-33/R-01/R-02 + `R-33-live-exit-trail-autoclose.tsv` |
| ASM-008 | AUTO CLOSE level 1 and level>=2 proven: C260/C261 SELL 0.04 entry3710.60 SL3711.28 TP3705.68 -> level1 BE3710.18 + 45% x1 0.01 closed leaving 0.03; level2 stop 3709.08 (1R) + 45% x1 0.01 closed leaving 0.02 with metadata C261; floor-to-step per current remaining volume; levels `BE +/- n*(BE-initialSL)` | R-33 + `R-33-live-exit-trail-autoclose.tsv` |
| ASM-010 | Daily/Max limit controls are persisted per symbol+magic (`ddd`/`ddm`) but showed no enforcement: Total DD -18% with Max12 and edited Daily0.1/Max0.1 produced no lock/Alert/close and accepted new orders; previous blocking/close assumption contradicted | R-32/R-05 + `R-32-live-inputs-orders-news.tsv` |
| ASM-011 | Trendlines: strict +/-3-bar fractal pivots, same-side anchors age<140 closed bars, linear in bar index, validity wick overshoot <=2*T and post-anchor2 close overshoot<=0, touches on last220 pivots within `T=factor_tf*ATR14_closed` (factors M1 .20/M5 .16/M15 .16/M30 .16/H1 .15; feasible ranges recorded), select max touches>=2 tie recent anchor2/oldest anchor1; 50/50 touch, 50/50 anchors incl C003 race | R-25 + `R-25-trendlines-fit.tsv` |
| ASM-013 | POC exact 30/30 (M1..H1 bins/window/equal bin attribution/price/objects/colors); FVG detection/bounds 41/41, grade `C>=12 & S>=15` 41/41, state 103/103 (fill thresholds; cutoff 0.9 fit), V formula 41/41, last-200 raw-candidate suffix index; IFVG core 28/28 retests/geometry/colors. Bounded residuals (not parity-proven): D/C/S component formulas, residual FVG display filter, DASH snapshot value | R-26/R-27/R-27b/R-28 + corresponding evidence TSVs |
| ASM-015 | Order Block: 27/27 geometry/bounds/MID/TEXT/time/state (non-combined 24/24), 18/18 member invariants (strict w5 BOS anchor extreme, anchor width>=6, gap>=11, anchor->break<=24), combined union bounds + additive touches; bounded residuals: exact score formula (volume proxy r=.970), dynamic grade percentile rule, residual selection filter (3 raw per side; invariants not sufficient) | R-29/R-35 + evidence TSVs |
| ASM-016 | RSI 3-push: Wilder RSI(14) exact, strict +/-5-bar fractal pivots, consecutive higher-high/lower-RSI bear and lower-low/higher-RSI bull triplets, latest qualifying in recent window; segments/labels/bullet colors exact; `InpShowRSIWindow=true` adds 5 `RSI+3` objects and false omits; 34 rows match; recency constant bounded | R-22 + `R-22-rsi-divergence.tsv` |
| ASM-017 | Supply/Demand full rule reproduces 142/142 instances across 8 TF slots: mother/opposite/confirmation, grade A/B bounds/body/range/out, strong-mother ATR/body/volume gates, confirmation body, close-through mitigation, touch episodes, colors/labels; lookback bounded (2334,2489]; touch 90/90 M1..H1 | R-30 + `R-30-supply-demand-zones.tsv` |
| ASM-019 | Sessions/countdown: 39 bands day -3..+9 colors, DST closes shift, Tokyo open shift; countdown shown when remaining<=threshold, `DDH_SESS` text `<Session> closes in  MM:SS` two spaces, per-second updates, minutes not capped, input off removes only countdown; 47 rows | R-23 + `R-23-sessions-countdown.tsv` |
| ASM-021 | FF News: feed fields and impact counts High21/Medium14/Low96; default High-only 33 objects vs High+Medium 56 objects; failure retries ~301s with 0 Alert lines; fresh fetch vs shared-cache reload logs; no automatic fresh refetch at ~301s observed in live NEWS-ON session | R-32/R-34/R-06 + `R-34-news-feed-cadence.tsv` |
| ASM-022 | Hotkeys: KEYS OFF ignores; ON maps keys; InpHotkeyMod 0 disabled,1 Ctrl+Shift,2 Alt, tested >=3 unmodified-only; auto-repeat WM_KEYDOWN toggles every message (no rejection, repeat count ignored); tested matrix in R-31 | R-14/R-31 + `R-31-hotkeys-inputs.tsv` |
| ASM-027 | All 16 formerly unobserved inputs varied: ShowLiveRR/ShowTradeSLTP visibility, IconButtons text, TFStyle layout, LineSoft colors (sampled 0..80+saturation), SLTPDotted/LineCol/Width/FontSize, RRBasis, TradeOkSec ok threshold/DDH_FLOAT, FontScale no host effect, AutoScroll clears CHART_AUTOSCROLL only when true and stays past, LockSLAfterEntry closer-only | R-31/R-32 + evidence TSVs |
| ASM-032 | Ichimoku all options proven: 652 default objects, T/K/A/B/H formulas/periods/displacement, cloud blend with background/opacity, spans/chikou/hide toggles, custom colors, Bars/K changes; 74 rows | R-21/R-24 + `R-24-ichimoku-variants.tsv` |
| ASM-033 | Theme palettes/tool/text roles complete light/dark pairs (R-21 TSV), 11 chartinfo keys incl stop_level=down, cloud opacity blend; all tool families tested light/dark | R-21 + `R-21-theme-palettes.tsv` |
| ASM-034 | Post-license-row layout closed by owner layout ADR D-03/D-13 + derived 139-object golden fixture (remove PPUI_LIC/LIC_BIG/LIC_DIM; PPUI_BG 312x785; PPUI_* y>42 shift up15; PPUI_SPREAD y42 unchanged; DDH/header unchanged); explicitly not reference-proven post-removal, contact-sheet release gate remains | R-36 ADR + `R-36-panel-post-license-layout.tsv` |
| OPEN-001 | %RISK / $RISK sizing formulas: `floor_to_step(risk / (SL_points * valuePerPointPerLot))`; observed %RISK 0.50 → 0.04 lots at SL100 and $RISK 10 → 0.10 lots at SL100; LOT is direct | R-08 |
| OPEN-003 | Order comments: `ABF-Market#<suffix>`, `ABF-PendBuy#<suffix>`, `ABF-Quick#<suffix>`; suffix = account last four digits on the evidence account; close orders empty, broker adds `[sl]`/`[tp]`; pending-sell template unexercised | R-03 |
| OPEN-005 | Invalid stops (10016), no connection (10031), market closed (10018), no order type, missing SL/TP lines, profit/daily-loss lock messages and Alerts all observed verbatim | R-01/R-02 |
| OPEN-009 | DD formulas: `TotalDD% = 100*(Equity - InitBal)/InitBal`; `DailyDD% = 100*(Equity - DayBal)/DayBal`; C001/C100/C108 fit, C100 with positions proves equity; roll-over instant ASSUMED first evaluation after day-key change | R-05/R-07 |
| OPEN-023 | Persistence keying: `ABF_<symbol>_<account>_<state>`; account init balance `ABF_ACC_<account>_<magic>_initbal`; no chart id; 195-global dump | R-05 |
| OPEN-024 | Owner waived sound emulation and trigger audit (D-04); no release blocker | D-04 |
| OPEN-028 | OBJECTS visibility resets visible on restart; C098 shows visible/inactive with tools present, C099 manual hidden, C100 restore | C098–C100 + R-05 |
| OPEN-029 | High-risk dialog exact four-line text, threshold 2.00%, Yes path and abort/no-order path observed | R-01 |
| OPEN-031 | Original screenshot filename pattern, `ABF Expert screenshot saved:` log line, and entry/partial/full-exit screenshot pairs observed | R-01/R-04 |

All former OPEN and ASM items are closed; no narrowed assumption remains in ?17. Bounded internal residuals are recorded in their FRs (FR-044/FR-046/FR-025/R-25/R-22/R-31) and are not parity claims beyond cited observations.