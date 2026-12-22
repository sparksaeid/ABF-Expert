# Spec 004 — Order sizing modes and SL/TP/RR inputs

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §6.1, Appendix B, Appendix B.2; R-08/R-13/R-16/R-32/R-03/R-01
- **Requirements (5):** FR-007, FR-008, FR-009, FR-010, FR-011
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the three sizing modes, numeric SL/TP/RR boxes and steppers, high-risk warning dialog, and magic/comment metadata contract that every order path depends on.

## Scope
- LOT/%RISK/$RISK formulas with floor-to-step/clamp behavior; raw typed edits accepted unfiltered; steppers and observed fallbacks.
- SL/TP point boxes with 10-point steppers and default fallback; independent RR box with 0.5 stepper and quick-default fallback; exact high-risk modal text/Yes/No; clone magic default 990012 (reference preset 990011; owner decision 2026-12-22) and comment formats.

## Requirements
### **FR-007** Sizing modes
Modes LOT / % RISK / $ RISK, one numeric edit `PPUI_EDIT_SIZE` and `-/+` steppers (`PPUI_STP_SIZE_M/P`). Respecting broker volume step/min/max is observed by flooring to the symbol volume step. The `+`/`-` stepper changes LOT by 0.01; at 0.01 further `-` clicks leave 0.01 unchanged (R-13). Typed edit text is not filtered at entry: R-16/R-32 typed `0`, `-1`, `1000` and non-numeric characters into the LOT edit and each was displayed verbatim with no journal/Alert. Action behavior is observed: nonpositive/zero LOT falls back to the broker minimum 0.01 lots; `1000` is clamped to the broker volume_max 100.00 lots (SET then shows the High Risk Warning dialog; No aborts); non-numeric text leaves the previous armed setup's state until re-arm; editing while a setup is armed does not redraw the existing lines. The formulas are:
- LOT: edit value is the lot size directly (clamped to broker volume min/max at action time).
- %RISK: `lots = floor_to_step( (riskPct/100) * accountEquity / (SL_points * valuePerPointPerLot) )`.
- $RISK: `lots = floor_to_step( riskUSD / (SL_points * valuePerPointPerLot) )`.

Observed examples on the evidence account with SL=100 points: `%RISK=0.50` produced 0.04 lots and a displayed `SL -$4.00`; `$RISK=10.00` produced 0.10 lots and a displayed `SL -$10.00` / `TP +$100.00` at TP=1000. The displayed dollar risk uses the floored lot size.
- **Acceptance:** the three modes reproduce the observed `0.04` and `0.10` lots for the stated inputs; percentages/amounts and setup text match the floored lots; LOT 0/-1 -> 0.01, 1000 -> 100.00 clamp, high-risk dialog with No abort.
- **Source:** 001-C001, preset, runtime evidence R-08/R-13/R-16/R-32. **Status:** proven.

### **FR-008** SL and TP boxes
`PPUI_EDIT_SL/TP` accept values in points (captured panel 100/1000; input defaults 500/500). Typing a new SL while a setup is drawn MUST change the box but **not** move drawn lines (C136: SL 100?200, line unchanged); the edited value persists after the setup is removed (C138). The `+` steppers increment by 10 points (observed SL 100?110, TP 1000?1010; R-13); the matching `-` steps restore the values. Typed `0` or negative values are accepted by the box; the next fresh setup falls back to `InpDefaultSL=500` / `InpDefaultTP=500` instead of rejecting or clamping to zero (C076?C093, R-32). Very large strings (`1000000`) are also displayed verbatim at entry with no reject/journal.
- **Acceptance:** SL box 200 leaves line prices unchanged; next setup uses the new value (or input default fallback for nonpositive values); SL/TP `+` increment 10 points and `-` decrement 10 points.
- **Source:** 001-C001, 002-C135/C136/C138, preset, runtime evidence R-13/R-32. **Status:** proven behavior, fallback and 10-point stepper.

