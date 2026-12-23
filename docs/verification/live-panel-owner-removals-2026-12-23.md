# Live panel owner removals and top-layer z-order - 2026-12-23

- **Status:** implemented and live-verified (owner directions Q-014 + top-layer request; T-003-11/T-003-12/T-020-06; FR-001/FR-060).
- **Scope:** copy of reference UI except owner-excluded `PPUI_SPREAD` ("42 pts") and robot sound button, removal of sound input/state/subsystem, and top-layer placement of all expert panel/overlay controls above chart/indicator drawings.
- **Privacy:** only sanitized object names/colors/counts are recorded; raw screenshots and UI dumps remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** remove the "42 pts" label from our expert and remove the robot sound on/off button because no sound is wanted; also bring the expert panel to the highest layer so indicator lines and similar chart objects cannot cover it.

## Owner exclusions (Q-014 / ADR-0003)

- Removed from clone layout: `PPUI_SPREAD` (label "42 pts") and `PPUI_BTN_SOUND` (robot sound toggle, both icon and text-fallback mode). All other panel coordinates/sizes/colors/tooltips/sections unchanged; clone layout count 137 rows derived from historical R-36 139 rows.
- Removed sound subsystem: `src/diag/Sound.mqh`, `InpSoundOnSessions` input, `g_rtSoundOn` state, sound button handler/sync/persistence; clone declares 87 inputs vs archived 88-input reference fixture; archived R-36/R-37/SRS/C018/C019 remain historical evidence.
- Historical R-36 evidence/fixture remains unchanged 139 rows; tests derive clone expectations as R-36 minus the two owner-removed rows.

## Top-layer z-order rule

- Panel/DDH/EMA-box/setup-control expert UI objects: `OBJPROP_ZORDER=100000`; panel edits `100001`; header `ABF_OBJ_BTN`/`ABF_TOGGLE_BTN` `100050`; clone `ABF_SHIFTMARK` raised to `100000` per owner top-layer request (live reference had 0). Reference live panel values are 100000/100001/100050 for the rest; headers/objects/DD retain foreground `back=0`.
- Indicator/tool chart drawings are background `OBJPROP_BACK=true` at zorder 0 (EMA lines/labels, FIB/POC/Trendlines/Structure/Key Levels/RSI/Ichimoku/FVG/News helpers), so they render behind candles and behind the foreground expert panel. Setup lines/zones/trade labels/TF lines already back=true; setup buttons/RR label and EMA box are high-zorder foreground controls.

## Live verification after reload

- Clone reloaded from compiled `ABFExpert.ex5` (compile 0 errors / 0 warnings) on XAUUSD_l M5; reference untouched.
- **Removals:** clone object dump has no `PPUI_SPREAD` and no `PPUI_BTN_SOUND`; `PPUI` object count dropped 131 -> 129 (exactly the two removals); `PPUI_BG` 312x785, footer `XAUUSD_l  |  Magic 990012`, `PPUI_BTN_KEYS`, chart-tool rows/DDH/sections intact. Reference still shows `PPUI_SPREAD` "42 pts" and `PPUI_BTN_SOUND` at its own live coordinates. Visual panel screenshot confirms empty header right and no sound button; TV DARK/TV LIGHT clicks still toggle chart theme dark/light; EMA group toggles cleanly.
- **Z-order live:** clone base panel/DD/header 138 objects (129 `PPUI_*` + 4 `ABF_*` + 5 `DDH_*`): 123 at zorder 100000, 13 edits at 100001, header OBJECTS/HIDE PANEL at 100050; `ABF_SHIFTMARK` and `DDH_SESS`/all DDH objects 100000; no panel/DD object remains at zorder 0/100. Reference dump for comparison keeps `ABF_SHIFTMARK` 0 and its 126+13+2 pattern unchanged (clone only raises it per owner request).
- **Panel-over-lines live:** with EMA group active, clone has 2202 objects total: 1505 EMA lines/labels at zorder 0 with `back=1` (background), and 7 EMA box controls at zorder 100000/`back=0` (foreground). With the pointer moved off the panel, baseline vs EMA-active screenshots differ only inside the active EMA button state rectangle (1800 px), with **0 differing pixels across the rest of the panel**; the chart area shows 74406 changed pixels (EMA lines active behind/outside the panel). Toggling EMA off returns to 690 objects and the panel is pixel-identical to baseline (0 px diff). Before the background/z-order fix, the same active-EMA test had EMA line color painting inside the panel crop (5224 diff pixels), which this change removes.
- **Final live state:** both charts XAUUSD_l M5, light theme, tools off, clone 690 objects / reference 694 including 3 unrelated terminal autotrade-history objects on both charts (clone `PPUI` 129 vs reference 134 incl. license/spread/sound), `0 positions / 0 orders`; no dialogs; raw captures local-only. Final snapshot shows reference still has `PPUI_SPREAD`/`PPUI_BTN_SOUND` and its zorder distribution untouched.
- **Evidence:** `R-36` historical fixture/evidence and `R-37` untouched; this record; codebase-memory coverage check found no recorded issue for cited paths with source-read fallback (MQL5 parser limitation).

## Bounded notes

- Owner requested clone-only omissions; reference parity for `PPUI_SPREAD`/`PPUI_BTN_SOUND`/sound input is intentionally not claimed. Historical 139-row R-36 fixture and 88-input SRS fixture remain archived baselines; clone tests verify the 137-row/87-input owner layout.
- Top-layer verification covers panel/DDH/EMA-box/setup controls and background tool drawings; all 21 chart-tool families were not individually re-swept after setting background order, but shared drawing helpers cover trend lines/text/rects/clouds and direct chart-object sites were updated.
