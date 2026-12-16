# Plan 019 — Screenshot journal and OBJECTS visibility

**Spec:** `specs/019-screenshot-and-objects/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Screenshot module subscribes to trade-entry/exit events and schedules delayed capture to journal folder with exact naming; ObjectVisibility module enumerates objects by exact prefix allowlist and toggles visibility across all chart windows/objects except excluded controls.

## Interfaces and contracts
- `ScreenshotJournal.OnEntry/OnExit(context)` sleeps/delays `InpShotDelayMs`, takes chart screenshot to `MQL5\\Files\\<InpShotFolder>` with exact filename and logs template.
- `ObjectVisibility.SetVisible(bool)` iterates exact prefix list and sets chart object visibility; ignores panel controls/DD/setup; `IsVisible` resets true on init.
- Trade events emit context: symbol, timeframe, side, WIN/LOSS, ticket; partial/100% exits all emit screenshot events.

## Files and modules
- `src/shots/ScreenshotJournal.mqh` — toggle/event capture/filename/log
- `src/objects/ObjectVisibility.mqh` — exact prefix visibility toggle/session reset
- `src/core/Log.mqh` — screenshot log template
- `tests/pure/test_tool_prefixes.py`, `test_screenshot_names.py` — prefix/filename unit tests
- `tests/fixtures/screenshots/` — sanitized manifest/log expectations

## Data and persistence notes
- Screenshots write only to `MQL5\Files\<InpShotFolder>` (default `ABF_Journal`); no other file I/O; OBJECTS state not persisted across terminal restart.

## Fixture tolerances
- Default FR-TST-001 tolerances; filename/log/tooltip/prefix list exact; screenshot pixels existential (file created) not pixel-diffed; timestamps follow capture moments within delay.

## Risks and mitigations
- Screenshot triggered on toggle → test toggle-only produces no file (C129).
- Wrong file name/order/side/outcome segment → pure naming tests for ENTRY/EXIT/BUY/SELL/WIN/LOSS/ticket.
- Hidden panel/DD/setup objects or stale prefixes → prefix allowlist unit test + C098–C100/C130; no ABFKA.

## Test strategy
- `python -m unittest tests.pure.test_tool_prefixes tests.pure.test_screenshot_names`
- Fixture/manifests C098–C100/C129/C145/C152/C153/C165/R-04/R-15.

## Decisions and open items
- OBJECTS visibility intentionally not persisted (resets visible per R-05/C098).
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