### **FR-009** RR box
`PPUI_EDIT_QR` (default 2.0) is independent: it MUST NOT resize SL/TP lines. It feeds SCALP DRAG TP (FR-020) and the R:R labels. Tooltip: "SCALP DRAG: take profit in R (2 = the TP is 2 x the distance between the entry and the stop)". The `+` stepper increments by 0.5 (observed 2.0?2.5; R-13), and `-` returns 2.5?2.0. Raw typed text is accepted verbatim (`0`, `-1` displayed at entry); when a scalp drag is armed with QR=0, the TP uses the input fallback `InpQuickDefaultR=2.0` (C206: entry3712.78, SL3711.12, TP3717.36 = 2?1.66 + 3?0.42).
- **Acceptance:** RR box independent of line geometry; +/- steps 0.5; QR=0 falls back to InpQuickDefaultR=2.0 on scalp TP; raw text displayed verbatim.
- **Source:** 001-C001, 002-C135, runtime evidence R-13/R-32. **Status:** proven behavior, 0.5 stepper and invalid-value fallback.

### **FR-010** High-risk warning
When planned risk is at/above `InpRiskWarnPct` (observed threshold 2.00 % of balance), SET MUST block on a modal dialog; proceeding requires Yes. Exact observed lines (values placeholder):
```text
This order risks <risk%> of your balance ($ <riskUSD>) if SL is hit.
That is above your <threshold%> warning threshold.

Open it anyway?
```
Yes proceeds; dismissing the dialog (No) sends no order (verified by absence of any order/deal after a dialog sequence). The dialog itself emits no separate Alert or journal line.
- **Acceptance:** at/above threshold SET blocks; only Yes proceeds; abort sends no order; C150/C160 plus runtime log dialog sequences.
- **Source:** 002-C150/C160 manifests, local Experts log 2026-12-09, runtime evidence R-01, preset. **Status:** proven.

### **FR-011** Magic number and comments
Orders MUST carry the configured `InpMagic`; clone default is **990012** (owner decision 2026-12-22, separating clone orders from the licensed reference expert's 990011 preset; `PPUI_FOOT` displays `Magic 990012`). The archived reference preset/SRS Appendix A retains 990011 and the input-contract fixture remains the reference baseline. Observed entry comments:
- market entry: `ABF-Market#<suffix>`
- pending buy: `ABF-PendBuy#<suffix>`
- scalp drag: `ABF-Quick#<suffix>`

The suffix equalled the last four digits of the evidence account. Only one account was observed, so the general suffix rule is **proven on this account / ASSUMED to generalise**. EA-created close orders carry an empty comment; the broker records close reasons as `[sl <price>]` / `[tp <price>]`. `ABF-PendSell#` inherits the pending-buy family but was not directly exercised.
- **Acceptance:** history entries match the three observed patterns; close orders have no EA comment; suffix is account-last4 on the evidence account.
- **Source:** preset, 001-C001, runtime evidence R-03. **Status:** proven (one account) / ASSUMED suffix generalization.

## Acceptance scenarios
1. Given SL=100 and observed account state, when sizing is LOT/%RISK/$RISK with captured inputs, then setup text and lots reproduce 0.04 and 0.10 examples and invalid/raw values follow observed action-time rules.
2. Given planned risk at/above `InpRiskWarnPct`, when SET is pressed, then the exact four-line dialog blocks; Yes proceeds, No/dismiss sends no order and no separate Alert/journal line.
3. Given an armed setup, when SL/TP/RR text is edited, then existing lines are not redrawn and the new value/fallback applies on the next action as captured.

## Success criteria
- Pure sizing/input tests match all SRS examples and edge cases (0/-1/1000/non-numeric/zero/negative/large).
- Fixture scenarios match C001/C134–C140/C150/C160 and R-08/R-13/R-16/R-32 evidence.

## Out of scope
- Actual order placement (feature 005) and scalp drag (006).
- Broker-side validation beyond observed messages (feature 005).

## Assumptions, residuals and verification notes
- FR-011 comment suffix equals account last four digits on the observed account; general suffix rule is ASSUMED to generalise (one account observed). `ABF-PendSell#` inherited but not directly exercised.
- Clone default magic 990012 is an intentional owner-directed deviation from the reference preset 990011 (owner decision 2026-12-22) so clone and reference orders never collide; all filtering still uses `InpMagic` dynamically and treats 990011 as foreign in clone.
- Sizing formulas rely on broker symbol volume step/min/max and `valuePerPointPerLot` at action time; no invented spread/cost term beyond observed evidence.
- High-risk threshold observed 2.00% of balance (`InpRiskWarnPct`); dialog emits no separate Alert/journal.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
