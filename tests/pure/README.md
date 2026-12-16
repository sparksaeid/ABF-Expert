# Pure-logic tests (`tests/pure/`)

- Runner: `python -m unittest discover -s tests/pure -p "test_*.py"` (Python standard library only; no new dependency).
- Purpose: guard derived pure logic contracts for money/time paths (NFR-004, FR-TST-002) without MT5 terminal calls.
- Derivation rule: every case cites the SRS requirement/evidence and records why the expected value follows. These tests encode derived rules; they are **not** reference-parity proof. Primary parity acceptance is fixture diffing against frozen golden captures (FR-TST-001).
- MQL5 pure modules currently covered: `src/core/MoneyMath.mqh`, `src/core/TimeMath.mqh` (compiled with MetaEditor separately; tests are the Python contract oracle).
- No private data: use synthetic/example-safe values; never include account numbers, balances from the evidence account, tickets or license data.
- Add tests alongside each pure module before wiring it into order/exit/risk code (SRS §14, FR-TST-002).
