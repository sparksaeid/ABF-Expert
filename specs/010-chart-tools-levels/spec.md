# Spec 010 — Core chart tools: Trendlines, EMA, Fibonacci, POC and higher-TF candles

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.2, Appendix B, Appendix B.2; R-25/R-18/R-26/R-17/C025–C074/C109–C118
- **Requirements (5):** FR-039, FR-040, FR-041, FR-042, FR-043
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the five core level tools with their fixture-verified algorithms, slot naming, draw counts, colors and bounded residual limits.

## Scope
- Trendlines with strict ±3 pivots, ATR tolerance/touches/selection and row labels (bounded ATR intervals R-25).
- EMA group/sub-button segments/labels/box; Fibonacci seven levels/golden zone ±8-bar swing; POC exact volume-bin attribution; higher-TF candle triplets/count/gap/opacity.

## Requirements
### **FR-039** Trendlines (`PPUI_BTN_TLINES`, subs `PPUI_BTN_TLH0..3`)
One resistance ray `ABFTL_<TF>_R` and one support ray `ABFTL_<TF>_S` per enabled TF; trendline type 2 (ray), style 0, TF color/width; row labels `ABFTL_ROW_0/1` show `<TF> res  xN` / `<TF> sup  xN` (two spaces before `xN`, Segoe UI Semibold 9) iff `InpTLShowTouches=true` (C117/C118: labels omitted when false).
- **Fixture-verified baseline (R-25) with live 2026-12-22 five-line refinement (bounded; see bounded_residuals.json):** use the exported closed bars (drop last forming row); strict ?3-bar fractal pivots; both anchors are same-side pivots with age <140 closed bars (observed range 137?141), resistance descending/support ascending; evaluate the line linearly in **bar index** over **all** closed bars, extrapolated both sides. Validity: max wick overshoot after anchor1 ? `T = factor_tf ? ATR14_closed`; max close overshoot after anchor2 ?0. Touch count = same-side pivots in last **198** closed bars within `T`; chosen factors M1 .20, M5 .16, M15 .16, M30 .16, H1 .15. Select maximum touch count (?2), tie-break most recent anchor2 then **higher anchor1 price** (live 2026-12-22 H1/W1 ties: H1 R Dec17 p1 3719.08 vs Dec18 3712.34, W1 R Jan25 5595.42 vs Mar1 5419.10, W1 S Dec15 2583.73 vs Nov10 2536.77).
- **Acceptance:** Trendline rays and row labels match captures; 50/50 touch counts and anchors (C003 race explained); labels omitted when InpTLShowTouches=false C117.
- **Source:** 002-C025?C034, C117/C118, preset, runtime evidence R-25 + `R-25-trendlines-fit.tsv`. **Status:** proven with bounded ATR tolerance factors.

- **Live 2026-12-22 H1 rule:** higher-slot trendlines also emit the top row labels (`ABFTL_ROW_0/1`, text `H4 res  x3`, color slot role color, Segoe UI Semibold 9, anchor2) when `InpTLShowTouches=true`; toggling any trendline slot off removes row labels.

### **FR-040** EMA
The group button draws all five EMAs (`InpEMA1..5` = 20/60/100/200/400) on the current TF as per-bar segments `ABFEMA_0_<periodIdx 0..4>_<segIdx>` plus end labels `ABFEMA_0_<periodIdx>_T` (≈300 segments per period at `InpEMABars=300`; C035 has 1505 objects = 5×301) and a movable labels box `ABFEMB_BG`, `ABFEMB_GRIP`, `ABFEMB_C0..C4` (7 objects). A higher-TF sub-button draws **all five** EMAs of that TF (C037, M5: 320 objects = 5×63 segments + 5 `_T`; not EMA1 only). Changing `InpEMA1` 20→50 updates box and label names (C109). Colors are per-object from fixtures.
- **Live H1 rule (2026-12-22 black-box reference, refined 2026-12-22):** slot0 draws the last `InpEMABars` transitions on the current TF (300 segments from `iTime(PERIOD_CURRENT, InpEMABars)` to the current chart bar, label text period only, role color slot0); a higher-TF sub-button draws the last `N = ceil(InpEMABars * PeriodSeconds(chartTF) / PeriodSeconds(targetTF)) + 3` target-TF bars (`H1->H4 78`, `H1->D1 16`, `H1->W1 5`, `M1->M5 63`) including the forming target bar with a flat live tail to current chart bar time, labels prefixed `<TF> <period>` (`H4 20`, `D1 20`) and role colors indexed by slot (slot1=H4/Light 24535, slot2=D1/13107360, slot3=W1/3309568). The custom EMA is seeded at the oldest loaded close (`alpha=2/(period+1)`) over `sourceBars + 1609` bars (`H1 1910`, `H4 1687`, `D1 1625`, `W1 1614`), matching reference 5-decimal values; built-in full-history iMA differs. M1 fixture behavior remains compatible.
- **Source:** 002-C035?C044, C109/C110, preset; live reference side-by-side 2026-12-22. **Status:** proven H1/M1 live; other chart-TF windows bounded.
- **Acceptance:** Group C035 objects and M5 sub-button C037 all-five-period objects match; EMA1?50 updates labels; H1 higher-TF window/count, labels and colors match live reference.

