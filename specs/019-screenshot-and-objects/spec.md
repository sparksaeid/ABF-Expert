# Spec 019 — Screenshot journal and OBJECTS visibility

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `a90ca609c2af6baf401bc50bab66dae367b298b9d9a5f0e0d1b1df6acac7377d`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §10 (FR-055, FR-056), Appendix B.2; R-01/R-04/R-15/C098–C100/C129/C145/C152/C153/C165
- **Requirements (2):** FR-055, FR-056
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the SCREENSHOT toggle journal (entry/partial/full exit screenshots with exact filenames/log) and global OBJECTS visibility over the exact 17 tool prefixes with session-only reset.

## Scope
- SCREENSHOT toggle alone produces no screenshot; ENTRY/partial/full EXIT saves PNG in `MQL5\Files\<InpShotFolder>` after `InpShotDelayMs` with exact filename `<Symbol>_<TF>_<YYYYMMDD_HHMMSS>_<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>.png` and log line.
- OBJECTS toggles visibility of all tool-prefix objects at once (17 exact prefixes), excludes panel/DD/setup controls, persists visibility only for session (resets visible on restart), button state/color toggles.

## Requirements
### **FR-055** SCREENSHOT journal
Default off in C001; ON in Phase D. When ON, save a screenshot at every trade ENTRY and EXIT into `MQL5\Files\<InpShotFolder>` (default `ABF_Journal`) after `InpShotDelayMs` (1200). Toggling itself produces no screenshot/log (C129: four long clicks, no file). Original filenames follow:
`<Symbol>_<TF>_<YYYYMMDD_HHMMSS>_<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>.png`
and the log line is `ABF Expert screenshot saved: <ABF_Journal>\<file>.png`.
- **Observed:** original ENTRY/EXIT pairs at 07:35:02/07:35:19, 14:49:13/14:49:22 (50 % partial) and 14:50:48 (remaining 100 %), 16:19:22/16:23:16; C145/C152/C153/C165 copies confirm partial-close and full-exit screenshots.
- **Acceptance:** toggle alone creates no file; entry, partial exit and full exit create files with the observed naming/log line.
- **Source:** 001-C001 tooltip, 002-C129, C145/C152/C153/C165 manifests, runtime evidence R-01/R-04. **Status:** proven.

### **FR-056** OBJECTS
Toggles visibility of **all** chart-tool objects at once; the tooltip enumerates FVG, IFVG, BOS, CHoCH, key levels, order blocks, supply/demand, sessions, session-close lines, news, … Button state/color toggles (C002/C003). Visibility is session-only: after the C098 terminal restart the button is inactive/visible with 691 tool objects present; C099 captures the manually hidden state and C100 restores visible.
- **Exact tool prefix list (proven, R-15):** `ABFTL`, `ABFEMA`, `ABFEMB`, `ABFFIB`, `ABFPOC`, `ABFTFC`, `FVGQS`, `ABFIFVG`, `ABFSTR`, `FM_OB`, `ABFZ`, `PP_RSIDIV`, `DDH_CTIMER`, `PP_SESS`, `ABFICH`, `PP_NEWS`, `ABFKL`. `ABFKL` is observed on H1 (C130; Key Levels draws no objects on M1); `ABFKA` does not occur in any redacted capture or in the live all-tools dump and is removed from the list. Panel controls (`ABF_OBJ_BTN`, `ABF_TOGGLE_BTN`, `ABF_SHIFTMARK`, `ABF_TELEGRAM_TAG`) and DD overlay objects (`DDH_BOX`, `DDH_GRIP`, `DDH_DAILY`, `DDH_TOTAL`) are never hidden; setup/trade controls are not tool-prefix objects.
- **Acceptance:** restart yields visible OBJECTS; hiding/restoring via button matches C098–C100; live all-tools dump (R-15) contains only the listed tool prefixes (no `UNKNOWN` tool objects, no `ABFKA`); M1 Key Levels draws none and H1 C130 draws `ABFKL`.
- **Source:** 001-C002/C003, 002-C098–C100, C130, tooltip, runtime evidence R-05/R-15. **Status:** proven.

## Acceptance scenarios
1. Given SCREENSHOT ON, when a trade ENTRY or EXIT occurs, then a delayed screenshot file is saved with exact name/path and log template; toggling itself creates no file.
2. Given OBJECTS button, when clicked/restarted, then all listed tool-prefix objects hide/show together; panel/DD/setup controls remain; restart initializes visible/inactive and C098–C100 sequence matches.

## Success criteria
- C129/C145/C152/C153/C165/C098–C100/C130/R-04/R-15 fixtures and manifest/log evidence match; no raw private screenshot committed.

## Out of scope
- General screenshot tool or extra file I/O; only MQL5\Files\<InpShotFolder> journal files observed.
- Hiding panel controls/DD overlay/setup controls via OBJECTS (never hidden).

## Assumptions, residuals and verification notes
- Filenames follow captured pattern with `<ENTRY|EXIT>_<BUY|SELL|WIN|LOSS>_<ticket>`; log line `ABF Expert screenshot saved: <ABF_Journal>\<file>.png` exact.
- OBJECTS prefix list exact (R-15): ABFTL, ABFEMA, ABFEMB, ABFFIB, ABFPOC, ABFTFC, FVGQS, ABFIFVG, ABFSTR, FM_OB, ABFZ, PP_RSIDIV, DDH_CTIMER, PP_SESS, ABFICH, PP_NEWS, ABFKL; no ABFKA.
- OBJECTS visibility resets visible on restart and is session-only (not persisted); button starts inactive/visible after restart C098.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
