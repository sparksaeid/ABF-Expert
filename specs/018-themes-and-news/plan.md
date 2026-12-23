# Plan 018 — Themes and ForexFactory news overlay

**Spec:** `specs/018-themes-and-news/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Theme module owns two palette tables and applies them to chart properties + registered object-role mappings; news module owns allowlisted WebRequest, JSON parse/filter, plotting and shared-cache/retry state with exact logs.

## Interfaces and contracts
- `Themes.Apply(dark)` sets 13 chart color properties (including `color_stop_level` and candle bull/bear body fills) plus reference chart display flags (`CHART_SHOW_GRID=false`, `CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`, bid/ask lines true) and iterates role mapping for all object families; cloud opacity `round(alpha*input+(1-alpha)*background)` per channel. `RuntimePanelSync` marks the selected TV DARK/LIGHT button border white (`16777215`) and the other border `4997180` while keeping state/colors unchanged.
- `FfNews.Toggle(on)`/timer handles fetch GET to `https://nfs.faireconomy.media/ff_calendar_thisweek.json`, parses title/country/date/impact/forecast/previous, filters High (+Medium if input true), draws `PP_NEWS_T_<i>`/`PP_NEWS_L_<i>`.
- Failure path logs exact 4014 message, schedules retry ~301s with no Alert; success logs exact fresh/cache-age templates; cache stored in terminal globals/shared state.

## Files and modules
- `src/themes/Themes.mqh` — theme palettes/application/role mapping
- `src/news/FfNews.mqh` — WebRequest/parse/filter/plot/retry/cache
- `src/core/State.mqh` — shared news cache/state keys if persisted
- `src/core/Log.mqh` — exact news log templates
- `tests/pure/test_theme_palettes.py`, `tests/pure/test_news_filter.py` — pure palette/filter tests

## Data and persistence notes
- Cache key/path per observed implementation/state dump; no extra outbound URL; chart colors via MT5 chart properties.

## Fixture tolerances
- Default FR-TST-001 tolerances; exact 13 chart color values, reference chart display flags, family role pairs and blend results; exact news objects/log text; retry interval ~301s observed range recorded.

## Risks and mitigations
- Extra network call sneaks in → source policy guard + single URL constant; only WebRequest target.
- News failure emits Alert (contradicted) → test asserts zero Alert lines on failure path.
- Theme recolor misses object family → role table coverage test over all R-21 families; fixture diff live/dark/light.
- Retry timing drift → 1s timer checks elapsed >=301s; record measured cadence limitation.

## Test strategy
- `python -m unittest tests.pure.test_theme_palettes tests.pure.test_news_filter`
- Fixture diff R-21/R-34 TSVs + C123–C129/C047/C048; live network smoke only with owner authorization.

## Decisions and open items
- No Alert on news failure; no automatic success refetch claim; cache reused per R-32/R-34 observations.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
- Live 2026-12-22 News: ISO timezone-to-server conversion, country-prefixed text, dashed vlines, Segoe UI Semibold 8 anchor6, and 6px/char-width price stacking per unique time match reference.
- Live 2026-12-23 theme follow-up (T-018-06): reference candle bull/bear bodies equal chart up/down colors; grid and volume hidden; bid and ask lines shown. Added `CHART_COLOR_CANDLE_BULL/BEAR` and display flags to `ThemeApplyChart`; evidence R-21/R-38 + `live-theme-parity-2026-12-23.md`.
