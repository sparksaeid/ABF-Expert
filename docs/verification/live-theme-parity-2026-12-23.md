# Live TV theme parity - 2026-12-23

- **Status:** fixed and live-verified (owner-reported TV LIGHT/DARK selected-button state and applied theme mismatch; T-018-06, FR-053).
- **Scope:** reference vs clone `TV LIGHT THEME` / `TV DARK THEME` button borders/states/colors and applied chart display/colors.
- **Privacy:** only sanitized color/property observations are recorded; raw screenshots and UI dumps remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** the lit/selected state of the TV LIGHT MODE / TV DARK MODE buttons differs and the theme they apply differs; match the reference exactly.

## Reference live observations (2026-12-23)

- **Selected theme button:** the active theme button has white border `OBJPROP_BORDER_COLOR=16777215` (RGB 255,255,255); the other theme button keeps the flat border `4997180` (RGB 60,64,76). Default/startup light theme selects `PPUI_BTN_TVLIGHT`; clicking `PPUI_BTN_TVDARK` moves the white border to `PPUI_BTN_TVDARK`; clicking `PPUI_BTN_TVLIGHT` restores it. Both buttons keep `state=0`, `color=16777215`, `bgcolor=11544476` in both themes.
- **Chart colors (13):**

| Property | Light | Dark |
|---|---:|---:|
| background | 16777215 | 2234131 |
| foreground | 2234131 | 12498354 |
| chart_line | 8813432 | 12498354 |
| up | 8493320 | 10135078 |
| down | 4536050 | 5264367 |
| candle_bull | 8493320 | 10135078 |
| candle_bear | 4536050 | 5264367 |
| grid | 16446448 | 2957854 |
| volume | 13153450 | 7890010 |
| bid | 4536050 | 5264367 |
| ask | 8493320 | 10135078 |
| last | 2234131 | 16777215 |
| stop_level | 4536050 | 5264367 |

- **Chart display flags (same in both themes):** `show_grid=0`, `show_volumes=0` (`CHART_VOLUME_HIDE`), `show_bid_line=1`, `show_ask_line=1`, `show_last_line=0`, `show_period_sep=0`, `show_ohlc=0`, `show_trade_levels=1`, `show_date_scale=1`, `show_price_scale=1`, `show_one_click=0`, `mode=1`, `foreground=0`. Reference plot pixels show solid up/down candle bodies, no grid, no volume histogram, and no default black/white candle bodies.

## Clone before fix

- Both theme buttons kept `OBJPROP_BORDER_COLOR=4997180`; selected theme was not highlighted.
- `CHART_COLOR_CANDLE_BULL=0` and `CHART_COLOR_CANDLE_BEAR=16777215` (default black/white bodies) instead of theme up/down colors, so candles rendered hollow/black-white.
- `CHART_SHOW_GRID=1`, `CHART_SHOW_VOLUMES=1`, `CHART_SHOW_ASK_LINE=0`; clone chart showed grid lines, volume bars and no ask line. `CHART_SHOW_BID_LINE=1`.

## Fix

- `src/themes/Themes.mqh`: added `candle_bull`/`candle_bear` theme colors (equal `up`/`down`); `ThemeApplyChart` now sets `CHART_COLOR_CANDLE_BULL`/`CHART_COLOR_CANDLE_BEAR`, `CHART_SHOW_GRID=false`, `CHART_SHOW_VOLUMES=CHART_VOLUME_HIDE`, `CHART_SHOW_BID_LINE=true`, `CHART_SHOW_ASK_LINE=true`; chart property count updated to 13.
- `src/engine/RuntimePanelSync.mqh`: `RtSyncPanelButtons` sets the selected theme button border `16777215` and the other `4997180` from `g_rtDarkTheme`; existing state/color/bg/text behavior unchanged.
- Evidence: `docs/verification/evidence/R-21-theme-palettes.tsv` (candle rows), `R-37-panel-live-glyphs-states.tsv` (selected border), `R-38-theme-chart-display.tsv` (display flags).

## Live verification after reload

- Recompiled `ABFExpert.ex5` (0 errors / 0 warnings), deployed to terminal, reloaded clone on `XAUUSD_l`; reference chart was probed side-by-side without modifying its EA.
- **Chart properties:** all 24 compared keys (13 color properties + 11 display flags) match reference in both light and dark themes; diff empty.
- **Theme buttons:** initial clone light has TVLIGHT border `16777215` and TVDARK `4997180` matching reference; clicking TV DARK selects TVDARK border `16777215`/TVLIGHT `4997180` in both; clicking TV LIGHT restores TVLIGHT `16777215`; state/color/bg stay `0/16777215/11544476` on both sides. TV button-row screenshots are pixel-identical after aligning the known 16px D-03 license-row offset (light and dark, 0 differing pixels).
- **Plot pixels:** clone light/dark screenshots show solid candle colors `RGB(8,153,129)/(242,54,69)` and `RGB(38,166,154)/(239,83,80)` with 0 grid/volume color pixels and 0 default black/white candle pixels; reference shows the same family pattern.
- **Final live state:** both charts light theme, tools off, clone 689 objects / reference 691 (intentional D-03 license-row removal), 0 tool/test objects left, MT5 API `0 positions / 0 orders`; raw captures local-only.

## Bounded notes

- This follow-up verifies the chart display/theme result with tools off and the theme-button selected border; R-21 role-palette recoloring evidence remains the reference for active tool/text families. Theme state persistence across reload was not changed or claimed.
- Codebase Memory graph evidence: project `abf-expert`, generation `2026-12-23T07:45:12Z` (3859 nodes / 8709 edges); `check_index_coverage` over the cited spec/theme/test/evidence paths reported no recorded issue (MQL5/TSV paths not tracked by graph parser; direct source read fallback per FR-PRC-006).
