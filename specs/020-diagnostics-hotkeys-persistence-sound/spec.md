# Spec 020 — Diagnostics: hotkeys, state persistence, journal templates and sound

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §11, Appendix A/C, Appendix B.2; R-01/R-02/R-04/R-05/R-10/R-14/R-31/R-33/D-04
- **Requirements (4):** FR-057, FR-058, FR-059, FR-060
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Completes cross-cutting behavior: KEYS toggle/hotkey mapping/modifier/repeat semantics, terminal-global state persistence for all panel/tool/risk values, verbatim journal template registry, and owner-removed robot sound control/input/subsystem (no sound).

## Scope
- Hotkeys active only with KEYS ON; exact key map including plain keys; tested `InpHotkeyMod` matrix 0 disabled,1 Ctrl+Shift,2 Alt,>=3 unmodified-only; each WM_KEYDOWN activates including repeats; untested values unclaimed.
- State persistence keys `ABF_<symbol>_<account>_<state>` and `ABF_ACC_<account>_<magic>_initbal`; verbatim journal template registry for all verified events; robot sound button/input/state/subsystem removed from clone per owner Q-014 (no sound).

## Requirements
### **FR-057** Hotkeys
Active only when the KEYS toggle is on (default off, `InpKeysDefaultOn=false`). Mapping (from per-button tooltips): B=P.BUY, S=P.SELL, M=MARKET, D=DIR, E=SET, 1?4=25/50/75/100 %, R=RISK FREE, T=TRAIL STOP, P=PROFIT TRAIL, A=AUTO CLOSE, Q=SCALP DRAG, C=CANCEL, W=CLOSE PROFIT, L=CLOSE LOSS. Toggling KEYS changes its own background/state and tooltip (ON/OFF); other buttons' tooltips stay static saying OFF. KEYS OFF (gray) ignores plain keys; KEYS ON (green) processes tooltip keys (plain D toggles DIR SELL?BUY, plain P toggles PROFIT TRAIL, plain Q toggles SCALP; no order created).
- **Modifier matrix (`R-31`):** `InpHotkeyMod=0` disables hotkeys; `1` requires Ctrl+Shift; `2` requires Alt; tested values ?3 (`3,4,5,6,7,8,16,17,31`) behave identically to default3: unmodified key only, tested Shift/Ctrl/Alt/pair/triple combos ignored (Ctrl+D opens the terminal Data Window). Values outside tested set are not claimed. The assumption that `InpHotkeyMod=3` is reserved/unenforced is removed.
- **Tooltip fidelity (live 2026-12-21):** the reference `PPUI_BTN_KEYS` tooltip is the full shortcut-list text `Keyboard shortcuts: OFF (click to switch ON)\nShortcuts:\n  P.BUY  =  B...` (capture-truncated at 167 chars); ON uses the same list with `Keyboard shortcuts: ON (click to switch OFF)`. The clone preserves that reference text in both toggle states instead of replacing it with a short status string.
- **Auto-repeat:** synthetic WM_KEYDOWN repeats (repeat-count2/3/5 with previous-state bit, no keyup) toggled DIR on every repeat message; a single repeat-count10 message toggled once. No auto-repeat rejection is observed; repeat count is ignored and each KEYDOWN activates the hotkey.
- **Acceptance:** Hotkey mapping/tooltip values match; KEYS ON enables plain tooltip keys, OFF ignores; InpHotkeyMod 0/1/2/>=3 tested behavior; each WM_KEYDOWN activates including repeats.
- **Source:** 001-C001, C014/C015, preset, runtime evidence R-14/R-31 + `R-31-hotkeys-inputs.tsv`. **Status:** proven mapping/toggle/modifier/auto-repeat behavior for tested values.

