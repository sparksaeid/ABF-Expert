# Live parity sweep - 2026-12-22 (black-box reference vs clone)

- Method: owner-authorized black-box comparison with the licensed reference expert and clone running side-by-side on two `XAUUSD_l,H1` charts in the same terminal. The reference expert is the primary oracle; pre-existing fixtures/evidence are only supporting references. Both panes are queried via local diagnostic object dumps/screenshots kept outside Git; only sanitized observations and fixes are recorded here.
- Safety/privacy: clone default magic `990012`; reference preset magic `990011` never traded/touched by clone; no account number, balance, initial-balance value, ticket, license text/countdown, credential, raw log or machine path recorded. Raw captures/screenshots remain local and uncommitted.

## Finding 1 - H1 sub-button labels and chart-aware timeframe mapping (T-009-05)

- Live reference (H1 chart, scale 110): all five multi-TF rows show `H4 / D1 / W1 / -` (TLH, EMAH, FIBH, POCH, TFC), not the Appendix B static `M5/M15/M30/H1`.
- Clicking reference `EMAH0` activates H4 (`ABFEMA_1_*`, active text H4, bg role color 24535); `EMAH1` activates D1 (`ABFEMA_2_*`, bg 13107360); `EMAH3` `-` changes neither state nor objects. Reference `TFC0..2` draw H4/D1/W1 as `ABFTFC_0..2`; `TFC3` `-` is a no-op.
- Clone before fix: labels `M5/M15/M30/H1`; H1 sub-slots mapped to M5/M15/M30/H1; `-` slot could activate and draw H1. Fixed by `ToolNaming` chart-TF-aware mapping/validity, `PanelApplySubButtonLabels`/`RtSyncSubButtonLabels`, and invalid-slot guards in `RuntimeTools`/`ToolEngineSlots`/`RtRefreshMultiToolSlots`.
- Clone live after fix (re-attached): all five rows show `H4/D1/W1/-`; `EMAH0` active H4 bg 24535 with `ABFEMA_1_*`; `EMAH1` active D1 bg 13107360 with `ABFEMA_2_*`; `EMAH3` and `TFC3` no-op; `TFC0` draws 90 objects as `ABFTFC_0_*`. Compile 0/0; targeted tests and gates green.
## Finding 2 - Higher-TF EMA window, labels and slot colors (T-010-06)

- Live reference H1 chart: main EMA group draws 300 H1 segments from the chart bar `InpEMABars` back, labels `20/60/100/200/400`, color 14440985. Sub-button `EMAH0` (H4) draws only 78 segments from Dec3 20:00 to Dec22 16:00 plus a flat live tail to current chart bar time 18:00, labels `H4 20`..`H4 400`, line/label color 24535; `EMAH1` (D1) labels `D1 20`.. color 13107360. Reference computes EMA values over long target-TF history, then clips drawn bars to the current-TF `InpEMABars` window.
- Clone before fix: drew 300 H4 segments back to Oct13 (1505 objects vs 395), labels lacked TF prefix (`20` vs `H4 20`), and color role mapped H4/D1/W1 to slot0 color 14440985 because `RtTfRole` lacked H4/D1/W1 and ignored slot role.
- Fixed: `EmaValues`/`EmaWindowStartIndex`/`EmaNeedsLiveTail`/`EmaEndLabelText` helpers; `RtToolDrawEmaSlot` clips segments to target bars at/after current-TF `iTime(PERIOD_CURRENT, InpEMABars)`, appends flat live tail when last target bar is older than chart current bar, prefixes labels by target TF for slot>0, colors by slot role; Trendlines color/width role also indexed by slot.
- Clone live after fix: EMAH0 draws 395 ABFEMA objects (78 segments + 5 labels), labels `H4 20..400`, color 24535, segment range/time/prices match reference (last tail 16:00→18:00 flat); main H1 group 1505 objects (300×5+5, current snapshot reference 1494 had a capture race; labels/color match); compile 0/0; targeted tests/gates green.

## Finding 3 - Fibonacci/POC endpoints, FIB colors, labels and golden zone (T-010-07)

