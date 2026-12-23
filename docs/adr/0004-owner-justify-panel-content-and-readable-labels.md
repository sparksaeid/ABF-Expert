# ADR 0004 - Owner-justified clone panel content and readable button labels

- **Status:** accepted by owner direction 2026-12-23 (clone-only layout polish; not reference parity).
- **Owner request:** justify the expert UI content on both sides so it is more symmetrical and prettier, and ensure button texts are fully visible; the left side buttons are aligned/justified while the right side has indentations/gaps.
- **Decision:** keep `PPUI_BG` at `x=-1, y=8, width=312, height=785`, all 137 row names/order, y positions, heights, texts, tooltips, fonts, font sizes and colors. Change only `x`/`width` in the clone table so content spans `x=10..300` (width 290), giving equal 11 px margins inside `PPUI_BG` (`-1..311`):
  - every button/edit/container row ends at `x=300`; section header buttons and separators are `x=10, width=290`;
  - header controls right-justified to 300: `PPUI_BTN_ZM` x100 w24, `PPUI_BTN_ZP` x126 w24, `ABF_OBJ_BTN` x154 w66, `ABF_TOGGLE_BTN` x224 w76 (text padding);
  - 4-column rows (`P.BUY/P.SELL/MARKET/SELL`, `25/50/75/100%`, `FVG/IFVG/BOS/CHOCH`) use x=10/84/158/232, w68, gap 6;
  - 2-column rows use x=10/157, w143, gap 4; theme row uses x=10 w133, x=145 w20, x=167 w133, gap 2; the 3-column tool row uses x=10/108/206, w94, gap 4;
  - chart-tool rows use main button w90 and four sub-buttons x=105/155/205/255, w45, gap 5; the `InpTFStyle=0/2` alternate row uses five buttons x=10/69/128/187/246, w54, gap 5;
  - numeric rows align the rightmost `+` step at x283, w17 ending 300; tight text buttons are widened (`TRAIL STOP` w74, `PROFIT TRAIL` w78, `RISK GUARD` w75, `PROFIT LIMIT` w77, `AUTO CLOSE` w80, `HIDE PANEL` w76) with 28 px edit boxes where needed for balance; footer `KEYS/+ ALL/- ALL` are 44 px each at x160/208/256 ending 300.
- **Historical evidence:** `docs/verification/evidence/R-36-panel-post-license-layout.tsv` (139 rows), R-37, R-31 `tfstyle-row.tsv` and SRS Appendix B remain archived history and are not rewritten.
- **Clone fixture:** `tests/fixtures/panel/R-40-owner-justified-clone-layout.tsv` and its identical evidence copy `docs/verification/evidence/R-40-owner-justified-clone-layout.tsv` derive from R-36 minus Q-014 `PPUI_SPREAD`/`PPUI_BTN_SOUND` with only x/width changes (137 rows); it is owner-decision-derived, not reference-observed behavior.
- **Verification:** pure layout test asserts the R-40 fixture/evidence equality, exact MQL5 table match, symmetric bounds, every interactive row right edge 300, and minimum widths for the tighter text buttons; live reload dump/screenshot confirms justified rows and readable labels (recorded in `docs/verification/live-panel-owner-justify-2026-12-23.md`).