### **FR-058** State persistence
Same contract as FR-006, extended to tool toggles: survive re-attach and restart via terminal globals keyed by `ABF_<symbol>_<account>_<state>`; no chart id (D-10 observed). Panel position/visibility, section states, tool states, sizing/risk values and the account initial balance are present in the reference global-state dump.
- **Acceptance:** global-state dump exposes the state suffixes; re-attach/restart restore the captured values; OBJECTS resets visible.
- **Source:** capture-log, 002-C098/C108, runtime evidence R-05. **Status:** proven.

### **FR-059** Experts journal messages
Journal messages are part of the contract. All templates below are now verified verbatim from runtime logs:
```text
ABF Expert: closed <n>% on 1 position(s).
ABF Expert: closed <n> position(s) in profit, <m> left open.
ABF Expert: closed <n> position(s) in loss, <m> left open.
ABF Expert: <n> position(s) set risk-free (SL moved to spread-safe breakeven).
ABF Expert: <n> position(s) skipped - too close to market/broker stop level, or not owned by this EA.
ABF Expert: <n> position(s) skipped (below broker's minimum volume step, or not owned by this EA).
ABF Expert auto close: <pct>% x <n> level(s) -> <vol> lots closed (ticket <ticket>)
ABF Expert auto close: stop of ticket <ticket> moved to <price> (break-even|1R|2R)
ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.
ABF Expert: <n> pending order(s) cancelled by the CANCEL button / its keyboard shortcut.
ABF Expert screenshot saved: <ABF_Journal>\<file>.png
```
- **Acceptance:** generated messages use these exact templates for the same events.
- **Source:** runtime evidence R-01/R-02/R-04/R-10; 002-C126/C127/C137/C140 journals. **Status:** proven.

### **FR-060** Sound (owner removal override, Q-014)
Archived reference behavior: `InpSoundOnSessions=true` and the sound button/tooltip exist (C018/C019 toggled only); audio assets are unrecoverable and D-04 waived emulation. Owner direction 2026-12-23 (Q-014/ADR-0003): the clone MUST NOT show a robot sound on/off button or `PPUI_SPREAD` label and MUST have no sound input, state, handler, persistence key or subsystem (remove `InpSoundOnSessions`, `PPUI_BTN_SOUND`, `g_rtSoundOn`/sound persistence, `src/diag/Sound.mqh`). Clone declares 87 inputs while archived SRS/reference fixture keeps 88.
- **Acceptance:** no sound button/input/module/emulation shipped; clone 87 inputs reference-clean; 137-row clone layout derives from historical R-36 minus `PPUI_SPREAD`/`PPUI_BTN_SOUND`; no release claim about audio.
- **Source:** preset, 001-C001, C018/C019, D-04, owner direction 2026-12-23/Q-014. **Status:** owner override applied (archived reference evidence retained).

## Acceptance scenarios
1. Given KEYS ON/OFF and modifier/input settings, when keys/repeats are sent, then exact tooltip actions toggle/act and untested modifier values remain unclaimed; KEYS OFF ignores plain keys.
2. Given re-attach/terminal restart, when EA initializes, then panel/tool/risk state restores from account-scoped terminal globals; OBJECTS visibility resets visible.
3. Given any listed event, when logged, then exact verbatim journal template appears; clone has no sound button/input/state/subsystem (Q-014) and emits no robot audio.

## Success criteria
- R-14/R-31 hotkey matrix, R-05 state dump evidence, exact templates and D-04 sound decision verified; no unproven modifier/auto-repeat claim outside tested set.

## Out of scope
- Producing robot sound assets/emulation (NG3/D-04).
- Claiming untested InpHotkeyMod values or non-enumerated hotkey repeats beyond R-31 evidence.

## Assumptions, residuals and verification notes
- Tested InpHotkeyMod values 0,1,2 and >=3 tested subset (3,4,5,6,7,8,16,17,31) behave as observed; outside tested set unclaimed.
- Sound removed from clone per owner Q-014 (button, `InpSoundOnSessions`, state/persistence and `src/diag/Sound.mqh`); archived reference C018/C019/D-04 evidence retained; no audio assets/emulation.
- MODIFY/state keying follows D-10; no chart id in keys; init balance key account+magic scoped.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