### **FR-041** Fibonacci
Seven levels (0.000/0.236/0.382/0.500/0.618/0.786/1.000) on the last confirmed swing: `ABFFIB_<slot>_L0..L6`, texts `ABFFIB_<slot>_L<idx>T`, legend `ABFFIB_<slot>_LEG`, golden-zone rectangle `ABFFIB_<slot>_ZONE` between `InpFibGoldenFrom..To` (.618/.786) — 16 objects per slot (C045). Lines extend `InpFibExtendBars` bars past the swing end (C111: 25→100 verified).
- **Swing rule (proven by R-18 fixture fit):** use a strict fractal pivot with `InpFibSwing=8` bars on each side; choose the most recent confirmed high and low, which must be an opposite pair; direction is chronological (`low→high` or `high→low`); levels are interpolated from high at 0.000 to low at 1.000; the golden zone is the rectangle between the 0.618 and 0.786 levels. Across C045/M1, C047/M5, C049/M15, C051/M30 and C053/H1, both leg endpoints match the ±8-bar fractal pivots exactly. C111 (extend 25→100) changes line extension only.
- **Source:** 002-C045–C054, C111/C112, preset, runtime evidence R-18. **Status:** proven.
- **Acceptance:** 16 ABFFIB objects per slot; all seven levels/zone formulas; leg endpoints equal the last confirmed ±8-bar opposite fractal pair in all five timeframe fixtures; extend 25→100 changes line length only.

- **Live H1 rule (2026-12-22 black-box reference):** levels/labels/zone share `time2 = current chart bar + InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT)` (25 chart-TF bars, e.g. H1 18:00 -> next day 19:00; not target-TF future offset nor current-bar-only); slot colors are role-based (line levels 0.618/0.786=role color, other levels soft blend; legend 35% light/60% dark blend; zone rectangle spans 0.618?0.786 level prices filled with 80% light/86% dark blend); labels prefix `<TF> <ratio>` for higher slots (`H4 0.000`, `D1 0.618`). This live observation supersedes the earlier archived 25x zone-extension capture for clone behavior.

### **FR-042** POC
One horizontal POC line `ABFPOC_<slot>_L` + label `ABFPOC_<slot>_T` (text `POC` for current slot, `<TF> POC` for higher slots) per slot, slot0 = chart TF and slots1..4 = M5/M15/M30/H1.
- **Fixture-verified rule (R-26):** window = `InpPOCBars` bars (default100; C115 variation300) starting at object `time1` inclusive (live M1 snapshots can be one bar stale); `lo=min(low)`, `hi=max(high)`, `step=(hi-lo)/InpPOCBins` (default120); each bar's `tick_volume` is split equally among every integer bin from `floor((low-lo)/step)` to `floor((high-lo)/step)` inclusive (clamped `[0,B-1]`); POC price = `round(lo + (argmax_bin+0.5)*step, 2)`. Exact match 30/30 prices across fixture+live slots; other attribution methods fail. Geometry/colors: line type2 style0 width2 tooltip literal `\n`, time1=oldest window bar, time2=shared redraw/current timestamp; text type101 anchor4 Segoe UI 8; light colors slot0..4 `14440985,24535,13107360,3309568,2954440`, dark `16742697,37375,16466144,5490688,4462591`.
- **Live 2026-12-22:** line/label time2 equals current chart bar + `InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT)` (25 chart-TF bars, H1 18:00 -> next day 19:00), not a target-TF future offset nor current-bar-only; slot1 H4 output matches reference price/time2/text/colors.
- **Acceptance:** 30/30 POC prices and objects match `R-26-poc-objects.tsv`; 100?300 bars moves POC price.
- **Source:** 002-C055?C064, C115/C116, preset, runtime evidence R-26. **Status:** proven.

