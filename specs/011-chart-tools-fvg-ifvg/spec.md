# Spec 011 — FVG and IFVG chart tools

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.3 (FR-044), Appendix B.2; R-27/R-27b/R-28/C075–C078 + live captures
- **Requirements (1):** FR-044
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements M1 3-bar Fair Value Gap zones, quality score/grade/state/volume-delta components, DASH/labels, and IFVG inversion/retest objects, while explicitly preserving bounded unresolved D/C/S/filter/DASH internals.

## Scope
- FVG detection/bounds/state/fill/grade A-B/V formula/volume delta/object rendering/colors/label suffix/DASH formatting.
- IFVG inversion, invalidation, retest episodes, four objects per zone and exact labels/colors.
- Bounded residuals: exact D/C/S component formulas, residual display filter and DASH numeric price-dependent value are not parity-proven.

## Requirements
### **FR-044** FVG and IFVG
FVG: zones `FVGQS_MT5_R_<id>`, labels `FVGQS_MT5_S_<id>`, `FVGQS_MT5_DASH` (`? <xx.xx> away`); tooltip template `FVG Quality Score: {total}/100 ({grade})\nDisplacement: {D}/25\nVolume Delta: {V}/25\nContextual: {C}/25\nStructural: {S}/25\nState: {state}`. IFVG: `ABFIFVG_F_<i>` zone, `ABFIFVG_L_<i>` label (`IFVG BULL  |  retests <n>`), `ABFIFVG_M_<i>` 50% line, `ABFIFVG_O_<i>` outline (4 objects per zone).
- **FVG fixture-verified rules (R-27):** source M1 only; 3-bar gap a=i-2,b=i-1,c=i: bull `low[c]>high[a]` (top=low[c],bottom=high[a]), bear `high[c]<low[a]` (top=low[a],bottom=high[c]); time1=a time, time2=last bar+20min; R rectangle type20 width1 style0, S label type101 anchor1 price1=midpoint Arial9, light/dark colors per R-27, build6380 label `A 67`, build6410 two leading spaces `  A 58`; grade A iff `C>=12 AND S>=12` else B (capture004/005 live refinement; old R-27 41/41 fit S>=15); total=D+V+C+S verified; state fill after c (bull `(top-min(low_later))/(top-bottom)`, bear mirror): Fresh fill<=0, PartiallyFilled while current bid is inside zone, Tested after prior touch, fill>=1 removed (R-27 old 103/103 fill-cutoff fit also matched; R6/cap4/cap5 live evidence adds high-fill-away=Tested and low-fill-inside=PartiallyFilled; Q-008); V solved 41/41: R20=tick_volume[b]/mean(tick_volume of 20 bars ending at b inclusive), base 12/14/17/20 at R20 <1.0 / <1.5 / <2.0 / >=2.0, +5 iff vol[prev]<vol[a]<vol[b], V=min(25,base+bonus) (`R-27b-fvg-volume-delta.tsv`). **Bounded unresolved internals:** D values {12,13,14,15,16,17,19,22,25} strongest features gap/ATR14 r=.806, body/TR14 r=.772, efficiency*(gap+body)/ATR r=.869; C values 1..13 best EMA30-slope percentile/MACD/M5 CCI proxies RMSE~2; S values {0,4,8,10,12,15,17,18,20,25} capped25, M5 CCI r=.779; no exact D/C/S formula is claimed. Display suffix is 0-based index among last200 raw 3-bar gap candidates; all shown are unbroken and in-buffer (103/103), but 15 unbroken in-buffer candidates are excluded across captures and no exact residual filter was proven; `DASH` format/geometry exact, numeric value depends on snapshot price and is not derivable from bars.
- **IFVG fixture-verified rules (R-28, 28/28):** original M1 FVG opposite direction; inversion at first bar after pattern c whose close crosses far side (bear gap close>top -> bullish; bull gap close<bottom -> bearish), time1=inversion bar, bounds unchanged; invalidated by later close back beyond original side; retests = contiguous touch episodes on closed bars after inversion excluding snapshot forming bar (high>=lo && low<=hi), exact 28/28; F/O rectangles time2=last bar+40min, M 50% line type2 style2, L text `IFVG BULL  |  retests N` / `IFVG BEAR  |  retests N` anchor2/0 at time2-36min; exact tooltips/colors in R-28.
- **Acceptance:** FVG 14R+14S+DASH and IFVG 4 objects/zone match C075/C077; 41/41 detection/grade/state/V, 28/28 IFVG core; D/C/S/filter/DASH residuals bounded per R-27/R-28.
- **Source:** 002-C075-C078, live C003/C004/C007/C019/C020/C022/C023, runtime evidence R-27/R-27b/R-28. **Status:** proven source/detection/bounds/grade/V/state/IFVG; D/C/S component formulas, residual FVG display filter and DASH value bounded but not exact (not claimed parity-proven).

