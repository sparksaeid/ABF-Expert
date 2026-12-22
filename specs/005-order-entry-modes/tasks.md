# Tasks 005 — Order entry modes, SET/CANCEL and broker failure semantics

**Spec:** `specs/005-order-entry-modes/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01?06 closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-005-01 - Draw P.BUY/P.SELL setup objects and toggle removal
- **Status**: done 2026-12-16
- **Goal**: Create entry/SL/TP lines, zones, R-grid, text labels and RR label for pending modes with `InpPendingOffset=0` formulas; re-click removes setup.
- **Files**: `src/entry/LineSetup.mqh`, `src/panel/PanelControls.mqh`, `tests/fixtures/entry/`
- **Acceptance**: C134 prices (entry 3731.77/SL 3730.77/TP 3741.77 at SL100/TP1000) and C138 removal match; object names/types/colors/texts exact.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 005 --golden C134,C138`
- **Requirements**: FR-012
- **Depends**: none
- **Parallel**: no

### T-005-02 - Implement draggable entry/SL/TP lines with live R:R recompute
- **Status**: done 2026-12-16
- **Goal**: Handle line dragging, recompute RR label from live price/new distances and keep SL edit box unchanged.
- **Files**: `src/entry/LineSetup.mqh`, `src/core/MoneyMath.mqh`, `tests/pure/test_line_setup.py`
- **Acceptance**: C135 SL drag 3730.77→3729.33 updates RR 7.73→3.61 with edit box unchanged; BUY/SELL live formula matches R-02/R-03.
- **Test**: `python -m unittest tests.pure.test_line_setup && python tests/parity/run_fixture_diff.py --feature 005 --golden C135`
- **Requirements**: FR-013
- **Depends**: T-005-01
- **Parallel**: no

### T-005-03 - Implement MARKET mode, DIR toggle and PP_PFLOCK
- **Status**: done 2026-12-16
- **Goal**: Draw SL/TP lines around live price without entry line plus PP_PFLOCK; DIR toggles BUY/SELL and button text/state bit.
- **Files**: `src/entry/EntryModes.mqh`, `src/entry/LineSetup.mqh`, `tests/fixtures/entry/`
- **Acceptance**: C139/C141/C166 objects show SL/TP+PP_PFLOCK, DIR text/state bit matches; no order sent on toggles.
- **Test**: `python tests/parity/run_fixture_diff.py --feature 005 --golden C139,C141,C166`
- **Requirements**: FR-014
- **Depends**: T-005-01
- **Parallel**: no

### T-005-04 - Implement SET order gateway with rejection retention and exact messages
- **Status**: done 2026-12-16
- **Goal**: Submit pending/market orders via centralized gateway; on broker rejection retain setup lines and emit exact Alert + journal template.
- **Files**: `src/entry/OrderGateway.mqh`, `src/entry/EntryModes.mqh`, `src/core/Log.mqh`, `tests/pure/test_retcode_templates.py`
- **Acceptance**: C137/C140/C144/C145 traces match; 10018/10031/validation messages exact; unknown codes use raw broker-answer fallback; no silent retry.
- **Test**: `python -m unittest tests.pure.test_retcode_templates` + fixture trace C137/C140/C144/C145/R-01/R-02
- **Requirements**: FR-015, NFR-003
- **Depends**: T-005-02
- **Parallel**: no

### T-005-05 - Implement CANCEL for all EA pending orders only
- **Status**: done 2026-12-16
- **Goal**: Delete all pending orders for configured `InpMagic` (clone default 990012; reference 990011 foreign) on this symbol and nothing else; emit exact count journal template.
- **Files**: `src/entry/OrderGateway.mqh`, `src/core/Log.mqh`, `tests/pure/test_cancel_filter.py`
- **Acceptance**: C162 two scalp pendings → C163 zero; magic-0/foreign orders untouched; template `ABF Expert: <n> pending order(s) cancelled ...` exact.
- **Test**: `python -m unittest tests.pure.test_cancel_filter` + fixture trace C162/C163/R-01/R-10
- **Requirements**: FR-016
- **Depends**: T-005-04
- **Parallel**: no

### T-005-06 - Implement invalid-stops (10016) and broker retcode handling
- **Status**: done 2026-12-16
- **Goal**: Handle 10016 exact message/Alert with broker minimum points placeholder and retain setup; share fallback path for unknown retcodes.
- **Files**: `src/entry/OrderGateway.mqh`, `src/core/Log.mqh`, `tests/pure/test_retcode_templates.py`, `docs/verification/phase1.md`
- **Acceptance**: Invalid-stop message matches exact pattern, emits matching Alert, leaves setup lines; no invented price adjustment.
- **Test**: `python -m unittest tests.pure.test_retcode_templates` + fixture trace R-01/R-02/C137/C140
- **Requirements**: FR-017
- **Depends**: T-005-04
- **Parallel**: no
