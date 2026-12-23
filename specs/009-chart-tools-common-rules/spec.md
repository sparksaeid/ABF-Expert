# Spec 009 — Chart tools common rules: buttons, draw/cleanup, naming and toggling

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.1, Appendix B, Appendix B.2; R-15/C001–C003/C014/C025/C130
- **Requirements (4):** FR-035, FR-036, FR-037, FR-038
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Defines the shared chart-tool contract: active/inactive button colors, dynamic chart-TF sub-button labels derived from a standard ladder, draw/refresh/cleanup lifecycle keyed by exact object-name prefixes, timeframe-slot naming, and immediate toggling.

## Scope
- Tool button colors (active 7457838 / inactive 4471351), group/sub-buttons dynamically labeled with the next four standard higher TFs after the chart-TF floor (`-` beyond W1).
- Draw on toggle-on and refresh on new chart bar; toggle-off deletes exactly that tool's objects by prefix; non-uniform slot naming contract; immediate toggling assumption (FR-038).

## Requirements
### **FR-035** Buttons and sub-buttons
Each tool is toggled by its panel button (coordinates in Appendix B at zoom 1.0). Active = green background 7457838; inactive = gray 4471351. Multi-timeframe tools have a group button plus independent sub-buttons. The four sub-button texts on every multi-TF row (TLH/EMAH/FIBH/POCH/TFC) derive dynamically from the chart timeframe: floor the chart TF to the standard ladder `M1, M5, M15, M30, H1, H4, D1, W1` (by period seconds; M2-M4->M1 floor, M6/M10/M12->M5, M20->M15, H2/H3->H1, H6/H8/H12->H4, MN1->W1) and show the next four ladder entries, replacing entries beyond W1 with `-`.
- Black-box live comparison (2026-12-22 H1, extended 2026-12-23): on H1 the reference shows `H4/D1/W1/-`; on M5/M6/M10/M12 `M15/M30/H1/H4`; on M1-M4 `M5/M15/M30/H1`; on M15/M20 `M30/H1/H4/D1`; on M30 `H1/H4/D1/W1`; on H4/H6/H8/H12 `D1/W1/-/-`; on D1 `W1/-/-/-`; on W1/MN1 `-/-/-/-`. All five rows share those labels. Clicking a valid EMA sub-button maps to the displayed TF (`EMAH0`->`ABFEMA_1`, etc.); TFC maps `TFC0..3` to `ABFTFC_0..3`; `-` is a no-op. Clone MUST apply these chart-TF-aware labels and slot mappings dynamically at init/render/chart-change and reject invalid `-` slots.
- **Source:** 001-C001–C003/C014, 002-C025, C130; live reference UI-DIAG-20261222 and 2026-12-23 probes. **Status:** proven labels across 21 tested chart timeframes (standard plus exotic M2-M4/M6/M10/M12/M20/H2/H3/H6/H8/H12/MN1); click mapping sampled live on H1/H4 invalid and M10/M15 valid slots.
- **Acceptance:** Button on/off colors and sub-button labels match the floor-ladder rule for every chart TF; clicking valid sub-buttons draws the displayed TFs with matching slot prefixes and active colors; clicking `-` changes neither state nor objects; labels survive render/collapse-expand.

### **FR-036** Draw, refresh, cleanup
Tools draw on toggle-on and refresh on each new bar of the chart timeframe. Toggle-off MUST delete exactly that tool's own objects (ON/OFF dump diffs return to baseline). Per-tool object **name prefixes are a contract** (OBJECTS visibility and cleanup key off them; fixtures compare names), so the clone MUST use the same prefixes.
- **Source:** 002-C025–C108. **Status:** proven toggle diffs.
- **Acceptance:** Each tool ON/OFF pair diff returns baseline; object names match prefixes

### **FR-037** Timeframe-slot naming (not uniform)
- EMA / FIBO / POC / Trendlines: slot 0 = current chart TF; sub-slots 1..4 = next four standard ladder TFs after the chart-TF floor (e.g. M1: M5/M15/M30/H1; M10: M15/M30/H1/H4; H1: H4/D1/W1/invalid; D1: W1 only; W1/MN1: none). Valid only while ladder index <= W1.
- Trendlines: TF in the name (`ABFTL_M1_R`, `ABFTL_H4_R`); invalid slots are rejected.
- Higher-TF candles `ABFTFC`: slots 0..3 = the same next four standard ladder TFs after the chart-TF floor (M1 baseline M5/M15/M30/H1; H1 H4/D1/W1/invalid); no current-TF slot.
- **Source:** 002-C025/C027, C035/C037, C045/C047, C055/C057, C067/C073; live 2026-12-23 R-39. **Status:** proven; slot mapping sampled live on M10/M15 plus H1 prior and H4 invalid.
- **Acceptance:** Slot names verified per family: EMA/FIB/POC 0..4, TL TF names, ABFTFC 0..3, all following the chart-TF floor ladder and rejecting out-of-range slots.

### **FR-038** Immediate toggling
In session 002 the bottom-row toggles (SUPPLY/DEMAND, CANDLE TIMER, KEY LEVELS, SESSIONS, ICHIMOKU) responded laggy to *synthetic* clicks (missed clicks; one click hit SUPPLY/DEMAND instead of CANDLE TIMER). This is not proven reference behavior. The clone MUST toggle immediately.
- **Source:** 002-C089–C091, C092/C094/C096/C099/C104/C106, manifests. **Status:** ASSUMED (ratify in the first plan).
- **Acceptance:** Clone toggles immediately; synthetic-click lag documented as harness artifact in plan

## Acceptance scenarios
1. Given each tool ON/OFF capture pair, when toggled, then object diff returns to baseline and names match per-tool prefix contracts.
2. Given any chart TF, when the chart loads/changes, then sub-button labels show the next four standard ladder TFs after the chart-TF floor (`-` beyond W1); valid slots draw the mapped TFs (EMA/FIB/POC slots 0..4, TL TF names, higher-TF candles 0..3), invalid `-` slots no-op, and collapse/expand keeps the labels.
3. Given bottom-row toggles, when clicked in clone, then toggles respond immediately; synthetic click lag is documented harness artifact only.

## Success criteria
- Button states/labels and object prefixes match C001–C003/C014/C025/C130/R-15; cleanup diff returns baseline for each tool pair.

## Out of scope
- Individual tool algorithms (010–017) and OBJECTS global visibility toggle (019).
- Treating synthetic-click lag as reference behavior (FR-038 ASSUMED).

## Assumptions, residuals and verification notes
- FR-038 immediate toggling is ASSUMED to ratify in first plan; synthetic-click lag in captures is not proven reference behavior.
- Exact prefix list controlled by OBJECTS (R-15) includes `ABFTL, ABFEMA, ABFEMB, ABFFIB, ABFPOC, ABFTFC, FVGQS, ABFIFVG, ABFSTR, FM_OB, ABFZ, PP_RSIDIV, DDH_CTIMER, PP_SESS, ABFICH, PP_NEWS, ABFKL`; no `ABFKA`.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
- Dynamic sub-button rule is live-derived (R-39 + `live-dynamic-tf-subbuttons-2026-12-23.md`): all 21 chart TFs labels proven; click mapping sampled on M10/M15/H4 plus prior H1; active-tool refresh during chart-TF switches was not re-exercised and remains bounded.
