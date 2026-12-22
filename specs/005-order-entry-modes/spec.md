# Spec 005 — Order entry modes, SET/CANCEL and broker failure semantics

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §6.2, Appendix B, Appendix B.2; R-01/R-02/R-03/R-10/C134–C145/C162/C163
- **Requirements (6):** FR-012, FR-013, FR-014, FR-015, FR-016, FR-017
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the reference entry workflow: P.BUY/P.SELL line setup, draggable lines with live R:R, MARKET/DIR, SET order submission, CANCEL pending cleanup and exact broker rejection messages without invented behavior.

## Scope
- P.BUY/P.SELL setup objects/labels; draggable lines recomputing live R:R and leaving edit boxes unchanged; MARKET mode/DIR/PP_PFLOCK.
- SET pending/market orders with rejection retention and verbatim broker answers; CANCEL all EA pendings only (configured `InpMagic`, clone default 990012; reference 990011 is foreign); invalid stops (10016) and unknown-retcode fallback.

## Requirements
### **FR-012** P.BUY / P.SELL setup
Draw entry/SL/TP lines (`PP_LINE_ENTRY/SL/TP`), zones (`PP_ZONE_SL/TP`), R-grid labels (`PP_RGRID_*`), texts (`PP_TXT_*`) and the RR label. With `InpPendingOffset=0`: entry = live price ∓ SL distance; SL = entry ∓ SL points; TP = entry ± TP points. Clicking the active mode again removes the whole setup.
- **Acceptance:** C134 reproduced — entry 3731.77, SL 3730.77, TP 3741.77 at SL 100 / TP 1000; C138 removal.
- **Source:** 002-C134, C138. **Status:** proven.

### **FR-013** Draggable lines
Lines are draggable. Dragging SL MUST move its price and recompute RR labels from the new distances; the SL edit box MUST stay unchanged.
- **Acceptance:** C135 — SL 3730.77→3729.33, RR label 7.73→3.61.
- **Source:** 002-C135, runtime evidence R-02/R-03. **Status:** proven (live-price R:R formula; no extra spread/cost term).

### **FR-014** MARKET mode and DIR
MARKET draws SL/TP lines around live price (no entry line) plus `PP_PFLOCK`. DIR toggles BUY/SELL and the button text shows the current direction.
- **Source:** 002-C139 (MARKET SELL), C141, C166 (final restore differs by the DIR state bit). **Status:** proven.
- **Acceptance:** MARKET mode objects show SL/TP lines + PP_PFLOCK, DIR SELL; DIR toggles state bit

### **FR-015** SET
SET places once from the current setup: pending STOP orders from P.BUY/P.SELL lines, a market order in MARKET mode. On broker rejection the setup lines MUST remain and an Alert plus journal line MUST report the broker answer, e.g. for 10018:
`ABF Expert: the order was NOT placed - the broker answered: market closed (code 10018) - the market is closed for this symbol.`
- **Acceptance:** C137/C140 reproduced; pending fill + immediate SL exit observed in C145.
- **Source:** 002-C137/C140/C144/C145, runtime evidence R-01/R-02. **Status:** proven; observed broker failures 10016/10018/10031 and validation failures; unknown codes use verbatim fallback.

### **FR-016** CANCEL
CANCEL MUST delete **all** pending orders of this EA (`InpMagic`; clone default 990012) on this symbol, and nothing else (never magic-0, reference 990011 or foreign orders).
- **Acceptance:** C162 placed 2 scalp pendings (`orders_total=2`); C163 cancelled both (`orders_total=0`); journal template `ABF Expert: <n> pending order(s) cancelled by the CANCEL button / its keyboard shortcut.` observed verbatim (2 pending orders cancelled).
- **Source:** 002-C162/C163, capture-log, runtime evidence R-01/R-10. **Status:** proven.

### **FR-017** Invalid stops
Invalid-stop handling is observed. Exact pattern:
```text
ABF Expert: the order was NOT placed - the broker answered: invalid stops (code 10016) - the entry / SL / TP is too close to the market price. This broker needs at least <n> points.
```
A matching `Alert:` line is emitted. The clone MUST NOT silently fix or retry with invented prices; unknown retcodes use the same verbatim broker-text fallback.
- **Acceptance:** invalid stops leave the setup lines and emit the exact message/Alert; observed in the 2026-12-09 runtime session.
- **Source:** 002-C137/C140 pattern, runtime evidence R-01/R-02. **Status:** proven.

## Acceptance scenarios
1. Given InpPendingOffset=0, when P.BUY/P.SELL is activated, then setup lines/zones/R-grid/text/label match captured prices and activating again removes the setup.
2. Given a drawn SL line, when dragged, then SL price updates and R:R label recomputes from live price; SL edit box stays unchanged.
3. Given broker rejection (e.g., 10018 market closed / 10016 invalid stops), when SET is pressed, then setup lines remain, Alert + exact journal template emit, and no silent fix/retry occurs.
4. Given EA pending orders, when CANCEL is pressed, then only `InpMagic` (clone default 990012) orders on this symbol are deleted with exact count template.

## Success criteria
- Fixture traces reproduce C134/C135/C137/C139/C140/C141/C144/C145/C162/C163/C166 and R-01/R-02.
- Broker retcodes and templates match verbatim; unknown codes use the same fallback without guessing.

## Out of scope
- Scalp drag creation/modify (006) and exit/risk controls (007–008).
- Changing broker-enforced stops or retrying with invented prices (NFR-003).

## Assumptions, residuals and verification notes
- Observed broker failures 10016/10018/10031 and validation failures are templates; unknown retcodes use the same verbatim broker-answer fallback.
- Live `DIR` state bit captured differences at C141/C166 are included in fixture expectations; no order is sent by arming/DIR toggles.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
