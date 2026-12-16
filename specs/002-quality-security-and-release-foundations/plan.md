# Plan 002 — Quality, security and release foundations

**Spec:** `specs/002-quality-security-and-release-foundations/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Create one shared verification toolkit: source-policy guards, pure test harness, fixture-diff harness, redaction scanner, compile/CI wiring and release evidence template. Feature specs consume these helpers without duplicating them.

## Interfaces and contracts
- Pure tests: `python -m unittest discover -s tests/pure -p 'test_*.py'` (stdlib only, no new dependency).
- Fixture harness: `python tests/parity/run_fixture_diff.py --feature NNN [--golden <id>]` compares clone object dumps vs frozen reference fixtures with SRS tolerances.
- Policy guard: `python scripts/check_source_policy.py` (no DLL imports, no network beyond FR-054 URL, no foreign order code path).
- Compile gate: `powershell -File scripts/compile_mql5.ps1` runs MetaEditor CLI and requires 0 errors / 0 warnings.

## Files and modules
- `tests/pure/README.md`, `tests/pure/test_money_math.py` — pure-logic test harness and core math cases
- `tests/parity/run_fixture_diff.py`, `tests/parity/tolerances.py`, `tests/fixtures/README.md` — fixture-parity harness and recorded tolerances
- `scripts/check_source_policy.py`, `scripts/compile_mql5.ps1`, `scripts/check_redaction.py` — policy/compile/redaction gates
- `.github/workflows/ci.yml` — CI wiring for all gates
- `docs/verification/phase0.md`, `docs/adr/0002-module-layout.md` — evidence and D-09/D-11 decision record

## Data and persistence notes
- Fixtures include sanitized golden object dumps/bars only (redacted before commit); raw vault stays external. Tolerances live in one versioned config per feature plan.

## Fixture tolerances
- Default FR-TST-001: names/types exact; times bar-exact; prices within 1 tick; colors/fonts/styles exact; texts exact (license and countdown values masked).
- Any feature-specific bound (SRS bounded residuals) must be recorded in that feature's plan before implementation and reported as deviation, not hidden.

## Risks and mitigations
- Self-authored mock tests mistaken for parity → fixture diff against frozen golden captures is primary; independent verifier required.
- CI without MetaEditor/MT5 runtime gives false assurance → compile/live steps recorded as local/self-hosted gates with explicit limitation until runner exists.
- Secrets/history leak → redaction tree scan in CI, history scan + gitleaks before publication, no raw vault commits.
- Double implementation drift if pure tests duplicate MQL5 logic → pure tests encode derived contract values and derivation notes; implementation review checks equivalence.

## Test strategy
- `python -m unittest discover -s tests/pure`
- `python tests/parity/run_fixture_diff.py --self-test`
- `python scripts/check_source_policy.py`
- `python scripts/check_traceability.py --check && python scripts/check_state.py`
- GitHub Actions `phase0-and-spec-gates`.

## Decisions and open items
- D-09/D-11 recorded as assumptions in ADR-0002 with owner ratification required before product-code freeze.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
