# Spec 007 — Trade exit management: partials, selective closes, risk-free, trailing and auto-close

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §7, §11, Appendix B, Appendix B.2; R-01/R-02/R-10/R-33/C145–C161/C257/C260/C261
- **Requirements (7):** FR-022, FR-023, FR-024, FR-025, FR-026, FR-027, FR-028
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Recreates every exit control for EA-owned positions: exact partial-close rounding, profit/loss-only closes, spread-safe risk-free, trail/profit-trail logic, auto-close R-ladders and persisted auto-close percent precedence.

## Scope
- 25/50/75/100% partial closes, CLOSE PROFIT/LOSS selectivity, RISK FREE break-even, TRAIL STOP, PROFIT TRAIL gate, AUTO CLOSE levels/R arithmetic and logs.
- `InpAutoPartialPct=50.0` input default vs persisted panel value precedence; all actions only on this EA's magic positions on chart symbol.

## Requirements
### **FR-022** Partial close 25/50/75/100 %
Close that share of each open position, floored to the volume step; a below-minimum result sends nothing and logs the skip template. The share is applied to the position's **current** volume at click time.
- **Acceptance:** verbatim log lines `ABF Expert: closed 25% on 1 position(s).`, `ABF Expert: closed 50% on 1 position(s).`, `ABF Expert: closed 75% on 1 position(s).`, `ABF Expert: closed 100% on 1 position(s).`; live 0.04-lot position: 25% closes 0.01 (0.03 left), 75% on the 0.03 remainder closes 0.02 (0.01 left), 25% on the 0.01 remainder sends nothing and logs `ABF Expert: 1 position(s) skipped (below broker's minimum volume step, or not owned by this EA).`, 100% closes 0.01; C152/C153 match 50/100.
- **Source:** 002-C152/C153, runtime evidence R-01/R-10. **Status:** proven (all four buttons + below-minimum skip).

### **FR-023** CLOSE PROFIT / CLOSE LOSS
CLOSE PROFIT closes only positions in profit; CLOSE LOSS only those in loss; the journal reports counts with these exact templates:
`ABF Expert: closed <n> position(s) in profit, <m> left open.`
`ABF Expert: closed <n> position(s) in loss, <m> left open.`
- **Acceptance:** hedged pair (BUY loser, SELL winner): C157 closes 0; C158 closes the profitable SELL (`positions_total=1`); C159 closes the losing BUY (`positions_total=0`); runtime log lines match.
- **Source:** 002-C155–C159, runtime evidence R-01. **Status:** proven.

### **FR-024** RISK FREE
Move each owned position's SL to a spread-safe break-even (tooltip: "Move the SL of the open trades to a spread-safe break-even"). Cost inputs `InpCommissionPerLot` / `InpExtraCostPoints` default 0. C149 after SL close is a no-op; not-owned / too-close positions are skipped. Exact templates:
`ABF Expert: <n> position(s) set risk-free (SL moved to spread-safe breakeven).`
`ABF Expert: <n> position(s) skipped - too close to market/broker stop level, or not owned by this EA.`
- **Acceptance:** C149 no-op; runtime log shows risk-free success and skip templates; no foreign position is modified.
- **Source:** 001-C001 tooltip, 002-C149/C160/C161, runtime evidence R-01/R-02. **Status:** proven.

### **FR-025** TRAIL STOP
Trails SL behind favorable price by the distance in the TRAIL edit box (captured 150 points; live runs also tested 50 points). On a SELL, SL updates while price moves favourably and sits near market + distance; updates happen on new favourable prices, not on a fixed timer, and a no-op modification is skipped. Trailing occurs immediately behind favourable ticks even while the position is at a floating loss and does not require PROFIT TRAIL (C138/C148, R-33). On trade close the expert reports `ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.` and the trail toggles return to OFF (C151/C161).
- **Acceptance:** trail distance follows the TRAIL box; SL updates on favourable ticks and skips no-op modifies; post-close log/toggles as above.
- **Source:** 001-C001, 002-C151/C161, runtime evidence R-01/R-02/R-33. **Status:** proven.

### **FR-026** PROFIT TRAIL
Distance box captured 300; tooltip "Profit trail ON / OFF (starts after the profit in the box)". Live gate behavior (R-33): with TRAIL STOP ON, PROFIT TRAIL does not delay trailing ? TRAIL STOP behaves immediately regardless of the profit box. With TRAIL STOP OFF and PROFIT TRAIL ON, no SL move occurs while floating profit in points is below the PTRAIL box value (C134: profit90 < box300), and when profit reaches the box the SL is moved using the TRAIL distance (C150/C151: PTRAIL box1, profit?1 pt moved SL; closing reset both toggles). PROFIT TRAIL is therefore a profit-threshold gate/enabler for trailing, not inert.
- **Acceptance:** controls/tooltip present; PTRAIL alone blocks trailing below box and moves SL after box; both-ON behaves as immediate TRAIL STOP; close resets toggles.
- **Source:** 001-C001 tooltip, live journals C134/C138/C148/C150/C151, runtime evidence R-33. **Status:** proven.