### **FR-043** Higher-TF candles
Sub-buttons `PPUI_BTN_TFC0..3` overlay the last `InpTFCandleCount` (30) candles of that TF as triplets `ABFTFC_<slot>_<i>_B/L/U` (body/lower/upper), spaced by `InpTFCandleGapPct`, fill strength `InpTFCandleOpacity`. C113: count 30→10 yields 30 objects. The label `PPUI_L_TFC` is **not** a button (clicking the group row is a no-op, C065/C066); there is no current-TF candles button.
- **Source:** 002-C065–C074, C113/C114, preset. **Status:** proven.
- **Acceptance:** ABFTFC triplets count 30→10 =30 objects; label click no-op; slot 0..3 mapping verified

## Acceptance scenarios
1. Given frozen bars for captured TFs, when each tool renders, then object counts/names/geometry/colors match cited fixtures and variation captures (C109–C118).
2. Given trendline fixture R-25, when fit runs, then 50/50 touch counts/anchors and 48/48 labels reproduce within documented ATR intervals; C003 race and tolerance bounds recorded.
3. Given POC/EMA/FIBO variations (bars/bins/count/extend/period), when inputs change, then object counts/prices move exactly as R-18/R-26 and C109–C116.

## Success criteria
- All five tools pass their fixture/evidence tests; bounded residuals documented as deviations, not exact parity upgrades.

## Out of scope
- Price-action tools (011–015) and overlays (016–017).
- Inventing exact trendline ATR factor beyond feasible intervals (R-25 bounded).

## Assumptions, residuals and verification notes
- Trendline ATR tolerance factors are bounded intervals (M1 .20, M5/M15/M30 .16, H1 .15 feasible ranges in R-25); no exact single factor claimed where intervals remain.
- EMA/FIB/POC slots 0..4 and ABFTFC slots 0..3 naming per FR-037; object names/colors from fixtures exact.
- POC uses equal split of bar tick_volume among covered integer bins and `round(lo+(argmax+0.5)*step,2)` exact (R-26).
- **Historical 2026-12-17 capture004/005/R6/R7 evidence (superseded):** those build6410 captures recorded `ABFFIB_<slot>_ZONE` price2 = leg-end + (leg-start - leg-end) * InpFibExtendBars (25x range); the owner selected that as 1.0.0 disposition (Q-007). Live black-box 2026-12-22 H1/H4 build6416 reference instead shows the normal 0.618-0.786 rectangle with filled blend color; clone 1.0.3 follows the live oracle, and the old 25x fixture expectation was updated to the 0.786 level (3715.56184) with provenance note; SRS archive stays untouched.
- **Live 2026-12-17/18 validation:** EMA 1512/1512, Fibonacci 16/16, POC 2/2 and TFC 90/90 matched exactly on live M1. R12 trendlines initially showed a support-line mismatch (reference 19:36→20:40 vs clone 18:45→20:57); trace inspection showed a capture-tick race before the new minute's first tick (reference saw stale lastClosed, clone saw the newly closed bar). The next-day S2 capture with a fresh closed bar matched both resistance and support lines exactly using the normal `<= lastClosed - wing` pivot loop (reference included an anchor at age==wing), so the strict-loop trial was reverted. R10 support-line touch/anchor differences remain inside the declared bounded R-25 tolerance-factor residual rather than a parity claim.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
- **Owner disposition 2026-12-18 (Q-007, historical for 1.0.0) and live 2026-12-22 override:** 1.0.0 followed build6410 25x zone; live build6416 H1/H4 reference observed 2026-12-22 draws 0.618-0.786 rectangle, so 1.0.3 follows live oracle and updates Q-007/state/fixture expectation; SRS archive stays untouched.
