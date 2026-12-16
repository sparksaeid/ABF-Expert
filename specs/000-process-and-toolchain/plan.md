# Plan 000 — Process and owner toolchain

**Spec:** `specs/000-process-and-toolchain/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Process-only baseline: canonical instructions, Spec Kit scaffold, small feature artifacts, mechanical scripts and CI gates. No product code is created in this feature.

## Interfaces and contracts
- `AGENTS.md` canonical read order and gates; `docs/constitution.md` canonical mirror-source; `.specify/memory/constitution.md` generated mirror.
- `specs/<NNN>/{spec,plan,tasks}.md` conventions parsed by `scripts/check_traceability.py`; `specs/state.json` parsed by `scripts/check_state.py`.
- CI runs the same commands locally and on GitHub; PR/merge/release/publication gates remain separate.

## Files and modules
- `AGENTS.md` — canonical agent instructions
- `docs/constitution.md` → `.specify/memory/constitution.md` — principles and generated mirror
- `scripts/check_traceability.py`, `scripts/check_state.py`, `scripts/sync_constitution.py`, `scripts/check_redaction.py` — mechanical gates
- `.github/workflows/ci.yml` — PR/push gates
- `specs/state.json`, `specs/traceability.md`, `docs/verification/phase0.md` — durable state and evidence

## Data and persistence notes
- State records phase, branch, release flags, source SHA-256, owner decisions and evidence links; update at every merge (FR-PRC-013).

## Fixture tolerances
- No fixture tolerances in this process feature; evidence is command output, file hashes, PR/CI links and recorded graph coverage.

## Risks and mitigations
- Codebase Memory unavailable/stale → STOP and report (D-07/FR-PRC-005).
- Self-certified parity/release → independent fixture diff or non-implementer verifier required (FR-PRC-016/017).
- Private data or local paths leak → redaction tree/history scans and `<redacted>` policy (SEC-001/003).
- Silent fallback to grep-only or invented behavior → documented stop/OPEN rules and reviewer checks.

## Test strategy
- `python scripts/sync_constitution.py --check`
- `python scripts/check_traceability.py --check`
- `python scripts/check_state.py`
- `python scripts/check_redaction.py --tree` and `--history`
- GitHub Actions run on PR `.github/workflows/ci.yml`

## Decisions and open items
- `docs/adr/0001-phase0-feature-split.md` (21-folder split); owner public-visibility authorization recorded in `specs/state.json` (2026-12-16).
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
