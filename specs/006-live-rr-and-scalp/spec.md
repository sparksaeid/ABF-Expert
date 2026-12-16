# Spec 006 — Live R:R label, lock, quick-RR buttons and scalp drag

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `a90ca609c2af6baf401bc50bab66dae367b298b9d9a5f0e0d1b1df6acac7377d`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §6.3, Appendix B, Appendix B.2; R-02/R-03/R-11/R-32/C112/C113/C162/C163/C186/C189
- **Requirements (4):** FR-018, FR-019, FR-020, FR-021
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the live R:R controls (label, lock, quick-RR 1..5), `InpShowLiveRR` visibility, SCALP DRAG one-shot entry with spread-cost TP formula, and resting scalp pending modifications.

## Scope
- Live R:R formula and `PP_RRLBL`/`PP_RRLOCK`/quick-RR cluster/`PP_PFLOCK` behavior; lock persistence/retarget/clear; quick-RR TP recompute.
- `InpShowLiveRR` visibility; SCALP DRAG toggle/hotkey, snap/min pixel thresholds, spread-cost TP formula, one-shot auto-off; resting pending drag behavior preserving comment suffix.

## Requirements
### **FR-018** R:R label, lock and quick-RR buttons
`PP_RRLBL` (with `PP_RRLOCK`, the `PP_RR_1..5` cluster, and `PP_PFLOCK` in MARKET mode) is present in setup and market captures (`R:R 7.73` in C134, `R:R 4.31` in C139). `PP_RRLOCK` tooltip: "Click to lock the TP at its current R:R (stays locked for all next trades)".
- The live label formula is `RR = (TP - P) / (P - SL)` for BUY and `RR = (P - TP) / (SL - P)` for SELL, where `P` is live market price (R-02/R-03).
- Quick-RR buttons `1..5` set the TP so the live label becomes exactly `1.00..5.00`; the clicked button highlights purple. Observed for every n in 1..5: TP point distance from entry = `184, 326, 468, 610, 752` at SL=100 and spread=42, i.e. 142 points per RR step (consistent with the live-price formula using the click-time price).
- `PP_RRLOCK` toggles green (locked) and locks the current R:R: a new setup armed after toggling P.BUY off/on kept the locked R:R (TP recomputed for the new setup). Clicking a quick-RR button while locked moves TP and updates the locked R:R to that n. Clicking the green lock again clears the lock (button gray); the next setup uses the input TP/RR defaults again (observed new setup: TP 1000 pt, `R:R 6.75`).
- Toggling the active entry mode off/on removes/recreates the setup; no order is sent by arming, quick-RR or lock.
- **Acceptance:** all five quick-RR buttons set `R:R` to n.00 and move TP; lock persists across new setups, can be retargeted by quick-RR, and clears on second click; next setup returns to input defaults.
- **Source:** 002-C134/C135/C139, 001-C001 tooltips, runtime evidence R-02/R-03/R-11. **Status:** proven.

### **FR-019** `InpShowLiveRR`
Default `true` shows the open-trade `PP_RTXT_RR_<ticket>` live R:R label (e.g. `R:R  -0.41R   /   target 9.63R`). `InpShowLiveRR=false` hides only that RR label and leaves `PP_RTXT_SL_<ticket>`, `PP_RTXT_TP_<ticket>` and their `_H` labels visible (C112/C113, R-32).
- **Source:** preset, 002-C134/C139, runtime evidence R-32. **Status:** proven.
- **Acceptance:** true draws the RR label; false omits only PP_RTXT_RR while SL/TP labels remain.

### **FR-020** Scalp drag
A toggle (button, and `Q` when keys are on). Armed: press on chart = entry price, release = SL price; `InpQuickSnapPx=8`, `InpQuickMinPx=6`. A drag shorter than `InpQuickMinPx` (e.g. dy4px at default6) is ignored and SCALP stays ON; dy8px places one pending order and switches SCALP DRAG OFF. With `InpQuickMinPx=20`, dy12 is ignored. TP = `entry ? (R ? |entry ? SL| + (R+1) ? spread_price)` for BUY/SELL respectively, where `R = PPUI_EDIT_QR` (default 2.0) and `spread_price = spread_points ? point` (42 pts = 0.42 price on XAUUSD_l): default R=2 gives extra spread cost `3?0.42=1.26` and R=3 gives `4?0.42=1.68`. Live C186 sample: entry3711.22, SL3709.62 (risk1.60), TP3715.68 (TP-entry4.46 = 2?1.60+3?0.42), comment `ABF-Quick#<suffix>`.
- **Acceptance:** C162 produced two resting buy-limit orders with `ABF-Quick#<suffix>`: entry 3688.56 / SL 3686.62 / TP 3693.70 and entry 3693.53 / SL 3691.27 / TP 3699.31; orders_total=2 then C163 CANCEL returns to0; C186 formula and drag thresholds match.
- **Source:** 001-C001 tooltips, 002-C162/C163, preset, runtime evidence R-02/R-03/R-32. **Status:** proven.

### **FR-021** Resting scalp pendings
Pending orders from scalp drag rest until filled/cancelled; their chart lines are draggable to modify them. Dragging the resting **entry** line moves entry, SL and TP together (C189: 3711.22/3709.62/3715.68 ? 3711.78/3710.18/3716.24, all +0.56; earlier 3708.94/3707.56/3712.96 ? 3710.02/3708.64/3714.04) and preserves the `ABF-Quick#<suffix>` comment in order metadata. Dragging the **SL** line moves only SL while entry and TP stay unchanged (earlier live journal: SL 3707.56?3707.69, TP unchanged). CANCEL cancels all EA pending orders with the exact template.
- **Acceptance:** resting pending survives until cancel/fill; entry-line drag shifts all three prices and preserves comment suffix; SL-line drag changes only SL; CANCEL template matches.
- **Source:** 001-C001 tooltip, 002-C162, live journal 2026-12-15, runtime evidence R-32. **Status:** proven.

## Acceptance scenarios
1. Given quick-RR button n pressed, when live label updates, then `R:R` becomes n.00 and TP moves to keep that ratio; locked state persists/retargets/clears as captured.
2. Given SCALP DRAG armed, when drag is shorter than min pixels or release above threshold, then ignore/replace rules apply; accepted drag places one pending order with `ABF-Quick#` comment and formula including `(R+1)*spread_price`.
3. Given resting scalp pending, when entry line or SL line is dragged, then entry drag moves all three prices preserving comment suffix, SL drag moves only SL.

## Success criteria
- All quick-RR 1..5, lock, visibility, drag threshold/formula and resting modify traces match captured evidence/R-02/R-03/R-11/R-32.

## Out of scope
- Exit trailing/auto-close (007) and general order gateway failures (005).
- Invented slippage/spread assumptions beyond observed formula and evidence values.

## Assumptions, residuals and verification notes
- Suffix generalization from FR-011 applies to `ABF-Quick#<suffix>` (observed account last4).
- TP formula uses `R = PPUI_EDIT_QR` (fallback InpQuickDefaultR=2.0 when 0) and `spread_price = spread_points * point` as proven in C186/R-32.
- Esc cancels drag and gesture ends at release; no auto-repeat/other untested threshold behavior claimed.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
