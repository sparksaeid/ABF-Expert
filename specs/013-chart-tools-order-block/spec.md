# Spec 013 — Order Block tool

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.3 (FR-046), Appendix B.2; R-29/R-35/C083/C084 + live captures
- **Requirements (1):** FR-046
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements FM_OB zones (ZONE/MID/TEXT per zone), member invariants and combined-zone aggregation, with explicit bounded residual scoring/grade/selection behavior.

## Scope
- Order-block zone geometry/bounds/MID/TEXT/time2/state labels FRESH/TOUCHED xN/BROKEN; strict w=5 BOS candidate member invariants; grade/score text; combined-zone union bounds/touch sum.
- Bounded residuals: exact score formula, dynamic grade thresholds and residual selection filter are not parity-proven.

## Requirements
### **FR-046** Order Block
`FM_OB_MT5_<i>_ZONE/MID/TEXT` per zone - 5 zones = 15 objects (C083). TEXT patterns: `BUY | C | 656 | FRESH`, `SELL | C | 577 | BROKEN`, `SELL | C | 473 | BROKEN`, `SELL | C | 485 | BROKEN`, `BUY | B | 1227 | TOUCHED x1 | COMBINED`.
- **Fixture/follow-up verified (R-29/R-35):** zone type20, MID type2, TEXT type101 anchor8 Tahoma8; mid=(top+bot)/2, bounds/text/time2/state FRESH/TOUCHED xN/BROKEN match 27/27 (non-combined state 24/24); every displayed raw member is a strict w=5 BOS candidate whose anchor is the extreme candle over [pivot..first close-break], anchor itself strict >=6-bar fractal pivot, pivot->break gap >=11 bars, anchor->break <=24 bars (18 members, 9 captures); combined zones = union bounds, earliest time1, additive member touch sum (C083 and C003 x1+FRESH=x1), appended last, combined score consistent with member sums. Exact grade/score/selection residuals: candidate universe 294-309 per capture, invariant funnel leaves 8-15 per direction vs 3 displayed raw per direction; single-feature thresholds, liquidity sweep, FVG confluence, top-3-by-displayed-score, latest-pivot/global-extreme/zigzag state machines and state cap do not explain shown/excluded sets; score static per zone with volume-dominated proxy (r=.970 vs avg leg volume, ratio~2.9, range2.37-3.32; no exact formula, RMSE~18-35); grade is not a static score threshold (same zone 1057 B->A, 904 C->B across captures) and correlates with rolling candidate-pool percentile of volume proxy (720-bar: A~100%, B~83-96%, C~0-73%) though exact thresholds/pool are unproven. These scoring/grading/selection residuals are bounded, not parity-proven.
- **Acceptance:** 15 OB objects with captured text strings; 27/27 geometry/bounds/state/text and 18/18 member invariants match; residuals recorded as bounded in R-29/R-35.
- **Source:** 002-C083/C084, live C003/C004/C022/C023, runtime evidence R-29/R-35. **Status:** proven objects/geometry/anchor-invariants/aggregation; exact score formula, dynamic grade thresholds and selection filter bounded but not proven.

## Acceptance scenarios
1. Given frozen bars for captured zones, when Order Block renders, then 27/27 geometry/bounds/MID/TEXT/time/state match and 18/18 member invariants hold; combined zones union bounds additive touches match C083/C003.
2. Given bounded score/grade/selection residuals, when parity report runs, then deviations are declared and not hidden or claimed exact.

## Success criteria
- Proven geometry/state/invariants/aggregation fixture green; bounded score/grade/selection report explicit.

## Out of scope
- Other price-action tools.
- Inventing exact score formula/grade percentiles/selection filter from proxies.

## Assumptions, residuals and verification notes
- Exact score/grade/selection formulas bounded (R-29/R-35); clone implements documented bounded candidate and reports deviations, never parity-proven.
- Zone type20, MID type2, TEXT type101 anchor8 Tahoma8; names `FM_OB_MT5_<i>_ZONE/MID/TEXT`; styles/colors per captures.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.

- **Live 2026-12-16 renderer refinement:** zone colors BUY=1535503 / SELL=15277667, MID/TEXT color16777215, MID dashed style2, TEXT Tahoma8 anchor8 at t1+2/3*(t2-t1) and mid+0.25*(top-bottom); active time2=snapshot forming bar+1min, broken time2=first wick cross beyond zone; zone bounds/states/score/grade selection formula remain bounded residuals (no exact parity claim).
