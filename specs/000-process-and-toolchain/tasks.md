# Tasks 000 — Process and owner toolchain

**Spec:** `specs/000-process-and-toolchain/spec.md` · **Plan:** `plan.md` · **Status:** in progress (one task at a time, ~1 hour, <=5 files)

### T-000-01 - Confirm toolchain and record graph/REA limitations
- **Status**: done 2026-12-16
- **Goal**: Confirm Codebase Memory project/freshness/coverage and record REA `.ex5` support limitation before structural edits.
- **Files**: `specs/state.json`, `docs/verification/phase0.md`
- **Acceptance**: Evidence records project `abf-expert`, index ready/generation, coverage exclusions and REA limitation; STOP rule is stated.
- **Test**: Evidence review: docs/verification/phase0.md contains list_projects/index_status/coverage outputs summary.
- **Requirements**: FR-PRC-004, FR-PRC-005, FR-PRC-006, FR-PRC-007
- **Depends**: none
- **Parallel**: no

### T-000-02 - Archive SRS and generate the constitution mirror with hash
- **Status**: done 2026-12-16
- **Goal**: Keep docs/source/SRS.md byte-identical to docs/product/SRS.md and state SHA-256; generate mirror from docs/constitution.md.
- **Files**: `docs/source/SRS.md`, `docs/constitution.md`, `.specify/memory/constitution.md`, `scripts/sync_constitution.py`, `specs/state.json`
- **Acceptance**: Hashes match; mirror check passes; state source hash matches archive.
- **Test**: `python scripts/sync_constitution.py --check && python scripts/check_state.py`
- **Requirements**: FR-PRC-010
- **Depends**: none
- **Parallel**: no

### T-000-03 - Keep feature specs/plans/tasks small and requirement-linked
- **Status**: done 2026-12-16
- **Goal**: Maintain <=150-line feature artifacts with one concern per file and unchanged requirement IDs.
- **Files**: `specs/**/spec.md`, `specs/**/plan.md`, `specs/**/tasks.md`, `docs/adr/0001-phase0-feature-split.md`
- **Acceptance**: Every requirement ID is defined in exactly one spec, mapped to a task and every file stays within line target.
- **Test**: `python scripts/check_traceability.py --check` + `scripts/line_count_check` helper review
- **Requirements**: FR-PRC-003, FR-PRC-010, FR-PRC-011
- **Depends**: none
- **Parallel**: no

### T-000-04 - Run Spec Kit lifecycle with mechanical traceability and state gates
- **Status**: done 2026-12-16
- **Goal**: Apply specify→clarify→plan→tasks→analyze→implement and regenerate/check traceability and state before each merge.
- **Files**: `specs/traceability.md`, `scripts/check_traceability.py`, `scripts/check_state.py`, `.github/workflows/ci.yml`
- **Acceptance**: traceability --check and state checks pass; task `Status` updates only with evidence.
- **Test**: `python scripts/check_traceability.py --check && python scripts/check_state.py`
- **Requirements**: FR-PRC-011, FR-PRC-012, FR-PRC-015
- **Depends**: none
- **Parallel**: no

### T-000-05 - Apply tiering, Ponytail and anti-fabrication in task/PR
- **Status**: done 2026-12-16
- **Goal**: Classify change tier, choose the smallest complete change reusing existing mechanisms, and record OPEN for undetermined rules.
- **Files**: `specs/<feature>/plan.md`, `docs/open-questions.md`, `docs/verification/p<phase>.md`
- **Acceptance**: Task/PR states tier and smallest-change choice; any undetermined rule is OPEN with evidence needed, not guessed.
- **Test**: Reviewer checklist against task acceptance and constitution principles 1, 4, 5.
- **Requirements**: FR-PRC-001, FR-PRC-002, FR-PRC-003, FR-PRC-008, FR-PRC-009
- **Depends**: none
- **Parallel**: no

### T-000-06 - Follow Git/GitHub branch, PR, CI and status-consistency gates
- **Status**: done 2026-12-16
- **Goal**: Use short-lived branches, Conventional Commits with requirement IDs, PRs, green CI and state update; keep commit/merge/release/deploy/publication separate.
- **Files**: `specs/state.json`, `.github/workflows/ci.yml`, `docs/verification/phase0.md`
- **Acceptance**: Branch/PR/CI links recorded; state/board/README/CHANGELOG/tag agree before any release tag; no force-push/direct feature commits to main.
- **Test**: GitHub PR checks green + `python scripts/check_state.py`
- **Requirements**: FR-PRC-013, FR-PRC-014, FR-PRC-015, FR-PRC-017
- **Depends**: none
- **Parallel**: no

### T-000-07 - Apply independent verification / separation of duties
- **Status**: done 2026-12-19 (candidate-evidence audit PASS WITH DECLARED CAVEATS; not release/tag approval)
- **Goal**: Accept parity/release only via machine fixture diff against frozen golden captures or a non-implementer verifier.
- **Files**: `tests/parity/run_fixture_diff.py`, `docs/verification/phase0.md`, `docs/verification/independent-verification-1.0.0.md`, `specs/traceability.md`
- **Acceptance**: Verification record names independent verifier or fixture diff; self-authored tests are not sole parity proof.
- **Test**: Fixture-diff report or signed non-implementer review attached to evidence.
- **Requirements**: FR-PRC-016
- **Depends**: none
- **Parallel**: no

