# Plan 005 — Order entry modes, SET/CANCEL and broker failure semantics

**Spec:** `specs/005-order-entry-modes/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Separate line/setup drawing from order gateway. `LineSetup` owns visual objects and drag semantics; `EntryModes` owns mode/DIR state; `OrderGateway` centralizes all OrderSend-with-magic calls and verbatim retcode text/Alert/journal output.

## Interfaces and contracts
- `EntryModes` state: none/P.BUY/P.SELL/MARKET + DIR BUY/SELL; emits setup redraw/removal and SET/CANCEL actions.
- `LineSetup` exposes entry/SL/TP prices, drag handlers and live-RR label computation (shared pure formula in `MoneyMath`).
- `OrderGateway.Place(kind)` sends with configured `InpMagic` (clone default 990012; reference preset 990011) and returns broker retcode; on failure retains lines and calls `Log.BrokerError(template)`.
- `OrderGateway.CancelAllPending(symbol, magic)` filters exactly configured `InpMagic` orders (clone default 990012; 990011 foreign) and logs cancelled count.

## Files and modules
- `src/entry/LineSetup.mqh`, `src/entry/EntryModes.mqh` — setup objects, drag, mode/DIR state
- `src/entry/OrderGateway.mqh` — order send/cancel and broker failure handling
- `src/core/Log.mqh` — Alert/journal templates exact wording
- `tests/pure/test_retcode_templates.py`, `test_line_setup.py` — pure template/geometry checks
- `tests/fixtures/entry/` — sanitized golden traces for C134–C145/C162/C163

## Data and persistence notes
- All orders carry configured `InpMagic` (clone default 990012; reference preset 990011); close orders have empty EA comment; no chart id in persistence.

## Fixture tolerances
- Default FR-TST-001 tolerances; setup object names/colors/texts exact; entry/SL/TP prices within 1 tick; broker template text exact (values substituted).

## Risks and mitigations
- Sending duplicate/wrong-symbol orders on failure → gateway filters symbol+magic and test no silent retry; lines retained on rejection.
- Unknown retcode guessed → fallback uses raw broker answer text; explicitly tested.
- Drag event loss under synthetic automation → use staged slow drags and record harness artifact, not reference behavior.

## Test strategy
- `python -m unittest tests.pure.test_line_setup tests.pure.test_retcode_templates`
- `python tests/parity/run_fixture_diff.py --feature 005 --golden C134,C135,C137,C139,C140,C141,C144,C145,C162,C163,C166`

## Decisions and open items
- Broker message catalog lives in `OrderGateway`/`Log`; only observed codes + verbatim fallback, no invented mappings.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
