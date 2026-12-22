# Spec 018 — Themes and ForexFactory news overlay

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §10 (FR-053, FR-054), Appendix B.2; R-21/R-32/R-34/R-06/C123–C129/C047/C048
- **Requirements (2):** FR-053, FR-054
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements exact TV Dark/Light chart/object role palettes with cloud opacity blending, and the single allowlisted FF News fetch/filter/plot/failure-retry/cache behavior with no Alert on failure.

## Scope
- TV DARK/LIGHT 11 chart colors, all tool/text/panel role recolor pairs from R-21, cloud opacity blend against current background, terminal default = light set.
- FF News WebRequest to the single allowlisted URL, JSON field parsing, High-only default vs High+Medium filter, PP_NEWS_T/L objects, exact success/failure/cache logs, ~301s retry, no Alert, shared-cache reload behavior.

## Requirements
### **FR-053** Themes
TV DARK THEME / TV LIGHT THEME apply chart color sets instantly. Captured values (11 chartinfo properties including `color_stop_level`):

| Property | Dark | Light |
|---|---|---|
| background | 2234131 | 16777215 |
| foreground | 12498354 | 2234131 |
| chart_line | 12498354 | 8813432 |
| up | 10135078 | 8493320 |
| down | 5264367 | 4536050 |
| grid | 2957854 | 16446448 |
| volume | 7890010 | 13153450 |
| bid | 5264367 | 4536050 |
| ask | 10135078 | 8493320 |
| last | 16777215 | 2234131 |
| stop_level | 5264367 | 4536050 |

The terminal default theme equals the TV Light set (C108/C124/C125). Under R-21 all tool/text/panel families recolor with the theme; complete light/dark pairs are in `docs/verification/evidence/R-21-theme-palettes.tsv` (e.g. active timeframe `14440985?16742697`, `24535?37375`, `13107360?16466144`, `3309568?5490688`, `2954440?4462591`; `ABFSTR` bull `8493320?7457838`, bear `4536050?3951847`; `ABFZ` 16 role pairs; `PP_SESS` 3; `PP_RSIDIV`/FVG/IFVG/EMA/TL/FIB/POC/TFC/ICH; panel/DD roles; families constant across themes recorded e.g. `PP_NEWS` 15871). Cloud opacity blend exact: `round(alpha*input+(1-alpha)*background)` per channel (dark background2234131, light16777215), explicit line colors unblended.
- **Acceptance:** 11 chart color keys match dark/light; all tool/text palettes match R-21; cloud opacity blend exact against current background.
- **Source:** 002-C108/C123?C125, live theme captures C022/C023/C032?C035/C057, runtime evidence R-21. **Status:** proven.

### **FR-054** FF News
The toggle fetches `https://nfs.faireconomy.media/ff_calendar_thisweek.json` via WebRequest (URL must be in Tools > Options > Expert Advisors allowlist); consumed JSON fields title/country/date/impact/forecast/previous (live feed observed impact counts High21/Medium14/Low96). Plot objects: `PP_NEWS_T_<i>` texts + `PP_NEWS_L_<i>` vertical lines per unique event timestamp.
- **Filter:** `InpNewsIncludeMedium=false` (default) plots High only: live C047 =33 objects =21 T +12 L exactly matching High=21 JSON count; `InpNewsIncludeMedium=true` plots High+Medium: C048 =56 objects =35 T +21 L =21 High+14 Medium; Low96 always excluded.
- **Failure:** exact log line `ABF Expert: news WebRequest failed (error 4014). In MT5 go to Tools > Options > Expert Advisors, tick "Allow WebRequest for listed URL" and add: https://nfs.faireconomy.media`; retries every ?301 s (105 failure events, n=102 deltas min300.76s/max302.33s/mean301.47s, logs 2026-12-08/10/11). **No Alert line** was emitted near any failure (0 news/WebRequest Alert lines in all logs); earlier assumed Alert is contradicted.
- **Success/cache:** `ABF Expert: news loaded - <N> event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json` on fresh fetch (observed 21/23 events, C127 36 objects =23 T +13 L), or `ABF Expert: news loaded - <N> event(s) plotted (shared cache, <M> min old).` on reload; 5 fresh vs 11 shared-cache success logs. During a ~10-minute live NEWS-ON session after fresh fetch, no automatic fresh refetch at ~301s was observed; subsequent preset/toggle reloads reused shared cache (ages0?11min). Prior assumed success refetch timer is corrected to observed cache reuse.
- **Acceptance:** C126/C127 36 objects = 23T+13L; live C047 High-only 33 objects (21T+12L) and C048 High+Medium 56 objects (35T+21L); failure retry ~301s with no Alert; cache reload cache-age logs.
- **Live 2026-12-22 H1 layout rule:** event timestamps are ISO-8601 with timezone offset (`2026-12-23T08:30:00-05:00`) converted to UTC then server time (`TimeCurrent()-TimeGMT()`, reference `15:30` = 13:30 UTC + 2h); text is `<country> <title>` (raw JSON title including `\/` escapes); vertical lines style 1 color 15871; text font Segoe UI Semibold 8 anchor 6 color 15871; labels stack per unique event time at 6 px below `CHART_PRICE_MAX`, each next same-time label offset downward by `FfNewsTextWidthPx(text) = (13 * StringLen(text)) / 2 + 12` pixels converted with `(CHART_PRICE_MAX - CHART_PRICE_MIN) / CHART_HEIGHT_IN_PIXELS` (live H1 labels 6/96/296 px).
- **Source:** 002-C126?C128/C047/C048, journal-news/feed JSON, runtime evidence R-06/R-32/R-34 + `R-34-news-feed-cadence.tsv`. **Status:** proven fetch/retry/filter/cache/log behavior (no Alert, no observed success timer refetch).

## Acceptance scenarios
1. Given theme button, when applied, then chartinfo 11 values and all family role colors match R-21; cloud opacity blend matches exact per-channel rounding; default matches light.
2. Given NEWS ON/fetch failure, when fetch runs, then High-only 33 objects / High+Medium 56 objects match JSON counts; failure logs exact 4014 message and retries ~301s without Alert; cache reload logs cache age.

## Success criteria
- R-21/R-34 TSVs and C047/C048/C123–C129 fixtures pass; only single outbound URL exists (SEC-002).

## Out of scope
- Other news sources/filters or extra network calls (SEC-002 prohibits).
- Claiming automatic fresh refetch at 301s while NEWS ON (contradicted by observation).

## Assumptions, residuals and verification notes
- News success/failure behavior: fresh reload after toggle/preset uses shared cache when fresh; no automatic success timer refetch observed during ~10min live session; prior assumed timer corrected.
- Failure retry ~301s (min300.76/max302.33s, mean301.47s) with exact log line and zero Alert lines; Low96 always excluded.
- Default chart theme equals TV Light set (C108/C124/C125); palette roles constant families recorded in R-21.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
