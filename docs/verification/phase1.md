# Verification — Phase 1 / Feature 001 inputs contract (T-001-01, T-001-02)

- Date: 2026-12-16 · Feature: `001-reference-environment-and-inputs` · Tier: T3
- Merges: PR #10 `2b38ede` (inputs contract), PR #11 `4c5a30e` (verification/CI); feature 002 T-002-01 PR #12 `78e4861` (layout/budget ADR)
- Environment: Windows host; MetaEditor CLI on Windows (path not recorded); Python 3.14.5
- Reference environment per archived SRS: MT5 build 6380, LiteFinance, server `LiteFinance-MT5-Live`, symbol `XAUUSD_l`, M1 (no private account/license/balance data in tracked files).

## Codebase Memory check before structural edit (FR-PRC-004/005/006)

- Project `abf-expert` `index_status`: ready, indexed 2026-12-14T14:41:18Z, generation matches, 2 nodes/1 edge.
- `check_index_coverage` for `src/core/Inputs.mqh`, `src/core/Types.mqh`: `no_recorded_issue`, freshness `missing` (files absent before this task), source read/reindex advised; docs paths excluded subtree. MQL5 parser limitation recorded; STOP rule did not trigger.

## Commands and results

| Command / check | Result |
|---|---|
| `python -m unittest tests.pure.test_inputs_contract -v` | pass — 2 tests (SRS Appendix A ↔ fixture ↔ MQL5 declarations, 88 entries, order/defaults/types) |
| `python -m unittest discover -s tests/pure -p "test_*.py"` | pass — 2 tests |
| `python -m unittest discover -s tests/process -p "test_*.py"` | pass — 10 tests |
| MetaEditor CLI compile of temporary wrapper including `src/core/Inputs.mqh` | pass — log `Result: 0 errors, 0 warnings` (wrapper/log outside repo; not committed) |
| `python scripts/sync_constitution.py --check` | pass |
| `python scripts/check_traceability.py --check` | pass |
| `python scripts/check_state.py` | pass |
| `python scripts/check_redaction.py --tree` | pass — 146 files scanned clean |

## Acceptance evidence

- `src/core/Inputs.mqh` declares 88 inputs in SRS Appendix A order with exact names/defaults (MQL5 types inferred from preset literals and frozen in fixture).
- `tests/fixtures/inputs/asfound-inputs.json` contains sanitized names/defaults/order/types only; no preset file/account data.
- `tests/pure/test_inputs_contract.py` guards both contracts; environment metadata recorded in this file; redaction tree scan clean.
- CI workflow runs pure and process Python tests in addition to mirror/traceability/state/redaction gates.

## Not tested / limitations

- No live trading, screenshot journal, fixture-parity harness or UI automation yet (later features).
- Fixture-parity primary acceptance (FR-TST-001) awaits `tests/parity/run_fixture_diff.py`; strategy tester not an oracle (R-09).
- MQL5 input types were inferred from preset literal forms (SRS only fixes names/defaults/order); type mapping is recorded in the fixture.
- No independent verifier review recorded yet for product parity (FR-PRC-016); self-tests prove internal contract only.
