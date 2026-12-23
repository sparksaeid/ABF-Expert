# Tasks 020 — Diagnostics: hotkeys, state persistence, journal templates and sound

**Spec:** `specs/020-diagnostics-hotkeys-persistence-sound/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-020-01 - Implement KEYS toggle and hotkey mapping
- **Status**: done 2026-12-16
- **Goal**: Activate hotkeys only when KEYS ON; map B,S,M,D,E,1..4,R,T,P,A,Q,C,W,L to exact tooltip actions and keep other tooltips static.
- **Files**: `src/diag/Hotkeys.mqh`, `src/panel/PanelControls.mqh`, `tests/pure/test_hotkey_map.py`
- **Acceptance**: KEYS ON/OFF background/state/tooltip match; each mapped key triggers same action as click; KEYS OFF ignores plain keys; no order created by pure toggles.
- **Test**: `python -m unittest tests.pure.test_hotkey_map` + evidence R-14/R-31/C014/C015
- **Requirements**: FR-057
- **Depends**: none
- **Parallel**: no

### T-020-02 - Implement tested InpHotkeyMod matrix and WM_KEYDOWN repeat behavior
- **Status**: done 2026-12-16
- **Goal**: Handle modifiers per tested table (0 disabled,1 Ctrl+Shift,2 Alt,>=3 tested values unmodified-only) and activate on every WM_KEYDOWN including repeats; ignore untested values as unclaimed.
- **Files**: `src/diag/Hotkeys.mqh`, `tests/pure/test_hotkey_modifiers.py`, `docs/open-questions.md`
- **Acceptance**: R-31 TSV tested combos match; Shift/Ctrl/Alt combos ignored per evidence; repeat-count messages each activate; untested values unclaimed in notes.
- **Test**: `python -m unittest tests.pure.test_hotkey_modifiers` + R-31 TSV/R-14 evidence
- **Requirements**: FR-057
- **Depends**: T-020-01
- **Parallel**: no

### T-020-03 - Implement terminal-global state persistence and restore for all controls
- **Status**: done 2026-12-16
- **Goal**: Implement D-10 key helpers and restore/persist all panel/tool/risk/account-balance values; verify OBJECTS resets visible on restart.
- **Files**: `src/core/State.mqh`, `tests/pure/test_state_persistence.py`, `docs/verification/phase4.md`
- **Acceptance**: Global key taxonomy matches R-05; re-attach/restart restores captured values; no chart id; OBJECTS visible after restart; init balance key exact.
- **Test**: `python -m unittest tests.pure.test_state_persistence` + evidence R-05/C098/C108
- **Requirements**: FR-058
- **Depends**: none
- **Parallel**: no

### T-020-04 - Implement verbatim journal/alert template registry
- **Status**: done 2026-12-16
- **Goal**: Centralize all verified templates from FR-015/016/017/022–033/054/055/059 and test exact strings/placeholders.
- **Files**: `src/core/Log.mqh`, `tests/pure/test_journal_templates.py`, `docs/verification/phase4.md`
- **Acceptance**: Every template matches SRS verbatim including spacing/periods; event calls select correct template; no duplicate divergent strings.
- **Test**: `python -m unittest tests.pure.test_journal_templates` + evidence R-01/R-02/R-04/R-10
- **Requirements**: FR-059
- **Depends**: none
- **Parallel**: no

### T-020-05 - Implement sound toggle/state with no robot audio emulation
- **Status**: done 2026-12-16 (superseded by owner removal T-020-06, 2026-12-23)
- **Goal**: Keep sound button/state/tooltip and InpSoundOnSessions behavior; ship no sound emulation or assets per owner D-04; verify no trigger audit claim.
- **Files**: `src/diag/Sound.mqh`, `src/core/State.mqh`, `tests/pure/test_sound_state.py`
- **Acceptance**: Sound toggle state persists and tooltip/color match; no audio emulation/assets shipped; D-04 waiver noted in verification.
- **Test**: `python -m unittest tests.pure.test_sound_state` + evidence C018/C019/preset/D-04
- **Requirements**: FR-060
- **Depends**: none
- **Parallel**: no

### T-020-06 - Remove robot sound button, input and subsystem per owner Q-014
- **Status**: done 2026-12-23
- **Goal**: Owner does not want robot sound; remove `PPUI_BTN_SOUND`, `InpSoundOnSessions`, `g_rtSoundOn`/sound state persistence/handler/sync and `src/diag/Sound.mqh` from clone with no audio; update tests to assert removal while archived reference evidence remains historical.
- **Files**: `src/diag/Sound.mqh` (removed), `src/core/Inputs.mqh`, `src/engine/RuntimePanel.mqh`, `src/engine/RuntimePanelSync.mqh`, `src/engine/RuntimePersist.mqh`, `src/engine/RuntimeState.mqh`, `src/ABFExpert.mq5`, `src/panel/PanelLayout.mqh`, `tests/pure/test_sound_state.py`, `test_inputs_contract.py`, `specs/020-diagnostics-hotkeys-persistence-sound/{spec,plan,tasks}.md`, `docs/adr/0003-owner-remove-spread-and-sound-controls.md`, `docs/open-questions.md`
- **Acceptance**: no sound button/input/module/state/emulation in clone; archived R-36/R-37/C018/C019 references untouched; clone 87 inputs referenced; live clone panel lacks sound button; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_sound_state tests.pure.test_inputs_contract tests.pure.test_panel_input_options tests.pure.test_runtime_integration`
- **Evidence**: `docs/verification/live-panel-owner-removals-2026-12-23.md`
- **Requirements**: FR-060
- **Depends**: T-020-05
- **Parallel**: no
