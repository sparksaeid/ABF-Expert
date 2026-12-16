# Tasks 001 — Reference environment and 88 expert inputs

**Spec:** `specs/001-reference-environment-and-inputs/spec.md` · **Plan:** `plan.md` · **Status:** in progress (one task at a time, ~1 hour, <=5 files)

### T-001-01 - Declare the 88 inputs in exact order and defaults
- **Status**: done 2026-12-16
- **Goal**: Create `src/core/Inputs.mqh` with all Appendix A inputs in declaration order and identical defaults.
- **Files**: `src/core/Inputs.mqh`, `src/core/Types.mqh`, `tests/fixtures/inputs/asfound-inputs.json`
- **Acceptance**: Fixture has 88 ordered entries; declarations match name/default/order exactly; no extras.
- **Test**: `python -m unittest tests.pure.test_inputs_contract`
- **Requirements**: FR-ENV-002
- **Depends**: none
- **Parallel**: no

### T-001-02 - Add environment/input contract and redaction checks
- **Status**: planned
- **Goal**: Test the input contract and record environment/redaction evidence against manifests/chartinfo without private data.
- **Files**: `tests/pure/test_inputs_contract.py`, `docs/verification/phase1.md`, `scripts/check_redaction.py`
- **Acceptance**: Contract test passes; environment metadata recorded; tracked-file scan clean of secrets/private data.
- **Test**: `python -m unittest tests.pure.test_inputs_contract && python scripts/check_redaction.py --tree`
- **Requirements**: FR-ENV-001, FR-ENV-002
- **Depends**: T-001-01
- **Parallel**: no
