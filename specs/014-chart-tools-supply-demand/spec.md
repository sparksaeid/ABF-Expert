# Spec 014 — Supply / Demand mother-candle zones

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.3 (FR-047), Appendix B.2; R-30/C087/C088/C001 tooltip
- **Requirements (1):** FR-047
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements mother-candle Supply/Demand zones across all eight TF slots with fixture-verified strong-mother gates, grade A/B, touch episodes, mitigation and exact 142/142 rendering evidence.

## Scope
- Mother/opposite/confirmation logic, strong-mother ATR/body/volume/range gates, grade A/B bounds/out tolerance, active mitigation, touch episodes and 8-TF slot rendering with labels/tooltips/colors/styles.
- Bounded lookback interval (2334, 2489] bars recorded as boundary.

## Requirements
### **FR-047** Supply / Demand
Per zone: `ABFZ_O_<i>` (mother-candle zone rectangle), `ABFZ_R_<i>` (rectangle), `ABFZ_T_<i>` (label, pattern `M1  DEMAND  B  x14`, tooltip `M1 DEMAND - mother candle zone - grade B (touched 14x)`) ? 17 each =51 objects (C087). Button tooltip: "Mother-candle zones on this timeframe and ALL higher ones: a strong candle, then an opposite-color candle fully inside it (grade A) or slightly out of it (grade B)?" (truncated in dump).
- **Fixture-verified rule (R-30; eight-TF fixture baseline):** all eight TF slots M1/M5/M15/M30/H1/H4/D1/W1 are implemented, and live rendering selects only slots with target TF >= current chart TF (H1 draws H1/H4/D1/W1; see live rule below); for bars i, mother=i, opposite=i+1, confirmation=i+2 (age lookback ?2400, observed cutoff in (2334,2489]) ? DEMAND mother bullish, opposite bearish, confirmation bullish closing above mother.close; SUPPLY mirror; bounds = mother high/low. Grade A iff opposite high?top and low?bottom; else grade B iff opposite body inside bounds, `out=max(0,opp.high-top,bottom-opp.low) ?0.25*(top-bottom)`, opposite body/range ?0.25. Strong-mother gates: mother body/range ?0.5; body ?0.7?ATR14; range ?1.0?ATR14; body ?1.3?avgbody20; opposite range ?mother range; mother tick_volume ?0.8?avgvol20; confirmation body ?0.45?ATR14 (ATR14/avgbody20/avgvol20 = simple SMA including mother). Active if no later bar closes below bottom (DEMAND)/above top (SUPPLY); touch episodes count contiguous overlapping bars j?i+3 with high?bottom and low?top, on bars before snapshot M1 bar (`time2?40min` historical fixture); live 1.0.3 time2=snapshot bar + 40*PeriodSeconds(PERIOD_CURRENT). Colors/styles/themes and labels match all142 instances; `R-30-supply-demand-zones.tsv` has all142 rows.
- **Acceptance:** 51 SD objects in C087; all 142 captured instances across 6 captures/TFs match bounds/grade/state/touch/geometry/colors; touch checks 90/90 M1..H1.
- **Live 2026-12-22 H1 rule:** SUPPLY/DEMAND renders only slots with target TF >= chart TF (H1 chart: H1/H4/D1/W1; no M1..M30 zones), preserving ascending age/ID order; zone/label right edge `time2 = iTime(PERIOD_CURRENT,0) + 40 * PeriodSeconds(PERIOD_CURRENT)` (H1 `19:00 -> Dec24 11:00`).
- **Source:** 002-C087/C088, 001-C001 tooltip, runtime evidence R-30 + `R-30-supply-demand-zones.tsv`. **Status:** proven with bounded lookback interval.

## Acceptance scenarios
1. Given frozen bars for captured TFs, when Supply/Demand renders, then all 142 instances across 6 captures/TFs match bounds/grade/state/touch/geometry/colors and 90/90 M1..H1 touch checks pass.
2. Given toggle-off/mitigation, when conditions change, then zones delete/stop as observed and prefix `ABFZ` cleanup returns baseline.

## Success criteria
- R-30 142/142 and 90/90 touch fixtures green; bounded lookback boundary documented.

## Out of scope
- Other price-action tools; unobserved symbols/TFs outside R-30 scope.
- Exact lookback constant claim beyond bounded interval.

## Assumptions, residuals and verification notes
- Lookback age cutoff is bounded in (2334, 2489] bars (observed cutoff); no exact single constant claimed beyond evidence.
- Active condition no later close beyond mother bounds; touch episodes contiguous overlapping bars j>=i+3 before snapshot bar; time2=snapshot+40min.
- Label pattern `M1  DEMAND  B  x14` etc., tooltip text and 8 TF slots exact per R-30.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.

- **Live 2026-12-16 boundary refinement:** snapshot compare (`CAP-20261216-001/003`) rejected candidates at opposite-range > mother-range, body outside bounds, or opposite body <0.08 mother range, and included a mother at range/ATR 0.921; runtime uses lookback 2450 bars, range>=0.9*ATR14, opposite-range<=mother-range, grade-B body-inside + body>=0.08*range, shared M1 snapshot time2. These constants are empirical fits over live samples (bounded residual).
- **Live 2026-12-17 capture004/005 refinement:** reference matched candidates at mother volume/avgvol 0.7778 while rejecting old 0.7363 -> volume gate 0.75; selected M15 zone age 2453 bars while excluded age>=2490 -> lookback bracket implemented as 2475; capture005 accepted mother body/avgbody 1.287 -> gate 1.25; Grade-B opposite body/range accepted at 0.179/0.237 while rejected at 0.158/0.130 -> opposite body/range>=0.17 gate; fresh zones render tooltip `(fresh)` instead of `(touched 0x)`. Python replay with these gates reproduces every M1..H1/D1/W1 reference zone in capture004 and capture005 with zero extras (29/29 each; H4 captured but not replayed separately); recapture pending.
- **Live 2026-12-17 R11/R12 refinement:** replay across M1/M5/M15/M30/H1 found one clone-only M1 DEMAND zone (mother 20:01) that passes every existing strong-mother/grade gate (confirmation/ATR 0.497) while reference shows it absent; reference-selected M1 minimum mother age is 21 bars, candidate age is 16, so runtime adds empirical minimum mother age 20 (`SdMinAgeBars`). R12B shows reference keeps a D1 zone with mother age 7 bars, so the minimum-age gate applies to the M1 slot only. Bracketed empirically (M1: 16 excluded, 21 kept; D1: 7 kept) and marked bounded rather than exact.
