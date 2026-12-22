# Live panel parity fix verification - 2026-12-22

- Status: **implementer live verification recorded; task T-003-09; patch release 1.0.1 closure prepared after fresh independent patch audit PASS on `9e2ab94` (`docs/verification/independent-verification-2026-12-22-patch.md`)**.
- Post-record note (2026-12-22): the independent patch audit returned PASS / QUALIFIED FOR PATCH RELEASE CLOSURE with non-blocking minor findings M-1..M-4; M-1..M-3 were remediated (PanelFrame 299 lines, parsed-array zoom/mode checks, R-37/live record precision) and M-4 metadata synced in the 1.0.1 closure PR. This record remains the implementer live observation note; it does not self-certify release.
- Scope: owner-reported live visual/behavioral differences between the licensed reference panel and clone: missing glyphs shown as `?`, active button flat/pressed appearance and colors, section collapse/expand geometry and arrows, shift-marker glyph/position/tooltip, and panel enlarge zoom.
- Live setup: both open MT5 charts on `XAUUSD_l,H1` in the same terminal; reference panel left untouched; clone `ABFExpert.ex5` compiled locally (`0 errors, 0 warnings`) and re-attached via Navigator after the final source edit.
- Privacy: no account number, balance, initial-balance value, ticket, license text/countdown, credentials, raw log or machine path is recorded. Raw captures and screenshots remain local and uncommitted. Sanitized observation table: `docs/verification/evidence/R-37-panel-live-glyphs-states.tsv`.
- Safety: UI-only clicks on clone and reference panel headers/buttons; no SET, CANCEL order, trade, close or modify action was clicked. MT5 API showed `0 positions / 0 orders` before and after the final check; no dialogs/alerts remained.

## Live observations and clone results

| Area | Reference live observation | Clone final live result |
|---|---|---|
| Glyphs | `ABF_SHIFTMARK` U+25BC `▼`; expanded section labels U+25BC `▼`; collapsed section label U+25B6 `▶`; KEYS U+2328 `⌨`; SOUND U+1F50A `🔊`; setup lock buttons U+1F513 `🔓` | Unicode metadata dump reads the same codepoints on clone after re-attach; no ASCII `?` remains for these objects |
| Shift marker | 1704 px chart width with `CHART_SHIFT_SIZE` 20.23 gives x 1359; tooltip `Chart shift: drag MetaTrader's handle just above this triangle`; size 16x18, Arial 12 | Clone computed x 1359, y 10, size 16x18, same tooltip; recalculated on chart-change events |
| Active button style | Active toggles/modes use `OBJPROP_STATE=1` with active colors; inactive use state 0; LOT, SOUND, APARTIAL, TLINES, NEWS, TF0/TF1 observed active | Clone LOT/SOUND active state 1 green/black; SOUND clicked off/on -> state 0 gray/off then state 1 green/on |
| Mode buttons | P.BUY active green/black state 1; P.SELL active red/white state 1; MARKET active orange/white state 1; inactive gray state 0; DIR BUY green/black state 0 and SELL red/white state 0 | Clone P.BUY/P.SELL/MARKET each active with the matching colors/state 1 and other modes gray state 0; DIR toggled BUY/SELL with state 0; all restored inactive/SELL |
| OBJECTS / HIDE | OBJECTS visible gray state 0, hidden green/black state 1; HIDE PANEL green/black state 1; SHOW PANEL green/black state 1 while hidden | Clone OBJECTS clicked hidden green/state 1 then visible gray/state 0; HIDE PANEL removed all `PPUI_*` panel objects and retained the four `ABF_*` header controls (OBJECTS/SHIFTMARK/TELEGRAM_TAG/TOGGLE); the recreated `SHOW PANEL` control stayed green/state 1 and showing restored the panel with active states preserved |
| Section collapse | Reference scale-110 shifts `[148,97,96,266]` (sum 607); all-collapsed BG 312x193; collapsed arrow U+25B6; CHART TOOLS includes TV DARK/LIGHT and the FREE row button at y=738 (all removed in the reference all-collapsed dump) | Clone segment 0 and 3 collapse/expand verified live at zoom 120; CHART TOOLS collapse removed TLINES, TV DARK/LIGHT and FREE, and `+ ALL` restored them; all-collapsed at baseline BG 312x178, headers y 49/77/104/132, footer y 159, all four arrows U+25B6; `+ ALL` restored BG 312x785 and U+25BC |
| Enlarge zoom | Reference `+` steps 110 -> 120 (341x872) -> 130 (369x945) -> 140 (398x1018), restore with `-` | Clone `+` steps baseline 312x785 -> 341x856 -> 369x927 -> 398x999 (R-36 license-row transform); further `+` at cap is a no-op; three `-` clicks restored 312x785; zoom persisted in account-scoped `panelzoom` only |
| Lock buttons | Setup lock buttons show U+1F513 glyph; P.BUY shows RR lock and MARKET shows RR and price lock | Clone P.BUY rendered `PP_RRLOCK` U+1F513; MARKET rendered `PP_RRLOCK`/`PP_PFLOCK` U+1F513; setup closed afterwards with no leftover `PP_*` setup objects |

