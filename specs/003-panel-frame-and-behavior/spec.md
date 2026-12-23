# Spec 003 — Panel frame, sections, zoom, visibility, drag, persistence and free scroll

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §5, Appendix B, Appendix B.2; D-03/D-13/R-36/R-17/R-31/R-32/R-05; Q-014/ADR-0003, Q-015/ADR-0004
- **Requirements (7):** FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-061
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Recreates the reference panel behavior at zoom 1.0 with the owner D-03 post-license layout, Q-014 clone exclusions and Q-015 owner justification (10..300 symmetric content, readable labels), collapsible sections, six-level zoom, hide/show, dragging, terminal-global persistence and free-scroll controls.

## Scope
- 137-object clone panel fixture (R-40 owner-justified layout derived from R-36 139 rows minus owner-excluded spread/sound) and 142-object reference inventory mapping; chart-label panel anchored top-left.
- Section collapse/delete semantics, zoom ladder/no-op/restore, hide/show (4 remaining objects), drag shift, global state persistence and FREE button auto-scroll behavior.

## Requirements
### **FR-001** Panel frame
The panel is made of chart label objects anchored top-left. Reference geometry, labels, colors and tooltips MUST match Appendix B at zoom 1.0, with the D-03 license-row exception resolved by the R-36 owner layout ADR/fixture (omit `PPUI_LIC`, `PPUI_LIC_BIG`, `PPUI_LIC_DIM`, shorten `PPUI_BG` to 312x785, shift every remaining `PPUI_*` object with ydistance >42 up by 15 px; `PPUI_SPREAD` at y=42 fits the R-36 historical transform; `DDH_*` overlay and header controls unchanged), plus the owner Q-014/ADR-0003 clone exclusion of `PPUI_SPREAD` ("42 pts") and `PPUI_BTN_SOUND` with no geometry shifts, and owner Q-015/ADR-0004 justification: content bounds `x=10..300` (width 290, equal 11 px margins in `PPUI_BG`), every button/edit row right-justified to `x=300` with equal columns/gaps, wider tight text labels (`HIDE PANEL`, `TRAIL STOP`, `PROFIT TRAIL`, `RISK GUARD`, `PROFIT LIMIT`, `AUTO CLOSE`), footer/TFStyle grids included, while names/order/y/heights/texts/tooltips/fonts/colors stay unchanged. The archived 139-object R-36 fixture remains historical evidence; the clone table has 137 rows (`PanelLayoutCount()=137`) and matches the derived R-40 owner-justified fixture, not reference-observed post-removal behavior. The panel MUST render background `PPUI_BG`, title row `PPUI_TITLE` "ABF EXPERT"; zoom `-`/`+` (`PPUI_BTN_ZM/ZP`); `ABF_OBJ_BTN` OBJECTS; `ABF_TOGGLE_BTN` HIDE PANEL; plus `ABF_SHIFTMARK` and `ABF_TELEGRAM_TAG`; visibility survives hide/show and re-attach (FR-006).
- **Acceptance:** reference dump diff against Appendix B, excluding the three license objects, matches at zoom 1.0; clone dump matches the 137-row R-40 owner-justified layout; visual contact sheet (license data absent) reviewed at release gate.
- **Source:** 001-C001, 001-C024, 002-C108, D-03/D-13/D-14(Q-014/Q-015), runtime evidence R-05/R-17/R-36/R-40. **Status:** proven reference panel inventory / ASM-034 closed by owner layout ADR + derived fixtures (not reference-proven post-removal; contact-sheet gate remains; owner Q-014/Q-015 overrides applied).

### **FR-002** Collapsible sections
Sections, in order: SIZE + SL/TP + ORDER ENTRY, TRADE EXIT, DRAWDOWN PROTECTION, CHART TOOLS; each collapses via its header (`PPUI_SEC_0..3`). Collapsing MUST **delete** (not hide) the section's objects and shift everything below up. All-collapsed `PPUI_BG` height is 193. `- ALL` collapses all, `+ ALL` expands all and restores the captured geometry.
- **Acceptance:** C004/C006 collapse diffs reproduced; `+ ALL` restores geometry (C007 has a transient blank TRAIL STOP text, not a geometry change).
- **Source:** 001-C004–C007. **Status:** proven.

