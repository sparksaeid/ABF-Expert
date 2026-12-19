# Tasks 002 — Quality, security and release foundations

**Spec:** `specs/002-quality-security-and-release-foundations/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks 01–09 closed 2026-12-16)

### T-002-01 - Record module-layout and performance-budget ADR assumptions
- **Status**: done 2026-12-16
- **Goal**: Write ADR-0002 applying D-09 module layout (<300-line files, pure math separated) and D-11 budgets as assumed defaults pending owner ratification.
- **Files**: `docs/adr/0002-module-layout.md`, `docs/open-questions.md`
- **Acceptance**: ADR and open-questions rows state assumptions, safe defaults and ratification trigger; no silent policy change.
- **Test**: Reviewer check against SRS §4 D-09/D-11 and `docs/open-questions.md` Q-001/Q-002
- **Requirements**: NFR-001, NFR-002
- **Depends**: none
- **Parallel**: no

### T-002-02 - Add no-DLL/network/own-magic source policy guard
- **Status**: done 2026-12-16
- **Goal**: Create a static policy script that rejects DLL imports, unauthorized network calls and foreign/magic-0 order paths, and wire it into CI.
- **Files**: `scripts/check_source_policy.py`, `.github/workflows/ci.yml`, `tests/pure/test_policy_contract.py`
- **Acceptance**: Guard fails on a planted forbidden import/URL/magic and passes clean source tree; no-order-on-ambiguity entry tests are tracked in T-005-04.
- **Test**: `python scripts/check_source_policy.py && python -m unittest tests.pure.test_policy_contract`
- **Requirements**: NFR-002, SEC-002, SEC-004
- **Depends**: none
- **Parallel**: no

### T-002-03 - Build pure money-math tests without MT5
- **Status**: done 2026-12-16
- **Goal**: Create pure-logic test harness and derivation-noted cases for sizing, partial volume rounding, RR label, DD % and time conversion.
- **Files**: `tests/pure/README.md`, `tests/pure/test_money_math.py`, `src/core/MoneyMath.mqh`, `src/core/TimeMath.mqh`
- **Acceptance**: Tests run with Python stdlib only and fail if formulas/rounding deviate; derivation notes cite SRS sections.
- **Test**: `python -m unittest discover -s tests/pure -p 'test_money_math.py'`
- **Requirements**: NFR-004, FR-TST-002
- **Depends**: none
- **Parallel**: no

### T-002-04 - Build fixture-parity diff harness and tolerance config
- **Status**: done 2026-12-16
- **Goal**: Implement dump-vs-fixture diffing for names/types/times/prices/colors/fonts/styles/texts with SRS tolerances and self-test.
- **Files**: `tests/parity/run_fixture_diff.py`, `tests/parity/tolerances.py`, `tests/fixtures/README.md`, `.github/workflows/ci.yml`
- **Acceptance**: Self-test proves exact-name/time/price-tick/style checks and masked license/countdown text; feature runs accept `--feature NNN`.
- **Test**: `python tests/parity/run_fixture_diff.py --self-test`
- **Requirements**: FR-TST-001, FR-TST-004
- **Depends**: none
- **Parallel**: no

### T-002-05 - Document live smoke-test procedure and tester limitation
- **Status**: done 2026-12-16
- **Goal**: Record owner-present open-market smoke protocol (0.01–0.04 lots, cleanup, before/after counts) and the R-09 Strategy Tester limitation.
- **Files**: `docs/verification/live-smoke-protocol.md`, `docs/verification/phase0.md`
- **Acceptance**: Checklist covers fills, broker SL/TP, partial deals, screenshot file creation, cleanup verification and owner authorization.
- **Test**: Manual review of protocol against SRS FR-TST-003 and capture-protocol §6; evidence template present.
- **Requirements**: FR-TST-003
- **Depends**: none
- **Parallel**: no

### T-002-06 - Enforce tree and history redaction scans
- **Status**: done 2026-12-16
- **Goal**: Run and maintain redaction checks covering forbidden extensions/paths, secret patterns, autotrade ids, license text and machine paths; add history scan before publication.
- **Files**: `scripts/check_redaction.py`, `docs/verification/phase0.md`, `docs/open-questions.md`
- **Acceptance**: Tree/history scans clean for high-confidence leaks; history pre-existing path note recorded in Q-004; gitleaks result recorded.
- **Test**: `python scripts/check_redaction.py --tree && python scripts/check_redaction.py --history`
- **Requirements**: SEC-001, SEC-003
- **Depends**: none
- **Parallel**: no

### T-002-07 - Enforce single outbound network and own-positions-only policy
- **Status**: done 2026-12-16
- **Goal**: Guard FR-054 URL allowlisting as the only WebRequest target and ensure exit/risk code filters own magic only, skipping foreign positions.
- **Files**: `scripts/check_source_policy.py`, `tests/pure/test_policy_contract.py`, `docs/adr/0002-module-layout.md`
- **Acceptance**: Guard rejects any other URL; own-magic tests cover skip/foreign behavior in exit/risk plans.
- **Test**: `python scripts/check_source_policy.py && python -m unittest tests.pure.test_policy_contract`
- **Requirements**: SEC-002, SEC-004
- **Depends**: none
- **Parallel**: no

### T-002-08 - Add MetaEditor compile gate script
- **Status**: done 2026-12-16
- **Goal**: Create compile helper that invokes MetaEditor CLI with project include paths and fails on any error or warning; document runner requirement.
- **Files**: `scripts/compile_mql5.ps1`, `.github/workflows/ci.yml`, `docs/verification/phase0.md`
- **Acceptance**: Compile output check treats any error/warning count >0 as failure; limitation recorded if GitHub-hosted runner lacks MetaEditor.
- **Test**: `powershell -ExecutionPolicy Bypass -File scripts/compile_mql5.ps1` on MetaEditor-equipped host
- **Requirements**: OPS-001
- **Depends**: none
- **Parallel**: no

### T-002-09 - Wire full traceability, state and fixture-parity gates in CI
- **Status**: done 2026-12-16
- **Goal**: Ensure every PR runs check_traceability --check, check_state, redaction and fixture-parity suite as soon as harness exists.
- **Files**: `.github/workflows/ci.yml`, `scripts/check_traceability.py`, `scripts/check_state.py`, `scripts/check_redaction.py`
- **Acceptance**: Workflow runs same commands locally and in CI; fixture step runs when harness exists and reports honest Phase 0 absence before.
- **Test**: GitHub Actions PR check log + local command parity
- **Requirements**: FR-TST-001, FR-TST-004, OPS-002
- **Depends**: none
- **Parallel**: no

### T-002-10 - Add safe live-smoke retry plan for remaining partial scenarios
- **Status**: done 2026-12-19 (plan only; live retry not executed)
- **Goal**: Document owner-coordinated clean retry for 75%/100%/below-minimum skip and screenshot cleanup without touching foreign/reference data.
- **Files**: `docs/verification/live-smoke-retry-plan.md`, `tests/process/test_live_smoke_retry_plan.py`
- **Acceptance**: Plan requires fresh authorization, allowlist own magic/size, zero-count preflight, external-activity stop, exact partial/skip sequence, cleanup/sanitized evidence and non-claims.
- **Test**: `python -m unittest tests.process.test_live_smoke_retry_plan`
- **Requirements**: FR-TST-003, FR-PRC-019
- **Depends**: T-002-05
- **Parallel**: no
