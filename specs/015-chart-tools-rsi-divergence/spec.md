# Spec 015 — RSI 3-push divergence tool

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.3 (FR-048), Appendix B.2; R-22/C085/C086/C106/C107/C025/C022/C003
- **Requirements (1):** FR-048
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements Wilder RSI(14), strict ±5-bar pivots and latest qualifying 3-push bull/bear divergence with base 3 objects and optional 5-object RSI sub-window.

## Scope
- Wilder RSI(14) on M1 closes, strict ±5-bar pivot highs/lows, consecutive higher-high/lower-RSI bear and lower-low/higher-RSI bull triplets, latest qualifying selection, base segments/label/colors/texts.
- `InpShowRSIWindow=true` adds five `RSI+3` labels and RSI segments; false draws only 3 chart objects; bounded recency/lookback window.

## Requirements
### **FR-048** RSI 3-Push Divergence
C106 draws `PP_RSIDIV_BULL_<thirdPivotEpoch>_L1/L2` type2 segments plus `_LBL` text `3-PUSH BULLISH DIV`; C085 draws nothing when no qualifying triplet exists. Bear equivalents `PP_RSIDIV_BEAR_*` draw `3-PUSH BEARISH DIV`.
- **Fixture-verified rule (R-22):** Wilder RSI(14) on M1 closes (C025 values match exactly; other periods fail); strict ?5-bar fractal pivots on closed bars; three consecutive pivot highs with strictly higher prices and strictly lower RSI values (bear) or pivot lows with strictly lower prices and strictly higher RSI (bull). Selected pattern is the latest qualifying triplet in the recent window (exact recency/lookback constant not uniquely pinned; C085 no qualifying triplet). Segments join consecutive pivot prices at exact RSI pivot points: style0 width2, color chart down `4536050` bear / chart up `8493320` bull (theme roles in R-21); label type101 at third pivot, bullet color matches, text exact. `InpShowRSIWindow=true` adds 5 objects: `_R0/_R1/_R2` labels at `RSI+3` (one-decimal RSI, Arial8, type101) and `_RL1/_RL2` segments joining exact RSI values (type2 style0 width2); default false draws only the 3 chart objects. `docs/verification/evidence/R-22-rsi-divergence.tsv` 34 rows all pass.
- **Acceptance:** C106 bullish anchors/objects; C025 bear + window objects; C003 bear; C085 no draw; sub-window appears only when input true.
- **Source:** 002-C085/C086, C106/C107, C025/C022/C003, preset, runtime evidence R-22. **Status:** proven (latest qualifying triplet observed; exact recency constant bounded/unresolved).

## Acceptance scenarios
1. Given frozen M1 bars, when RSI-divergence runs, then R-22 34 rows pass: RSI values exact, pivots/triplets/segments/labels/colors/geometry match C106/C025/C003/C085 no-draw case.
2. Given `InpShowRSIWindow=true`, when qualifying triplet exists, then five sub-window objects appear at exact RSI+3 positions; false omits them.

## Success criteria
- R-22 34-row fixture passes; bounded recency window documented without claiming exact constant.

## Out of scope
- Other chart tools/overlays.
- Claiming a unique recency/lookback constant where only bounded evidence exists.

## Assumptions, residuals and verification notes
- Latest qualifying triplet in recent window observed; exact recency/lookback constant bounded/unresolved per R-22; implementation window recorded as bounded.
- Wilder RSI(14) on M1 closes exact (C025 match); other periods fail; labels `3-PUSH BULLISH/BEARISH DIV`, style0 width2, chart up/down colors 8493320/4536050.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
- **Live 2026-12-17 capture004/005 refinement:** reference label price is offset from the pivot by 1.2% of the visible price range (early 574px-chart evidence read ~7px; R12 on a 900px chart gives exact 0.2028 = 0.012 * (3719.4 - 3702.5)), with label anchor1 and bear above / bull below; `RtRsiLabelPrice` now uses the exact 1.2% range offset (offscreen-safe without ChartTimePriceToXY). Label price remains chart-scale dependent by construction, so captures with different visible chart ranges differ in absolute label price (bounded visual offset). Capture001 drew two qualifying bullish patterns simultaneously (third-pivot ages 226/46 bars), capture004 drew age216, capture005 drew none while clone-only triplets had ages 333/459 -> runtime draws all qualifying triplets with third-pivot age<=300 bars (bounded recency bracket (227,333)).
- **Live 2026-12-17 R11 refinement:** clone drew a bullish triplet with third-pivot age 286 while reference drew none; together with capture001 shown ages 226/46 and capture005 excluded 333/459, the recency bracket narrows to (226, 286); runtime uses empirical 250 bars (bounded residual, not an exact constant).
- **Live 2026-12-17 R12 validation:** with the 250-bar recency window the reference bear triplet (pivots 19:38/20:15/20:26) matched clone L1/L2 exactly; label time/text/type/color matched and anchor1 + 1.2% visible-price-range offset replace the earlier 7px approximation (absolute label price still depends on each chart's visible price scale). In a later R12B capture at 21:23 reference kept only that older bear triplet while the clone also drew a newer bear triplet (pivots 20:53/20:59/21:15, age 7 bars); C022 shows a reference pattern at third-pivot age 16 and R12 at age 39, bracketing an empirical minimum third-pivot age in (7,16] implemented as 10 bars (`RsiMinAgeBars`). The exact lower-bound constant remains part of the bounded recency residual.
- **Scoped R12 fixture (2026-12-19):** `tests/fixtures/parity/015/rsi_segments_m1_live_r12.{expected,actual}.json` freezes the reference and clone `_L1/_L2` segment objects of the R12 bear triplet using `tools/parity/objects_to_fixture.py` with exact-name prefixes. It is exact 2/2 (shape/color/width/prices), proving segment rendering/selection for that triplet; the `_LBL` chart-scale price and recency/min-age edge remain bounded non-parity residuals.