### **FR-027** AUTO CLOSE
Toggle + percent edit (captured 45). Tooltip contract: at every R level below final TP (1R, 2R, ...) close that percent of the position and move the remainder's stop to the previous R level (1R->break-even, 2R->1R, ...).
- **Observed level arithmetic (R-01/R-02/R-33):** for BUY BE=entry+spread, for SELL BE=entry-spread; subsequent stop levels are `(nR)=BE +/- n*(BE - initialSL)` (BUY plus, SELL minus). Exact logs: `ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even|1R|2R)` and `ABF Expert auto close: <pct>% x <n> level(s) -> <vol> lots closed (ticket <ticket>)`.
- **Level 1:** 2026-12-15 SELL 0.04 entry3717.12 SL3718.40 spread0.42 moved to BE3716.70 and logged `45% x 1 level(s) -> 0.01 lots closed`; remaining0.03 protected at BE; later stopped. BUY 2026-12-09 entry3806.99 SL3804.99 spread0.42 gave BE3807.41 and later stop levels3809.83 (1R)/3812.25 (2R).
- **Level >=2 (proven live C260/C261, R-33):** SELL 0.04 entry3710.60 SL3711.28 spread0.42: first trigger moved SL to BE3710.18 and closed0.01 leaving0.03; second R-level trigger logged `stop ... moved to 3709.08 (1R)` and `45% x 1 level(s) -> 0.01 lots closed`, leaving volume 0.02 with SL3709.08 (=BE-(SL_initial-BE), 1R) and TP unchanged3705.68. The 45% of remaining0.03 (0.0135) is floored to broker volume step0.01; each level event closes pct of current remaining volume floored to step (skip sub-minimum partials while still moving stop); stop moves to previous R level. C261 capture confirms live position metadata.
- **Acceptance:** level-1 and level-2+ partials and R-level arithmetic verified (C260/C261 objects/probe + journal); no orders left after cleanup.
- **Source:** 001-C001 tooltip, 002-C161, live journal/captures C257/C260/C261, runtime evidence R-01/R-02/R-33. **Status:** proven.

### **FR-028** Auto-close percent default
`InpAutoPartialPct=50.0` is the input default, while the captured reference panel shows 45 because persisted panel state `ABF_<symbol>_<account>_appct` (R-05: `appct` partial %, `acpct` 4.8 AUTO-CLOSE DD limit %) overrides the input default on re-attach; applying a preset with `InpAutoPartialPct=50.0` did not overwrite the displayed 45 in live tests. The auto-close percent edit accepts typed raw values with no entry filter; its action value is used floor-to-volume-step for partial closes (R-10/R-32).
- **Acceptance:** Input default 50.0 preserved; persisted panel value 45 restored across re-attach; raw edit accepted; action value floored to volume step for partials.
- **Source:** preset, 002-C108, runtime evidence R-05/R-10/R-32. **Status:** proven persistence precedence and edit behavior (fresh-profile first-run initialization not separately observed; clean-state initial value follows input default).

## Acceptance scenarios
1. Given owned 0.04-lot position, when 25/75/25/100 partial clicks occur, then volumes/remaining lots match floor-to-step sequence and skip template emits when below broker minimum.
2. Given hedged positions, when CLOSE PROFIT or CLOSE LOSS runs, then only profitable or losing EA positions close with exact `<n> ... <m> left open` templates.
3. Given AUTO CLOSE ON and price reaches R levels, then percent of current remaining volume is floored, stop moves to BE/1R/2R and exact logs emit; level 2+ proof C260/C261 replayed.
4. Given both trail toggles and close events, then PROFIT TRAIL gate/immediate TRAIL behavior matches R-33 and close resets toggles OFF with exact log.

## Success criteria
- All exit templates, volumes, R-level prices and toggle resets match runtime evidence and captured fixtures; foreign/non-owned positions untouched (SEC-004).

## Out of scope
- Drawdown/risk lock controls (008) and history-before-publication rules (000/002).
- Hedging-net/unobserved broker modes beyond captured single account evidence.

## Assumptions, residuals and verification notes
- All exit controls act only on configured `InpMagic` positions (clone default 990012; reference preset 990011 is foreign) on chart symbol; foreign/magic-0 untouched.
- Auto-close partial uses floor-to-step on current remaining volume; sub-minimum partial sends nothing while stop still moves; level1/level2+ proven live (C260/C261).
- Trailing updates on favourable ticks, not a fixed timer; `InpCommissionPerLot`/`InpExtraCostPoints` default 0 used in risk-free break-even.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
