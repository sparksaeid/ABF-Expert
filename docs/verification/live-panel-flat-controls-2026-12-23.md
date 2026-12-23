# Live panel flat control borders - 2026-12-23

- **Status:** fixed and live-verified; owner-reported clone 3D vs reference flat controls resolved (T-003-10, FR-001).
- **Scope:** reference panel/chart controls vs clone `OBJ_BUTTON` / `OBJ_EDIT` / `OBJ_RECTANGLE_LABEL` border rendering and active EMA chip state.
- **Privacy:** only sanitized color/geometry observations are recorded; raw screenshots and logs remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** reference expert buttons look flat; clone expert buttons look three-dimensional.
- **Root cause and reference pixel evidence:**
  - Reference `OBJ_BUTTON` and `OBJ_EDIT` controls have a uniform flat border color RGB (60,64,76) = COLORREF `4997180` (#3C404C) on all four sides. Verified on gray P.BUY/P.SELL, red DIR/100%, green CLOSE PROFIT, orange RISK FREE, blue SET, purple TV DARK, green active LOT/SOUND, gray section header PPUI_SECB_0, panel header ABF_OBJ_BTN, ABF_TOGGLE_BTN, inputs PPUI_EDIT_SL/SIZE/INITBAL, and EMA box chip ABFEMB_C0 in light and dark themes.
  - Reference `OBJ_RECTANGLE_LABEL` objects (`PPUI_BG`, panel header/separators, EMA box BG, `DDH_BOX`) also have the uniform flat border RGB (60,64,76); clone omitted `OBJPROP_BORDER_TYPE=BORDER_FLAT`, so MT5 rendered a raised 3D bevel (panel right/bottom RGB 200,200,200, left/top ~100,100,100; EMA/DDH box black border).
  - Clone omitted `OBJPROP_BORDER_COLOR` on buttons/edits and `OBJPROP_BORDER_TYPE=BORDER_FLAT` on rectangle labels, so MT5 rendered default 3D bevels: gray button border top/left RGB (85,88,98), bottom/right (25,28,38); green active top/left (76,234,143), bottom/right (16,174,83); `OBJ_EDIT` border black; EMA chip border black.
  - EMA box chips: reference active chip has `OBJPROP_STATE=1` (pressed interior RGB 26,184,93, bgcolor 7457838), clone had state 0 (interior RGB 46,204,113).
- **Fix:** set `OBJPROP_BORDER_COLOR = 4997180` for every `OBJ_BUTTON` and `OBJ_EDIT` creation path (`PanelControls.mqh`, `RuntimeSetupUi.mqh`, `ToolEngineEma.mqh`); set `OBJPROP_BORDER_TYPE = BORDER_FLAT` on every `OBJ_RECTANGLE_LABEL` path (`PanelControls.mqh`, `ToolEngineEma.mqh`, `DrawdownOverlay.mqh`); set active EMA chip `OBJPROP_STATE=1` in `RtToolDrawEmaBox`. Existing state/bg/font/text/tooltip behavior preserved.
- **Live verification after re-attach (2026-12-23):**
  - Panel BG right/bottom border RGB (60,64,76) matches reference; DDH_BOX border region 460 px (60,64,76) matches reference count/colors.
  - Clone gray button P.BUY top/left border RGB (60,64,76), active LOT/section header/buttons/edits uniform (60,64,76) matching reference samples; no 3D light/dark edge colors remain.
  - EMA box BG border flat (60,64,76); active chip ABFEMB_C0 `state=1`, bgcolor 7457838, interior RGB (26,184,93), border RGB (60,64,76) matching reference; toggled off cleanly.
  - Final live state: clone/reference charts tools off, 0 `ABFEMA*`/test objects; MT5 API reports flat `0 positions / 0 orders`; raw screenshots remain local-only.
- **Verification:** MetaEditor compile 0 errors / 0 warnings; pure/process tests and gates green (see PR CI).