## Acceptance scenarios
1. Given M1 bars and frozen fixture R-27, when FVG renders, then 14R+14S+DASH objects match C075/C077; detection/bounds/grade/state/V components match 41/41, 103/103, 41/41 rows.
2. Given M1 bars and fixture R-28, when IFVG renders, then 28/28 zones/retests/4-object geometry/labels/colors match C077.
3. Given D/C/S or display-filter cases, when compared to reference, then bounded proxy behavior and deviations are reported, never claimed exact parity.

## Success criteria
- Fixture diff green for all proven parts; bounded residual report explicit in verification; no fabricated exact D/C/S formula.

## Out of scope
- Risk/entry logic; other chart tools.
- Claiming exact parity for bounded D/C/S, display residual filter or DASH snapshot value.

## Assumptions, residuals and verification notes
- Exact D/C/S component formulas are bounded/unresolved (R-27); clone may implement documented feasible proxies but status stays bounded, not parity-proven.
- Residual FVG display filter and `DASH` numeric value are bounded/not exact; format/geometry of DASH exact; numeric depends on snapshot price and bars cannot derive it alone.
- Build-dependent label prefix spacing (`A 67` vs two leading spaces) follows R-27 exactly; state uses Fresh fill<=0 / PartiallyFilled while current bid inside zone / Tested after prior touch / fill>=1 removed per live R6 evidence (old R-27 fill-cutoff model and Q-008 recorded); IFVG core exact 28/28.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.

- **Live 2026-12-16 runtime refinement:** FVG suffixes use last-200 raw M1 3-bar gap buffer indices; R/S colors, label midpoint/time2/anchor1 Arial9 two-leading-space score, shared tooltip template and exact V component wired in `ToolEngineFvg.mqh`/`FvgScore.mqh`; bounded D/C/S proxies and 0.10 gap display proxy remain declared residuals (not exact parity). IFVG scans the same last-200 gap buffer with inversion recency window 300 bars, sorted newest inversion first; core bounds/retests/time2 labels wired; unresolved quality display filter remains bounded residual.
- **Live 2026-12-17 capture004/005/R6 empirical filter fits (still bounded residuals, not claimed exact rules):** FVG reference sets matched exactly (16/16 cap004, 13/13 capture005, 16/16 R6) by width>=0.40 and middle-candle body/range>=0.50, but R10 displays an 11th 0.15-wide zone (`FVGQS_MT5_R_187`, Fresh) that the clone omits, so this width/body heuristic is confirmed non-universal and remains a declared bounded display-filter residual; R10 live-price states matched 10/10 common zones (Fresh/PartiallyFilled/Tested). DASH always present with xdistance=chart width-12 and text `? <xx.xx> away` when a displayed zone is above current price, else `None active` (snapshot-price dependent residual). Reference grade A labels include C=12,S=12 with A and C=12,S=10 with B -> rule now C>=12 and S>=12 (old 41/41 fit S>=15); D/C/S values remain bounded proxies. IFVG reference sets matched exactly on capture004 (5/5), capture005 (3/3), R6 (2/2) and R10 (3/3) by width>=0.30, original-candidate age<=260 bars, inversion recency 300 bars, pre-inversion touch bars<=20, retests<=5, no post-inversion wick beyond the far side on closed bars (display filter), bounded-proxy total>=41 with total==41 allowed only when retests==0, newest-first cap 8. R11 again contradicts universality of these heuristics: reference includes a 0.28-wide IFVG at 18:58 excluded by the 0.30 width threshold, while the clone includes an 18:29 zone absent from the reference; R12 FVG common-zone live states matched 12/12 (reference-only zones 167/168, clone-only 181) while IFVG object sets were 32/28, so display-filter residuals remain non-parity. These empirical display filters inherit the unresolved FVG filter residual and are not parity-proven formulas.
- **Owner disposition 2026-12-18 (Q-008):** owner selected the live location-aware FVG state model (Fresh fill<=0, PartiallyFilled while current bid is inside the zone, Tested after prior touch, removed at fill>=1) as authoritative for `1.0.0`; archived R-27 fill-cutoff behavior remains historical only and the SRS archive stays untouched.