- Live reference H1 chart: POC line/label time2 = current chart bar open time + `InpFibExtendBars` (25) chart-TF bars (18:00 -> next day 19:00), not target-TF future offset; FIB lines/labels/zone use the same end time.
- Live reference FIBH0 H4: 16 objects; labels `H4 0.000`..`H4 1.000`; non-golden lines L0-L3/L6 use soft slot color (2521053 light), golden L4/L5 use slot role color (24535), legend 5871589, zone rectangle between 0.618 and 0.786 levels (3653.74504..3635.98408) filled with 13426679. Main FIBO H1 matches the same role formula with slot0 colors.
- Clone before fix: time2 future Jan8; labels lacked TF prefix; colors hardcoded slot0; L6 used role color; zone corner2 used 25x extension (1076.08) from an older capture; POC time2 future Jan8. Fixed: `ThemeBlendColor` + `ToolFibSoftColor/LegendColor/ZoneColor` (light 15/35/80%, dark 55/60/86%), role-based lines with golden-only L4/L5, TF-prefixed higher labels, normal 0.618–0.786 zone, current chart bar +25 chart-TF extension time for FIB/POC.
- Clone live after fix: FIBH0 H4 fields match reference exactly (times/prices/colors/text/zone, time2 `2026.12.23 19:00` = current chart bar 18:00 + 25 chart-TF bars); FIBO H1 matches live; POCH0 H4 time2/label/price matches reference. Compile 0/0; targeted tests/gates green.

## Finding 4 - Higher-TF trendline row labels and cleanup (T-010-08)

- Live reference TLH0 (H4) produced `ABFTL_H4_R` (time1/time2/price1/price2/color24535/width2/style0/tooltip exact) plus `ABFTL_ROW_0` label text `H4 res  x3`, Segoe UI Semibold 9, color 24535, anchor2, xdistance806/ydistance8; clone matched ray fields but omitted row label due slot0-only guard.
- Fixed: row labels draw for every active trendline slot when `InpTLShowTouches=true`; turning any trendline slot off deletes `ABFTL_ROW_*` labels. Clone live after fix matched reference ray + row label exactly; toggling off left zero `ABFTL_*` objects. Compile 0/0; targeted tests/gates green.

## Finding 5 - H1 Key Levels names/highs/times/tooltips (T-016-03)

- Live reference H1 KEY LEVELS draws 8 objects: lines `ABFKL_L_0..3` + labels `ABFKL_T_0..3` for highs only (PDH, Lon H, NY H, Asia H); line t1 is exact M15 bar time of each high (prev-day PDH/London/NY, current-day Asia); line/label t2 = current chart bar + 20 chart-TF bars (`2026.12.23 14:00` at capture); line tooltips `Previous day high  <price>` etc with two spaces; labels PDH/Lon H/NY H/Asia H, Segoe UI 8, anchor4, tooltip newline, colors 31671/8222311 and styles 1/2. No low lines on this build.
- Clone before fix: names `ABFKL_PERIOD_H1_L0..4/T0..4`, 5 lines+5 labels including lows, t1 30 days back, t2 +2 days, no tooltips, Arial9 labels order PDH/NYH/LonH/LonL/AsiaL.
- Fixed: H1 counts 4/4 and live label/order/colors; `KeyLevelsLineName/TextName` `ABFKL_L_i/T_i`; M15 session high/time helper; t2 current chart bar +20 chart-TF bars; tooltip/label font/anchor/tooltip fix.
- Clone live after fix: all 8 objects field-identical to reference (names, times, prices, t2, tooltips, labels, fonts, styles/colors). Compile 0/0; targeted tests/gates green.

## Finding 7 - EMA higher-TF window count, warmup history and main precision (T-010-09)

- Live reference H1 chart EMA (seeded custom EMA from oldest loaded close, alpha=2/(period+1)):
  - Main slot0 draws 300 transitions (301 points including current forming H1 bar) and matches historical prices with 1910 loaded H1 bars (`301 + 1609`); built-in full-history `iMA`/clone 2801-bar seeding differed by up to 0.05 on EMA400 and 1e-5 on EMA200.
  - Higher slots draw last `ceil(InpEMABars*PeriodSeconds(chartTF)/PeriodSeconds(targetTF)) + 3` target bars: H4 78, D1 16 (Dec1..Dec22), W1 5 (Nov22..Dec20); clone before fix clipped by chartStart giving H4 78 (coincidence), D1 13 (Dec4..), W1 3 (Dec6..).
  - History warmup is `sourceBars + 1609`: H4 1687, D1 1625, W1 1614, main H1 1910; with this count all historical H4/D1/W1/main prices matched reference exactly to 5 decimals.