## Graph evidence (Codebase Memory)

- Project `abf-expert` confirmed in `list_projects`; `index_status` ready at generation `2026-12-22T07:21:49Z` with 3659 nodes / 8115 edges (`generation_matches=true`, recording complete).
- `check_index_coverage` on the changed MQL5 paths (`PanelLayout.mqh`, `PanelControls.mqh`, `PanelSections.mqh`, `PanelFrame.mqh`, `RuntimePanelSync.mqh`, `RuntimePointer.mqh`, `RuntimeSetupUi.mqh`, `RuntimePanel.mqh`) returned `no_recorded_issue` with `freshness=not_tracked` / `read_source_and_reindex`; MQL5 symbols remain a documented parser limitation, so all changed source/tests were read directly (FR-PRC-006 fallback). Parse-partial non-MQL5 `.specify/scripts/powershell/common.ps1` lines 421/425 remains recorded; `docs/`, `tools/` and `scripts/` are excluded by design.

## Automated and cleanup state

- MetaEditor compile: `0 errors, 0 warnings`.
- Pure tests: 167 passed; process tests: 23 passed; fixture parity: 14 pairs / 0 diffs; source policy: 92 MQL5 files clean; traceability/state/constitution/redaction-tree gates checked.
- Final clone state: light theme, zoom 0 (BG 312x785), all sections expanded, LOT/SOUND/HIDE PANEL active, OBJECTS visible, DIR SELL, P.BUY/P.SELL/MARKET inactive, no setup/tool leftovers, account flat `0 positions / 0 orders`.
- Reference chart was left at its current user state (no reference clicks in this pass); earlier diagnostic captures of reference scale/section/button states remain local-only.

## Residuals / limits

- Reference `.ex5` remains unsupported by REA; no decompilation is claimed.
- Clone keeps the owner D-03 post-license layout (license row omitted), so clone enlarged BG heights are 16-19 px shorter than licensed reference heights while widths match the observed 120/130/140 ladder.
- R-36 fixture/evidence is the static layout table derived from the reference capture and keeps that capture's active orange `PPUI_BTN_MARKET` row; runtime `RtSyncPanelButtons` overrides all three mode-button colors/states from the armed setup (live baseline has MARKET gray/state 0 when no setup is active). This override is verified live on clone and is not a fixture discrepancy.
- Zoom font/width rounding follows the existing R-17 transform extended to enlarge levels; exact per-glyph font metrics at enlarge levels are visual-equivalent, not claimed as reference-measured exact.
- Pixel-level visual review is supplemented by live object dumps (states, colors, coordinates, Unicode codepoints); raw screenshots are local-only.
