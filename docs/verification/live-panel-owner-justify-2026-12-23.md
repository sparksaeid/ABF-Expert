# Live owner-justified panel content and readable labels - 2026-12-23

- **Status:** implemented and live-verified (owner request; Q-015 / ADR-0004; T-003-13; FR-001).
- **Scope:** clone-only expert panel layout justification and label readability; reference terminal/expert untouched.
- **Privacy:** only sanitized object names/coordinates/colors/counts are recorded; raw screenshots and UI dumps remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** justify the expert UI content on both sides for more symmetry and beauty, and make some buttons/text fully visible; the right side had indentations/gaps while the left buttons were aligned/justified.

## Layout rule (Q-015 / ADR-0004)

- Keep `PPUI_BG` `x=-1 y=8 width=312 height=785`, all 137 row names/order, y positions, heights, texts, tooltips, fonts, font sizes and colors unchanged; change only `x`/`width` on 98 rows.
- Content bounds `x=10..300` (width 290): 11 px margin on each side inside `PPUI_BG` (`-1..311`); every interactive row's rightmost button/edit/step ends at `x=300`; left controls stay at `x=10`.
- Section header buttons and separators span `x=10 width=290`. Header controls: `PPUI_BTN_ZM` x100 w24, `PPUI_BTN_ZP` x126 w24, `ABF_OBJ_BTN` x154 w66, `ABF_TOGGLE_BTN` x224 w76.
- Equal column grids: 4-column rows (`P.BUY/P.SELL/MARKET/SELL`, `25/50/75/100%`, `FVG/IFVG/BOS/CHOCH`) at x=10/84/158/232 w68 gap6; 2-column rows at x=10/157 w143 gap4; 3-column row x=10/108/206 w94 gap4; theme row x=10 w133 + `=` x145 w20 + x167 w133 gap2.
- Chart tools: main button w90 + four sub-buttons x=105/155/205/255 w45 gap5; TFStyle=0/2 alternate row five buttons x=10/69/128/187/246 w54 gap5; footer `KEYS/+ ALL/- ALL` 44 px each at x=160/208/256 ending 300.
- Tight text buttons widened: `HIDE PANEL` 66->76, `TRAIL STOP` 66->74, `PROFIT TRAIL` 68->78, `RISK GUARD` 66->75, `PROFIT LIMIT` 68->77, `AUTO CLOSE` 77->80; fields rebalanced on tight rows (`EDIT_TRAIL`, `EDIT_PTRAIL`, `EDIT_RISKPCT`, `EDIT_PLIMIT` 33->28; `EDIT_DD_DAILY`/`EDIT_DD_MAX` 37->42; other fields widened to the right edge).
- Historical fixtures `R-36` (139 rows), `R-37`, `R-31-tfstyle-row.tsv`, Appendix B/SRS remain untouched. Clone fixture `tests/fixtures/panel/R-40-owner-justified-clone-layout.tsv` and evidence `docs/verification/evidence/R-40-owner-justified-clone-layout.tsv` are identical 137-row derived files; they are owner-decision-derived, not reference-observed.

## Live verification after reload

- Clone reloaded from compiled `ABFExpert.ex5` (compile 0 errors / 0 warnings) on XAUUSD_l M5; reference untouched.
- **Geometry dump:** clone 690 objects / `PPUI` 129 (spread/sound absent); reference 694 / `PPUI` 134 with `PPUI_SPREAD` and `PPUI_BTN_SOUND` still present. `PPUI_BG` live (-1,8,312,785); all 30 interactive button/edit row groups end at x=300 (including header and footer rows); minimum interactive x=10; button/edit/rect geometry matches R-40. `OBJ_LABEL` x/y match; label xsize remains MT5 auto width (`PPUI_L_TFC` live 51 vs nominal 55, `DDH_TOTAL` dynamic 98 vs nominal 94).
- **Readability pixels (100% screenshot):** tight button horizontal text margins improved: `PROFIT LIMIT` L/R 2/2 -> 5/5, `PROFIT TRAIL` 2/2 -> 5/5, `RISK GUARD` 2/2 -> 6/6, `AUTO CLOSE` 6/5 -> 7/7, `TRAIL STOP` 3/3 -> 7/7, `HIDE PANEL` 4/3 -> 9/8; all other buttons remain >=5 px text margin. Screenshot review confirms both panel edges aligned with symmetric margins and all visible button texts complete (including `SCREENSHOT`, `SUPPLY/DEMAND`, `TV DARK/LIGHT THEME`, `+ ALL`, `- ALL`).
- **Interaction/top-layer regression check:** clicking EMA at its new button (chart-relative `x=10..100 y=520..542`; screenshot coordinates `x=203..293 y=604..626` with chart origin 193/84) toggled it on/off cleanly; baseline vs EMA-active screenshot differs only inside the active EMA button state rectangle (1760 px; 0 differing pixels elsewhere on the panel), chart area changes 17970 px (background tool lines remain behind panel); EMA off returns panel pixel-identical to baseline (0 px diff).
- **Final live state:** both charts XAUUSD_l M5 light theme, tools off; clone 690 objects / reference 694 (including 3 unrelated terminal autotrade-history objects on both charts); 0 positions / 0 orders; no dialogs; raw captures local-only.
- **Evidence:** R-40 fixture/evidence; this record; codebase-memory coverage check/source-read fallback (MQL5 parser limitation).

## Bounded notes

- Owner-directed clone-only layout polish (Q-015/ADR-0004); reference parity for justified geometry/text widths is intentionally not claimed and R-36 remains historical owner-derived baseline.
- Live verification covers default `InpTFStyle=1`; the alternate TFStyle=0/2 five-button row is updated in source and contract tests (x=10/69/128/187/246, w54) but was not live-toggled in this run. Zoom ladder/hide/show/section-collapse geometry is unchanged in y/height and protected by existing tests; zoom levels were not re-swept live. Label xsize is MT5 auto-managed; button/edit/container sizes are applied and verified.