- Fixed: `EmaHigherWindowBars` (ceil scaled bars +3), `EmaHistoryBars` (sourceBars+1609), slot-aware source window/startIndex in `RtToolDrawEmaSlot`, keeping slot0 `iTime(PERIOD_CURRENT, InpEMABars)` anchor, higher-slot labels/colors and live tail.
- Clone live after fix: EMAH0/1/2 counts 402/92/37 objects exact (78/16/5 segments per line + labels/box), names/times/historical prices exact; only current forming target bar EMA/last-segment live tick and label price differed by tick timing between sequential captures. Main EMA 300 segments/period; all historical prices exact; reference capture transiently missed 9-10 line3 objects (clone retains full 300). Compile 0/0; targeted tests/gates green.

## Finding 8 - Trendline touch window, validity threshold and tie-break (T-010-10)

- Live reference H1/H4/D1/W1 trendlines after T-010-08 exposed 3 mismatches:
  - H1 main R: same anchor line (`2026.12.17 20:00 -> 2026.12.21 03:00`) but reference x3, clone x4; clone counted an extra pivot 202 bars back.
  - W1 S: clone selected `2024.04.28 2277.08 -> 2026.11.22 3426.54` x6; reference selected `2024.12.15 2583.73 -> 2026.11.22 3426.54` x4.
  - W1 row labels reflected those counts; H4/D1/W1 R matched.
- Live rule fit on all five active lines (H1 R, H4 R, D1 R, W1 R, W1 S): touch window 198 closed bars (excludes pivots aged 198+), wick overshoot validity `<= 1 * tolerance` (rejects W1 Apr28 max wick 52.09 > 34.19), tie-break after max touches and latest anchor2 by higher anchor1 price (selects H1 Dec17 over Dec18, W1 R Jan25 over Mar1, W1 S Dec15 over Nov10).
- Fixed: `TOOL_TL_TOUCH_WINDOW = 198`, `ToolTrendlineTouchCount` window, `RtTrendlinePairValid` limit, `ToolTrendlineBetter` anchor1-price tie-break. Live clone after fix: TLINES 2/2, TLH0 2/2, TLH1 2/2, TLH2 4/4 objects field-identical to reference (anchors, prices, touch counts x3/x3/x3/x3/x4, tooltips, row labels). Compile 0/0; targeted tests/gates green.

## Finding 9 - FF News timezone, prefix, styling and label stacking (T-018-05)

- Live reference H1 FF NEWS (6 objects = 4 High texts + 2 unique-time vlines) vs clone: reference times `15:30`/`03:05` = ISO `08:30-05:00`/`20:05-05:00` converted to server UTC+2; titles prefixed with `country` (`CAD GDP m\/m`, `USD Core PCE...`); vlines style1; texts Segoe UI Semibold 8 anchor6; same-time event labels stacked at pixel offsets 6, 96, 296 below chart price max. Clone used raw ISO clock times, no country prefix, Arial10 anchor0, solid vlines, and all texts at CHART_PRICE_MAX.
- Derived from live + old C047/C048 reference captures: stack pixel offset resets to 6 per unique timestamp and increments by `(13 * StringLen(text)) / 2 + 12` (e.g. len12→90, len29→200, len19→135, len34→233); price = `CHART_PRICE_MAX - yPx*(CHART_PRICE_MAX-CHART_PRICE_MIN)/CHART_HEIGHT_IN_PIXELS`.
- Fixed: ISO offset + `TimeCurrent()-TimeGMT()` conversion, country+title text, line style1, text font/size/anchor, pixel-based price stacking; shared fetch/filter/cache/retry behavior unchanged.
- Clone live after fix: 6/6 object names and all non-price fields identical to reference (times, texts, styles, fonts, anchors); price pixel offsets match exactly for both charts' own autoscale ranges (6/96/296 px; numeric prices differ only because reference/clone chart autoscale ranges differ). Compile 0/0; targeted tests/gates green.

