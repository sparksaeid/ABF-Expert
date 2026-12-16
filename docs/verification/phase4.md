# Verification — Phase 4 themes, news, screenshot, OBJECTS (features 018–019)

- Date: 2026-12-16 · Tier: T3 · Source: `docs/source/SRS.md` v3.13

## Feature 018 — themes and FF News (T-018-01…04)

- Added `src/themes/Themes.mqh` (11 exact TV Dark/Light chart colors, chart property apply, representative active-timeframe/ABFSTR/PP_NEWS role colors, cloud blend per-channel rounded; R-21 TSV remains full palette fixture), `src/news/FfNews.mqh` (single allowlisted URL, PP_NEWS_T/L names, High/Medium/Low filter, object count helper, failure 4014 log exact/no-Alert rule, retry ~301s, fresh/cache logs, WebRequest only in FfNews.mqh).
- Added `test_theme_palettes.py`, `test_news_filter.py`, `test_news_cache.py`; total pure tests 130 pass; source policy allowlists base nfs.faireconomy.media UI/log literal alongside full URL; compile 0/0; 62 MQL5 files scanned clean.
- Evidence limit: contract/compile only; full R-21 role map across all families, live FF fetch/cache and C047/C048/C123–C129 captures remain pending runtime MT5/allowlist evidence.

## Feature 019 — SCREENSHOT journal and OBJECTS visibility (T-019-01…02)

- Added `src/shots/ScreenshotJournal.mqh` (InpShotFolder/InpShotDelayMs, timestamp/filename/log line exact, toggle creates no file, ChartScreenShot capture helper); extended `src/objects/ObjectVisibility.mqh` (default visible/session reset on restart, button name/color, exact 17-prefix toggling preserved).
- Added `test_screenshot_names.py`, `test_tool_prefixes.py`; compile 0/0; source policy 62 MQL5 files clean.
- Evidence limit: contract/compile only; actual PNG files C145/C152/C153/C165/R-04 and live OBJECTS C098–C100 toggles remain pending owner-authorized MT5/live evidence.

## Feature 020 — diagnostics hotkeys/persistence/sound (T-020-01…05)

- Added `src/diag/Hotkeys.mqh` (KEYS toggle/colors/tooltips, full 17-key mapping, tested `InpHotkeyMod` matrix 0/1/2/{3..8,16,17,31} unmodified-only, untested values unclaimed, every WM_KEYDOWN/repeat activates), `src/diag/Sound.mqh` (persisted sound toggle/default/tooltip/colors, zero audio emulation per D-04), extended `src/core/State.mqh` with 29 observed state suffix taxonomy; journal/alert template registry verified verbatim in `Log.mqh` + `ScreenshotJournal.mqh`.
- Added 5 pure test files (`test_hotkey_map/hotkey_modifiers/state_persistence/journal_templates/sound_state.py`); total pure tests now 137 pass; compile wrapper 0/0; source policy scans 64 MQL5 files clean.
- Evidence limit: contract/compile only; actual KEYS keypresses R-14/R-31, state global dump R-05, logs R-01/R-02/R-04/R-10 and sound toggles C018/C019 remain pending owner-present MT5 evidence.

## Not tested / limitations

- Runtime MT5 fixture parity, contact sheet, independent verification and live smoke remain pending until integration `src/ABFExpert.mq5` and MT5 runtime evidence execution (MT5/reference made available by owner).
- Q-005 history deviation and Q-006 R-25 evidence discrepancy remain open owner decisions.