### T-000-08 - Apply UI-automation, live-test and redaction safety gates
- **Status**: planned
- **Goal**: Verify foreground window/process and each action effect, use clipboard paste under non-Latin layouts, restrict live tests to owner authorization/allowlist/tiny sizes/own magic and redact shared evidence.
- **Files**: `docs/verification/phase0.md`, `tools/capture/Redact-Dataset.ps1`, `scripts/check_redaction.py`, `docs/verification/evidence/`
- **Acceptance**: Live/automation sessions have authorization, allowlist, before/after counts and cleanup; tree/history redaction scans are clean (no secrets).
- **Test**: `python scripts/check_redaction.py --tree` and `--history`; live smoke evidence in docs/verification/
- **Requirements**: FR-PRC-018, FR-PRC-019, FR-PRC-020
- **Depends**: none
- **Parallel**: no

### T-000-09 - Audit process compliance each phase and record evidence
- **Status**: done 2026-12-16 (Phase 0 audit; repeat at each phase gate)
- **Goal**: Re-verify all FR-PRC rules at each phase gate and record commands/results/limitations in verification records.
- **Files**: `docs/verification/phase0.md`, `specs/state.json`, `specs/traceability.md`
- **Acceptance**: Phase gate evidence confirms tier, graph coverage, gates, safety/redaction, no open blockers and exact next action.
- **Test**: `python scripts/check_traceability.py --check && python scripts/check_state.py && python scripts/check_redaction.py --tree`
- **Requirements**: FR-PRC-001, FR-PRC-002, FR-PRC-004, FR-PRC-012, FR-PRC-016, FR-PRC-020
- **Depends**: none
- **Parallel**: no

### T-000-10 - Enforce README/BOARD/CHANGELOG release-status agreement
- **Status**: done 2026-12-18
- **Goal**: Create unreleased-status README, release board and changelog, and make `check_state.py` reject disagreement between them, `specs/state.json`, VERSION and the target tag.
- **Files**: `README.md`, `BOARD.md`, `CHANGELOG.md`, `scripts/check_state.py`, `tests/process/test_release_status_artifacts.py`
- **Acceptance**: All documents report `unreleased`; unreleased contradictions (status marker, `[1.0.0]` heading, VERSION claim, missing doc) fail; released state requires matching VERSION/board/changelog and tag.
- **Test**: `python scripts/check_state.py && python -m unittest tests.process.test_release_status_artifacts`
- **Requirements**: FR-PRC-015, FR-PRC-017
- **Depends**: T-000-06
- **Parallel**: no

### T-000-11 - Add machine-checked feature readiness matrix
- **Status**: done 2026-12-19
- **Goal**: Map every feature 000-020 to requirements, evidence/fixture pairs and remaining gaps without claiming independent sign-off.
- **Files**: `docs/verification/feature-readiness-matrix.md`, `tests/process/test_feature_readiness_matrix.py`
- **Acceptance**: All 21 feature folders and 14 fixture cases appear; unreleased/no-signoff/external-gate wording present; process test passes.
- **Test**: `python -m unittest tests.process.test_feature_readiness_matrix`
- **Requirements**: FR-PRC-012, FR-PRC-016, FR-TST-004
- **Depends**: T-000-06
- **Parallel**: no

### T-000-12 - Add fixture provenance manifest and guard
- **Status**: done 2026-12-19
- **Goal**: Trace all 14 committed fixture pairs to sanitized capture IDs, matching converter filters, tolerances and notes.
- **Files**: `docs/verification/fixture-provenance.tsv`, `tests/process/test_fixture_provenance.py`
- **Acceptance**: Manifest has one row per committed pair, capture IDs only (no machine paths), expected/actual filters equal, tolerance files exist and notes present.
- **Test**: `python -m unittest tests.process.test_fixture_provenance`
- **Requirements**: FR-TST-001, FR-TST-004, FR-PRC-016
- **Depends**: T-002-04
- **Parallel**: no

### T-000-13 - Pin contact-sheet hashes and record unsigned visual review worksheet
- **Status**: done 2026-12-19 (worksheet only; visual sign-off pending)
- **Goal**: Pin committed contact-sheet hashes/dimensions and provide an unsigned owner/verifier review checklist without self-certifying.
- **Files**: `docs/verification/evidence/contact-sheet-manifest.tsv`, `tests/process/test_contact_sheet_manifest.py`, `docs/verification/contact-sheet-review-worksheet.md`
- **Acceptance**: Manifest pins both sheets' sha256/bytes/dimensions and `pending`; guard test passes; worksheet states masked/privacy/R-36/zoom/bounded caveats and unsigned sign-off block.
- **Test**: `python -m unittest tests.process.test_contact_sheet_manifest`
- **Requirements**: SEC-001, FR-TST-001, FR-PRC-016
- **Depends**: T-000-06
- **Parallel**: no

### T-000-14 - Record owner blanket authorization and schedule retry
- **Status**: done 2026-12-19 (authorization/schedule only; live retry not executed)
- **Goal**: Record owner authorization through project end and schedule the Monday market-open live-smoke retry with existing safety limits.
- **Files**: `docs/verification/owner-authorization-2026-12-19.md`, `docs/verification/live-smoke-retry-plan.md`, `specs/state.json`
- **Acceptance**: Authorization scope and non-waivable safety/privacy rules documented; retry scheduled for next open session; plan test updated; no release claim.
- **Test**: `python -m unittest tests.process.test_live_smoke_retry_plan && python scripts/check_state.py`
- **Requirements**: FR-PRC-014, FR-PRC-016, FR-PRC-019
- **Depends**: T-002-10
- **Parallel**: no