## Finding 10 - Supply/Demand higher-slot filtering and right-edge time (T-014-03)

- Live reference H1 SUPPLY/DEMAND draws 45 objects = 15 zones ×3 (H1 3, H4 4, D1 6, W1 2); no M1..M30 zones on an H1 chart. Clone drew all 8 TF slots (81 objects), putting lower-TF zones first and leaving higher-TF indices offset. Reference zone/label right edge `time2 = 2026.12.24 11:00` = current H1 chart bar `2026.12.22 19:00` + 40 * 3600s; clone used `+40*60` (40 minutes).
- Fixed: skip TF slots whose `PeriodSeconds(tf) < PeriodSeconds(PERIOD_CURRENT)`; `t2 = iTime(PERIOD_CURRENT,0) + 40 * PeriodSeconds(PERIOD_CURRENT)`.
- Clone live after fix: 45/45 ABFZ objects field-identical to reference (names/order, geometry, time1/time2, styles, colors, fonts, labels, tooltips). Compile 0/0; targeted tests/gates green.

## Finding 11 - FVG/IFVG chart-TF scanning and time extensions (T-011-05, partial)

- Live reference H1 FVG/IFVG clearly operate on H1 bars (time1 H1 timestamps), with FVG `time2 = current chart bar +20 H1 periods`, IFVG `time2 = current bar +40 H1 periods` and label at `time2 -36 H1 periods`; clone was hardcoded to PERIOD_M1 and `20*60`/`40*60`/`36*60` seconds, yielding M1 zones on the H1 chart.
- Fixed: FVG/IFVG load PERIOD_CURRENT; FvgDetectAt/IfvgDetect time2 use `PeriodSeconds(PERIOD_CURRENT)`; IFVG engine t2/labelTime use 40/36 current-TF periods; removed M1-tuned `snapshot - c > 260` pattern-age filter that excluded reference H1 IFVG zones.
- Clone live after fix: FVG reference 5 zones (ids 50/52/56/61/166) are a subset of clone zones with matching names/time1/time2/bounds/state/tooltip template; remaining differences are D/C/S component scores/grade-derived colors and label totals, DASH nearest distance, and 8 extra clone zones from the bounded display filter. DASH xsize differs due text width (`? 136.26 away` vs shorter). IFVG clone zone `2026.12.18 04:00` matches reference geometry/tooltip/retests/label/time2; reference Dec10 H1 zones remain filtered by proxy score/wick/preTouch heuristics. These residual internals remain bounded, not parity-claimed. Compile 0/0; targeted tests/gates green.
- Follow-up live H1 residual analysis: reference FVG displayed 5 zones (ids 50/52/56/61/166) while clone displayed 13 on the same bars (8 extra clone zones all passing clone width>=0.40/mid-body>=0.50 proxy; reference set is a subset, but no safe proxy threshold separates the extra wide/odd zones without losing reference zones). Reference IFVG displayed 3 zones (Dec18 04:00, Dec10 17:00, Dec10 03:00) vs clone 1; the two missing reference zones are excluded by clone proxy `preTouch>20` and `wickInvalid` heuristics, but removing those filters admits 4 extra active H1 candidates (Dec22/Dec21/Dec15/Dec14), and threshold/geometry tweaks would drop earlier live R-28 M1 reference zones (clone proxy total min 42, width/ATR min 0.176). No overfit change made; selection/filter remains bounded.

## Checked exact - BOS/CHoCH and RSI divergence (2026-12-22)

- Live H1 BOS: 22/22 ABFSTR objects field-identical (lines, labels, styles/colors/tooltips). CHOCH: 4/4 field-identical. RSI 3-PUSH DIV: both reference and clone produced 0 objects in current market snapshot (no active triplet); toggle and cleanup clean.

## Finding 12 - Order Block residual (checked, not fixed)