### **FR-003** Zoom
`-`/`+` MUST step the whole panel (fonts and every control) through scales; the three dumps C008–C011 captured `312×800 → 284×727 → 256×654`, and live R-12 shows further `-` clicks continue shrinking the panel through at least five additional steps (no no-op after the third scale). Restoring with the same number of `+` clicks returns exactly to the starting panel interior bbox.
- **Acceptance:** object dumps show the exact scale ladder `312×800 → 284×727 → 256×654 → 227×582 → 199×509 → 170×436`; a further `-` at 170×436 is a no-op (minimum); five `+` clicks restore `312×800` exactly. This extends C008–C011 and closes R-12. R-17 lists every level and object count.
- **Source:** 001-C008–C011, runtime evidence R-12/R-17. **Status:** proven (all six levels + minimum + restore).

### **FR-004** Hide / show panel
HIDE PANEL MUST remove all panel objects except four (`ABF_OBJ_BTN`, `ABF_SHIFTMARK`, `ABF_TELEGRAM_TAG`, `ABF_TOGGLE_BTN`; clone 137-object layout includes 133 panel objects + 4 DDH; DDH untouched) and leave the DD overlay (4 `DDH_*` objects) untouched. SHOW PANEL MUST restore the panel exactly. Live hide -> show on 2026-12-21 also requires header controls to stay above recreated `PPUI_BG`/`PPUI_HEAD` backgrounds; `PanelRender` recreates the four header controls last (with higher click priority `OBJPROP_ZORDER`) so they remain above recreated backgrounds and clickable after hide/show, zoom, section or drag renders.
- **Note:** the 155-row redacted C001 dump = 138 panel + 4 DDH + 13 transient `PP_*` setup objects; Appendix B lists the 142 static panel/overlay objects.
- **Acceptance:** hide/show diffs match. **Source:** 001-C012/C013, 001-C001. **Status:** proven.

### **FR-005** Drag
The panel MUST be draggable by its title/head; every panel object shifts by the drag delta (anchor stays top-left).
- **Acceptance:** staged drag shifts all objects by the delta. Fast synthetic drags lose final mouse-move steps, so capture automation uses slow staged drags. C020 is a two-variable capture (drag crossed the SIZE header and collapsed it).
- **Source:** 001-C020–C024. **Status:** proven.

### **FR-006** State persistence of the panel
Field values, armed toggles, zoom, position and collapsed sections MUST survive expert re-attach and terminal restart. A fresh attach is **not** a return to compiled defaults. Mechanism (D-10, observed): terminal global variables keyed by `ABF_<symbol>_<account>_<state>`; no chart id; account-scoped initial balance uses `ABF_ACC_<account>_<magic>_initbal`.

**Live isolation note (2026-12-21):** the licensed reference baseline had shared `ABF_PANELSCALE=90.0000`; clone previously wrote its own `0..5` zoom index into the same key. The clone now persists zoom in account-scoped `ABF_<symbol>_<account>_panelzoom`, leaving the reference shared key untouched. The reference panel rendered at minimum size (`170x436`) at both `0.0` and `90.0` on reattach, so no claim is made about the exact reference zoom trigger beyond keeping its baseline key unmodified. All other panel state keys keep the D-10 shape. `Q-011` records this discrepancy/decision.
- **Acceptance:** re-attach and restart restore the captured state; the reference global-state dump shows the panel/tool state suffixes; OBJECTS returns visible after restart (C098), is manually hideable (C099) and restores via C100.
- **Source:** capture-log (fresh attach), 002-C098–C100/C108, runtime evidence R-05. **Status:** proven.

