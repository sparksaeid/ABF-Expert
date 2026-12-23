# Tasks 018 — Themes and ForexFactory news overlay

**Spec:** `specs/018-themes-and-news/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-018-01 - Implement TV Dark/Light chart properties and object role palettes
- **Status**: done 2026-12-16
- **Goal**: Apply exact 11 chartinfo color values and full R-21 light/dark role mappings for all tool/text/panel families, including cloud opacity blend.
- **Files**: `src/themes/Themes.mqh`, `tests/pure/test_theme_palettes.py`, `tests/fixtures/themes/`
- **Acceptance**: 11 values and all R-21 role pairs match; terminal default equals light set; cloud blend exact per channel against background.
- **Test**: `python -m unittest tests.pure.test_theme_palettes` + fixture diff R-21 TSV + C123–C125/C022/C023
- **Requirements**: FR-053
- **Depends**: none
- **Parallel**: no

### T-018-02 - Wire instant theme application across all rendered families
- **Status**: done 2026-12-16
- **Goal**: Apply palette instantly on button click to all active chart objects/panel/DD/tool families and persist/reapply state.
- **Files**: `src/themes/Themes.mqh`, `docs/verification/phase4.md`
- **Acceptance**: Existing objects recolor instantly without redraw glitches; captured dark/light pairs match; no stale role colors.
- **Test**: Fixture diff C123–C125 + live theme captures C022/C023/C032–C035/C057
- **Requirements**: FR-053
- **Depends**: T-018-01
- **Parallel**: no

### T-018-03 - Implement FF News fetch, JSON parse, filter and plotting
- **Status**: done 2026-12-16
- **Goal**: Fetch only allowlisted URL, parse fields/impact, plot High-only or High+Medium objects `PP_NEWS_T_<i>`/`PP_NEWS_L_<i>` with exact counts/log on fresh load.
- **Files**: `src/news/FfNews.mqh`, `src/core/Log.mqh`, `tests/pure/test_news_filter.py`, `tests/fixtures/news/`
- **Acceptance**: C126/C127 36 objects (23T+13L) match; C047 High-only 33 objects (21T+12L), C048 High+Medium 56 (35T+21L); Low96 excluded; fresh success log exact.
- **Test**: `python -m unittest tests.pure.test_news_filter` + fixture diff C047/C048/C126–C128
- **Requirements**: FR-054
- **Depends**: none
- **Parallel**: no

### T-018-04 - Implement news failure retry, no-Alert rule and shared-cache reload
- **Status**: done 2026-12-16
- **Goal**: On failure (e.g., 4014) log exact allowlist message, retry every ~301s without Alert; on reload use shared cache with exact cache-age log; no automatic success timer refetch.
- **Files**: `src/news/FfNews.mqh`, `src/core/State.mqh`, `src/core/Log.mqh`, `tests/pure/test_news_cache.py`, `docs/verification/phase4.md`
- **Acceptance**: Failure logs match R-34 with zero Alert lines and ~301s retry cadence; cache reload logs match fresh/cache-age cases; no observed success timer refetch invented.
- **Test**: `python -m unittest tests.pure.test_news_cache` + evidence R-06/R-32/R-34 TSV
- **Requirements**: FR-054
- **Depends**: T-018-03
- **Parallel**: no

### T-018-05 - Match live FF News timezone, prefix, styling and label stacking
- **Status**: done 2026-12-22
- **Goal**: Convert FF ISO timestamps with offsets to server time, prefix country to titles, set vline style1 and text Segoe UI Semibold 8 anchor6 color15871, and stack same-time labels at 6px + `(13*len)/2+12` px widths converted from chart price range/height.
- **Files**: `src/news/FfNews.mqh`, `tests/pure/test_news_filter.py`, `specs/018-themes-and-news/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live clone NEWS draws 6/6 objects matching reference names/times/texts/style/width/font/anchor and 6/96/296px label offsets; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_news_filter tests.pure.test_news_cache`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-054
- **Depends**: T-018-03
- **Parallel**: no

### T-018-06 - Match live theme candle fills and chart display flags
- **Status**: done 2026-12-23
- **Goal**: Match reference TV DARK/LIGHT theme result: set `CHART_COLOR_CANDLE_BULL`/`CHART_COLOR_CANDLE_BEAR` to theme up/down colors (solid candle bodies), hide grid/volume (`CHART_SHOW_GRID=false`, `CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`), show bid/ask lines (`CHART_SHOW_BID_LINE`/`CHART_SHOW_ASK_LINE=true`), mark the selected theme button `OBJPROP_BORDER_COLOR=16777215` and the other `4997180` (state0/bg11544476/color16777215 unchanged), and verify live.
- **Files**: `src/themes/Themes.mqh`, `src/engine/RuntimePanelSync.mqh`, `tests/pure/test_theme_palettes.py`, `specs/018-themes-and-news/{spec,plan,tasks}.md`, `docs/verification/evidence/R-21-theme-palettes.tsv`, `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`, `docs/verification/evidence/R-38-theme-chart-display.tsv`, `docs/verification/live-theme-parity-2026-12-23.md`
- **Acceptance**: Live clone/reference chart properties match for all 13 theme colors and display flags in light/dark; sanitized screenshot pixel counts show solid candle fills, no grid/volume, bid/ask lines; selected TV DARK/LIGHT border white vs unselected 4997180 including initial default light TVLIGHT; buttons state0/bg11544476/color16777215 both themes; final live state light tools off, 0 positions / 0 orders; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_theme_palettes`
- **Evidence**: `docs/verification/live-theme-parity-2026-12-23.md`
- **Requirements**: FR-053
- **Depends**: T-018-02
- **Parallel**: no