- Live H1 ORDER BLOCK: both sides draw 18 objects = 6 zones × (zone/mid/text), geometry conventions match (zone type20, MID type2 style2, TEXT type101 anchor8 Tahoma8, active end current chart bar time). Reference and clone selected different 6 zones; reference text scores are large raw values (`BUY | B | 56888 | TOUCHED x2`, `SELL | C | 44872 | TOUCHED x1`, etc.) while clone uses bounded score proxies (`BUY | C | 17 | BROKEN`). This is the previously declared OB score/grade/selection bounded residual (FR-046/R-29/R-35); not parity-claimed. Source scan confirms OB already uses PERIOD_CURRENT and active time extension; no chart-TF/time-base bug found.

## Final live state (2026-12-22)

- Fresh final capture: both reference and clone charts have 0 chart-tool objects (tools off), panels intact, clone magic `990012`, reference untouched; MT5 API reports 0 positions / 0 orders. Raw captures/dialogs remain local-only and uncommitted.

## Finding 6 - Ichimoku cloud bar-index displacement (T-017-04)

- Live reference H1 default ICHIMOKU draws 652 objects (150 T + 150 K + 176 CA + 176 CB); cloud `ta`/`tb` timestamps are displaced by 26 **bars** on the loaded bar timeline (daily breaks and weekend gaps preserved), extrapolating future display bars from the last bar by chart-TF seconds. Clone before fix added 26 calendar hours, producing impossible weekend timestamps, 96 differing cloud names and shifted prices/colors/times on matching names.
- Fixed: `RtIchimokuShiftedTime` (bars[index+kijun].time, future append from last bar); cloud A/B and CB crossing split use bar-index timestamps and actual segment duration; object names use shifted tb; T/K unchanged.
- Clone live after fix: 652/652 ICHIMOKU objects field-identical to fresh reference dump (names, times, prices, colors, tooltips, geometry). Compile 0/0; targeted tests/gates green.

## Checked with no code change - Sessions bands (2026-12-22)

- Live reference vs clone SESSIONS on H1: both 39 objects `PP_SESS_-3..9_0..2` with identical names/times(open-close)/colors/styles/tooltip/type/anchor. Only price1/price2 differed by 240.24 = 0.24*1001, matching Bid movement between sequential captures (ref bid 3596.11, clone bid 3596.35); formula/sentinel geometry already parity.

## Checked with no code change - Candle Timer and panel/DDH offsets (2026-12-22)

- Live reference `DDH_CTIMER` was 1 px above the static R-36 owner-layout fixture (reference `1456,799` vs clone `1456,800`), matching the live reference DDH overlay block also being 1 px above fixture (`DDH_BOX 1442,818` vs fixture/clone `1442,819`). The R-36 owner post-license layout table/fixture is authoritative for clone D-03 geometry, so clone was left on fixture coordinates; text/time update behavior matched. Reference panel/license-row omission and zorder differences remain owner/legacy design differences, not changed.

## Finding 13 - H1 Key Levels refined after London close (T-016-04)

- Rechecking live reference H1 KEY LEVELS at server 20:57/21:00 (after London session close) showed 5 lines + 5 labels sorted by price descending: `PDH`, `NY H`, `Asia H`, `Lon H`, `Lon L` with t1 exact M15 extreme times, t2 `2026.12.23 06:00` at chart bar `21:00`, line tooltips `Previous day high  <price>` / `Last New York session high  <price>` / `Last Asia session high  <price>` / `Last London session high  <price>` / `Last London session low  <price>`, PDH solid 31671 and others dashed 8222311. Earlier 18:40 capture showed 4 entries (`PDH`, `Lon H`, `NY H`, `Asia H`) before London closed. The prior 1.0.3 rule used fixed 4 highs and fixed t2 = +20 chart-TF bars.
- Derived black-box rule: PDH previous day high + last completed NY/Asia/London session highs + London low only when below current bid, sorted by price descending; t2 = current chart bar + `floor(CHART_WIDTH_IN_BARS * CHART_SHIFT_SIZE / 100) - 1` chart-TF bars. Verified across four reference chart geometries: (105 bars,20.34%)->+20, (29,35.86%)->+9, (105,34.73%)->+35, (105,19.38%)->+19 (the last is clone geometry).
- Fixed in clone: `KeyLevelsCollectH1`, `KeyLevelsLastCompletedDay`, `KeyLevelsSessionExtremeTime`, `KeyLevelsRightEdgeTime`, sorted descending entries with label-dependent style/color; H4/D1 path unchanged. Bounded note: cross-day/high-side hidden-level edge cases not captured; H4/D1 live not re-exercised.
- Clone live after fix: KEY LEVELS produced 10 objects `ABFKL_L_0..4`/`T_0..4` with labels/text/prices/times/tooltips/fonts/anchors/styles/colors matching the reference snapshots (PDH 3689.88, NY H 3647.64, Asia H 3627.68, Lon H 3621.55, Lon L 3567.77; tooltips two-space price format); clone t2 matched the right-edge formula for its own geometry (105 bars, 19.38% -> +19 chart-TF bars, `2026.12.23 16:00` at bar `21:00`) while reference t2 matched at its own geometry (e.g. 105/34.73 -> +35). Compile 0/0; targeted tests/gates green.