### **FR-061** Free scroll
Button `PPUI_BTN_FREE` (text `=`) MUST toggle chart *Scale fix* ON with Fixed maximum/minimum from `InpFreeScrollMax=6000.0` / `InpFreeScrollMin=1.0`. Tooltip: "FREE SCROLL: switches Scale fix ON with the Fixed maximum / Fixed minimum from the EA inputs (6000 / 1), the same as doing it by hand in the chart properties."
`InpAutoScrollOffInPast=true` (default) turns chart auto-scroll OFF when the chart is scrolled into past: live helper set `CHART_AUTOSCROLL=1`, PageUp?20 moved the visible window to prior day and `chart_auto_scroll` became 0, and the past window stayed after waiting (C223?C225). With `InpAutoScrollOffInPast=false`, `chart_auto_scroll` stayed 1 and the visible window remained at the latest bars after PageUp?20 (C226?C228). The helper/probe scripts and captures are summarized in R-31/R-32.
- **Acceptance:** button state/color and price-axis compression match C016?C017; true clears auto-scroll when scrolled into past and stays there; false keeps auto-scroll on/current.
- **Source:** 001-C016/C017, tooltip, preset, runtime evidence R-31/R-32. **Status:** proven.

## Acceptance scenarios
1. Given zoom 1.0 reference dump, when the panel is rendered with the D-03 license-row exception and Q-014/Q-015 clone overrides, then the clone dump matches the 137-row R-40 owner-justified layout derived from R-36 minus `PPUI_SPREAD`/`PPUI_BTN_SOUND` with x/width justification (known owner-derived caveat recorded).
2. Given +/- clicks, when the ladder is traversed, then the six exact panel dimensions occur, further `-` at 170×436 is a no-op and five `+` clicks restore 312×800.
3. Given panel edits/toggles/drag/collapse, when the EA is detached/reattached or terminal restarts, then values, zoom, position and section states restore from `ABF_<symbol>_<account>_<state>` globals.

## Success criteria
- Fixture diff matches captured hits/restore behavior; R-36 derived fixture deviation recorded; contact-sheet release gate remains.
- Free-scroll button state/compression and auto-scroll-off-in-past behavior match C016/C017 and R-31/R-32.

## Out of scope
- License row/countdown emulation (NG2, D-03 removed entirely).
- Robot sound button/input/subsystem (Q-014 owner removal; FR-060).
- Reference-observer proof of post-removal layout (R-36 is owner-derived, not captured).

## Live parity corrections (2026-12-22, release 1.0.1 candidate)

