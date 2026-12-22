# Spec 009 — Chart tools common rules: buttons, draw/cleanup, naming and toggling

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.1, Appendix B, Appendix B.2; R-15/C001–C003/C014/C025/C130
- **Requirements (4):** FR-035, FR-036, FR-037, FR-038
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Defines the shared chart-tool contract: active/inactive button colors, H1 sub-button labels, draw/refresh/cleanup lifecycle keyed by exact object-name prefixes, timeframe-slot naming, and immediate toggling.

## Scope
- Tool button colors (active 7457838 / inactive 4471351), group/sub-buttons and H1 labels `H4/D1/W1/-`.
- Draw on toggle-on and refresh on new chart bar; toggle-off deletes exactly that tool's objects by prefix; non-uniform slot naming contract; immediate toggling assumption (FR-038).

## Requirements
### **FR-035** Buttons and sub-buttons
Each tool is toggled by its panel button (coordinates in Appendix B at zoom 1.0). Active = green background 7457838; inactive = gray 4471351. Multi-timeframe tools have a group button plus independent sub-buttons. On an H1 chart the four sub-button texts are `H4`, `D1`, `W1`, `-` (no `MN1`; the meaning of `-` is unresolved).
- Black-box live comparison (2026-12-22): on an H1 chart the reference shows `H4/D1/W1/-` on all five higher-TF sub-button rows (TLH/EMAH/FIBH/POCH/TFC); clicking EMAH0/EMAH1 activates H4/D1 slots (prefix `ABFEMA_1`/`ABFEMA_2`), clicking `-` is a no-op; TFC0..2 draw H4/D1/W1 (`ABFTFC_0..2`) and TFC3 `-` is a no-op. Clone MUST apply these chart-TF-aware labels and slot mappings dynamically at init/render/chart-change and reject invalid `-` slots.
- **Source:** 001-C001–C003/C014, 002-C025, C130; live reference UI-DIAG-20261222. **Status:** proven H1 labels plus M1 slot baseline; other chart-TF labels remain bounded.
- **Acceptance:** Button on/off colors and sub-button labels match dumps including H4/D1/W1/- on H1; clicking H4/D1/W1 sub-buttons draws those timeframes and clicking `-` changes neither state nor objects.

### **FR-036** Draw, refresh, cleanup
Tools draw on toggle-on and refresh on each new bar of the chart timeframe. Toggle-off MUST delete exactly that tool's own objects (ON/OFF dump diffs return to baseline). Per-tool object **name prefixes are a contract** (OBJECTS visibility and cleanup key off them; fixtures compare names), so the clone MUST use the same prefixes.
- **Source:** 002-C025–C108. **Status:** proven toggle diffs.
- **Acceptance:** Each tool ON/OFF pair diff returns baseline; object names match prefixes

### **FR-037** Timeframe-slot naming (not uniform)
- EMA / FIBO / POC on an M1 chart: slot 0 = current chart TF, 1 = M5, 2 = M15, 3 = M30, 4 = H1.
- Trendlines: TF in the name (`ABFTL_M1_R`, `ABFTL_M5_R`).
- Higher-TF candles `ABFTFC`: slots 0..3 = first..fourth sub-button (M5/M15/M30/H1 on M1); no current-TF slot.
- **Source:** 002-C025/C027, C035/C037, C045/C047, C055/C057, C067/C073. **Status:** proven.
- **Acceptance:** Slot names verified per family: EMA/FIB/POC 0..4, TL TF names, ABFTFC 0..3

### **FR-038** Immediate toggling
In session 002 the bottom-row toggles (SUPPLY/DEMAND, CANDLE TIMER, KEY LEVELS, SESSIONS, ICHIMOKU) responded laggy to *synthetic* clicks (missed clicks; one click hit SUPPLY/DEMAND instead of CANDLE TIMER). This is not proven reference behavior. The clone MUST toggle immediately.
- **Source:** 002-C089–C091, C092/C094/C096/C099/C104/C106, manifests. **Status:** ASSUMED (ratify in the first plan).
- **Acceptance:** Clone toggles immediately; synthetic-click lag documented as harness artifact in plan

## Acceptance scenarios
1. Given each tool ON/OFF capture pair, when toggled, then object diff returns to baseline and names match per-tool prefix contracts.
2. Given M1/M5/M30/H1 slots, when tools draw, then EMA/FIB/POC use slots 0..4, Trendlines include TF in name, higher-TF candles use 0..3 with no current-TF slot.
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