## Checked exact - Themes, section collapse and panel state (2026-12-22)

- Theme buttons: clicking `TV DARK THEME` on clone and reference changed both charts to background 2234131 foreground 12498354 line 12498354 up 10135078 down 5264367 grid 2957854 volume 7890010 bid 5264367 ask 10135078 last 16777215; common panel objects matched all non-geometry fields apart from intentional D-03 license row/R-36 y-offset, account-specific INITBAL/DDH values, and the `ABF_SHIFTMARK` tooltip probe (current reference returned empty tooltip while R-37 recorded the live reference tooltip text; clone retains the R-37/owner fixture tooltip and this transient is bounded); `TV LIGHT THEME` restored both to background 16777215.
- Section collapse: `PPUI_SEC_0` collapse on both sides changed header glyph U+25BC -> U+25B6 and removed the same 27 objects (`PPUI_BTN_CANCELP`, `PPUI_BTN_DIR`, `PPUI_BTN_LOT`, `PPUI_BTN_MARKET`, `PPUI_BTN_PBUY`, `PPUI_BTN_PCT`, `PPUI_BTN_PSELL`, `PPUI_BTN_SCALP`, `PPUI_BTN_SET`, `PPUI_BTN_USD`, `PPUI_EDIT_QR`, `PPUI_EDIT_SIZE`, `PPUI_EDIT_SL`, `PPUI_EDIT_TP`, `PPUI_L2A`, `PPUI_L2B`, `PPUI_L3`, `PPUI_L_QR`, `PPUI_SEP1`, `PPUI_STP_*` 8); expand restored both counts (clone 689 / reference 691 with license row).
- OBJECTS probe: clone with Key Levels on toggled `ABFKL` `timeframes` 2097151 -> 0 -> 2097151 and button state 0 -> 1 -> 0; same clone result for POC (`ABFPOC_*` 2097151 -> 0 -> 2097151). Reference `ABF_OBJ_BTN` state toggled 0 -> 1 -> 0 on both Key Levels and POC probes, but tool-object `timeframes` stayed 2097151 in the hidden snapshot (only z-order seq changed) and the second click cleared Key Levels/POC (tool button off). Recorded as a bounded reference live-probe residual; clone behavior follows prior documented OBJECTS visibility (`timeframes=0`), no code change, both sides tools off final.
- Hotkeys: KEYS button toggle matched on both sides (state 0<->1, bg 4471351<->7457838, tooltip OFF/ON text, U+2328 glyph in meta hex); with KEYS ON and active chart focus, D toggled `PPUI_BTN_DIR` SELL<->BUY (bg 7457838/3951847), P toggled `PPUI_BTN_PTRAIL` state 0<->1/bg 7457838, Q toggled `PPUI_BTN_SCALP` state 0<->1/bg 7457838; all restored to baseline SELL/OFF/OFF on both sides; KEYS off afterward and MT5 flat 0 positions / 0 orders.
- Final live cleanup after these checks: clone and reference charts have 0 chart-tool objects (tools off), 689/691 total objects incl. intentional D-03 license-row removal, MT5 API 0 positions / 0 orders; raw captures local-only.