- **Glyphs:** live reference stores U+25BC `▼` in `ABF_SHIFTMARK` and expanded section labels, U+25B6 `▶` when a section is collapsed, U+2328 `⌨` for KEYS, U+1F50A `🔊` for SOUND (historical reference only; clone removes SOUND per Q-014), and U+1F513 `🔓` for the setup lock buttons. The earlier ANSI capture/fixture had replaced these with ASCII `?`/`??`; the clone MUST render the actual glyphs and the live `ABF_SHIFTMARK` tooltip.
- **Button state:** active buttons MUST use `OBJPROP_STATE=true` (flat/pressed appearance) along with their active colors, and inactive buttons `false`; HIDE PANEL is always state true; OBJECTS uses green/state true only when hidden; P.BUY/P.SELL/MARKET/OBJECTS colors and states follow the live baselines; DIR and TV theme buttons stay state false.
- **Sections:** live reference scale110 baseline headers are at y 65/241/365/489 with BG 312x800; collapsing removes section content, shifts following objects UP by section-specific heights 148/97/96/266 (total 607; reference all-collapsed BG 193), changes the clicked header arrow to U+25B6, and removes TV DARK/LIGHT with CHART TOOLS. Under the R-36 owner layout (license row removed, height -15) the clone baseline is BG 312x785, headers 49/225/349/473, and all-collapsed BG 178 with headers 49/77/104/132.
- **Zoom:** live reference scale key 110 is 312x800 and `+` enlarges by 10% steps: 120 -> 341x872, 130 -> 369x945, 140 -> 398x1018. Clone adds enlarge levels -1..-3 (120..140) on top of existing R-17 shrink ladder 0..5; licensing-row removal means clone BG height uses the transformed base height. `ABF_SHIFTMARK` x tracks chart width and CHART_SHIFT_SIZE (`round(width*(1-shift_size/100))`), not a fixed fixture x.
- **Evidence:** sanitized `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv` from local live reference capture UI-DIAG-20261222 (raw private-data charts/logs remain local-only).
- **Top-layer z-order (2026-12-23, owner request):** expert UI/overlays must sit above chart lines/indicator objects: panel/DDH labels, buttons, rectangle labels, EMA box and setup controls use `OBJPROP_ZORDER=100000`; edits `100001`; header `ABF_OBJ_BTN`/`ABF_TOGGLE_BTN` `100050` (reference live panel uses 100000/100001/100050; reference `ABF_SHIFTMARK` was 0 but clone raises it to 100000 so nothing covers it per owner request). Chart tool lines remain zorder 0 below the panel. Evidence: `docs/verification/live-panel-owner-removals-2026-12-23.md`.
- **Flat control borders (2026-12-23, owner-reported):** Live reference `OBJ_BUTTON`, `OBJ_EDIT` and `OBJ_RECTANGLE_LABEL` controls have a uniform flat border color `4997180` (RGB 60,64,76, #3C404C) on all sides in light/dark and active/inactive/colored/section-header/EMA-chip/setup-lock/header/DDH states; clone omitted `OBJPROP_BORDER_COLOR` for buttons/edits and `OBJPROP_BORDER_TYPE=BORDER_FLAT` for rectangle labels, so MT5 rendered default 3D bevels (auto-lightened top/left and darkened bottom/right). Clone MUST set `OBJPROP_BORDER_COLOR = 4997180` for every panel button/edit and setup/EMA box button, and `OBJPROP_BORDER_TYPE = BORDER_FLAT` for rectangle labels (panel BG/header/separators, EMA box, DDH box); active EMA box chips also MUST set `OBJPROP_STATE=1` (pressed interior 26,184,93 vs inactive 46,204,113). Evidence: `docs/verification/live-panel-flat-controls-2026-12-23.md`, R-37 TSV border rows.
- **Owner-justified panel content (2026-12-23, Q-015/ADR-0004):** clone panel content spans x=10..300 for symmetric 11px margins in `PPUI_BG`; every interactive row ends at x=300 with equal-width column grids; tight text buttons widened (`HIDE PANEL`, `TRAIL STOP`, `PROFIT TRAIL`, `RISK GUARD`, `PROFIT LIMIT`, `AUTO CLOSE`), chart-tool sub-buttons 45px, TFStyle alternate row five 54px buttons x=10/69/128/187/246, footer buttons 44px at x=160/208/256. R-36 historical fixture unchanged; clone derived R-40 fixture/evidence. Evidence: `docs/verification/live-panel-owner-justify-2026-12-23.md`.

## Assumptions, residuals and verification notes
- R-36 Derived layout is owner-decision-derived, not reference-observed post-removal; clone also omits `PPUI_SPREAD`/`PPUI_BTN_SOUND` per owner Q-014/ADR-0003 and justifies x/width per Q-015/ADR-0004 (R-40 137 rows); visual contact sheet at release must be reviewed within tolerances.
- Panel state keys/mechanism follow D-10 (`ABF_<symbol>_<account>_<state>`, account init balance `ABF_ACC_<account>_<magic>_initbal`); OBJECTS visibility resets visible on restart (FR-056).
- FR-061 auto-scroll behavior proven by R-31/R-32 for tested true/false values; `InpLineSoftPct`/other inputs are rendered elsewhere per feature 020/004.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
