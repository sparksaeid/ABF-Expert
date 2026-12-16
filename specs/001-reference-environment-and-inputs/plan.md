# Plan 001 — Reference environment and 88 expert inputs

**Spec:** `specs/001-reference-environment-and-inputs/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Declare the 88 inputs once in a dedicated MQL5 include in exact order and guard the contract with a pure metadata test plus redaction/tree checks; no feature logic in this module.

## Interfaces and contracts
- `src/core/Inputs.mqh` exposes one `input` declaration per SRS Appendix A in the same order/defaults.
- Sanitized contract fixture `tests/fixtures/inputs/asfound-inputs.json` (order/name/default/type hints) mirrors SRS Appendix A; no private `.set` content.
- All modules read config through `src/core/Inputs.mqh`; no duplicated literal defaults.

## Files and modules
- `src/core/Inputs.mqh` — 88 input declarations in declaration order/defaults
- `tests/pure/test_inputs_contract.py` — checks count/order/names/defaults against fixture
- `tests/fixtures/inputs/asfound-inputs.json` — sanitized input contract fixture
- `src/core/Types.mqh` — shared enums/types used by input defaults

## Data and persistence notes
- No persistent state in this feature; input values are compiled defaults, while runtime panel values persist via state keys (FR-006/FR-058).

## Fixture tolerances
- Input names/defaults/order exact; no tolerance (preset compatibility).

## Risks and mitigations
- Order drift breaks saved `.set` loading → contract test compares ordered list exact.
- Private preset/account data leaks into fixtures → sanitize to names/defaults only and run redaction scan.

## Test strategy
- `python -m unittest tests.pure.test_inputs_contract`
- `python scripts/check_redaction.py --tree`
- MetaEditor compile gate once source exists (OPS-001).

## Decisions and open items
- Input list source is SRS Appendix A; `.set` file remains private/ignored per repository rule.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
