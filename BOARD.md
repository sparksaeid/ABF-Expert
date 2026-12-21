# Release board - ABF Expert

- Release status: `unreleased`
- Target release: `1.0.0` (Tier 3)
- Phase: 5 - parity closure and release qualification (in progress)
- Decision: **candidate only**; do not tag `v1.0.0` until every gate below is met or an
  owner-accepted disclosure is recorded. `python scripts/check_state.py` enforces agreement
  between this board, `README.md`, `CHANGELOG.md`, `specs/state.json` and the git tag.

## SRS 16.3 qualification gates

| Gate | Status | Evidence / remaining action |
|---|---|---|
| Requirements proven or bounded with owner acceptance | Pass with disclosures | All 97 traceability rows mapped; Q-007/Q-008 resolved 2026-12-18; bounded residuals accepted in `specs/state.json` as non-parity disclosures |
| MetaEditor compile 0 errors / 0 warnings | Pass on current code | `scripts/compile_mql5.ps1` result `0 errors, 0 warnings`; re-run on release commit |
| CI green on release commit | Pending final commit | Prior PRs green; current release commit must pass all gates after merge |
| Fixture suite / independent verification | Candidate audit passed with caveats; final release sign-off pending | 14 fixture pairs / 0 diffs in `tests/fixtures/parity/` (13 full + scoped R12 RSI segments). Non-implementer audit `docs/verification/independent-verification-1.0.0.md`: PASS WITH DECLARED CAVEATS for candidate evidence; not release/tag approval. Live smoke + final owner/release sign-off remain open |
| Status consistency (FR-PRC-017) | Automated in unreleased state | `README.md`, `BOARD.md`, `CHANGELOG.md`, `specs/state.json` agree `unreleased`; no `v1.0.0` tag; `check_state.py` blocks contradictions |
| Redaction tree + history (SEC-001/003) | Tree clean; history accepted deviation | Tree scan clean; history scan reports old commit `1b1c4e5` license-row text, owner-accepted Q-005 deviation for `1.0.0` without history rewrite |
| Visual contact sheet review | Pass with disclosed caveats (2026-12-21) | Masked sheets under `docs/verification/evidence/`; worksheet signed by independent non-implementer verifier (read-only audit subagent): pass with disclosed caveats, scoped to visual/masking review only, not forensic/OCR proof and not release/tag approval; manifest `visual_signoff` updated |
| Live smoke (FR-TST-003/FR-PRC-019) | Partial - retry blocked at preflight | 2026-12-18: 0.04 market sell with broker SL/TP, 25% partial deal/log, entry/exit screenshots, cleanup to 0 positions/0 orders; external reference-expert daily-profit lock closed remaining 0.03. 2026-12-21 retry preflight (`docs/verification/live-smoke-retry-2026-12-21.md`): reference expert still attached with Allow Algo Trading checked and magic 990011, so no order was placed; 75%/100%/below-minimum skip and full screenshot review remain pending |
| No leftover test orders/positions/files | Pass for executed session; blocked retry placed no order | Before/after counts 0/0; panel restored; new journal files counted and removed in 2026-12-18 session; 2026-12-21 journal count unchanged at 51 |

## Current blockers

1. **Live smoke completion:** needs the licensed reference expert disabled/isolated (or an
   isolated account/terminal); the 2026-12-21 retry preflight was blocked because the reference
   expert remained attached with Allow Algo Trading checked and magic 990011 (no order placed).
2. **Final release sign-off and closure:** independent candidate audit passed with declared
   caveats (2026-12-19) and contact-sheet visual/masking review signed by independent
   non-implementer verifier (2026-12-21, pass with disclosed caveats); both are candidate/
   scoped reviews, not release/tag approval. Final owner/verifier sign-off, live smoke
   completion and final release-commit CI remain; implementer cannot self-certify FR-PRC-016.

## Evidence links

- `docs/verification/feature-readiness-matrix.md` - per-feature evidence/fixture/gap map
  (machine-checked by `tests/process/test_feature_readiness_matrix.py`).
- `docs/verification/fixture-provenance.tsv` - sanitized capture/filter/tolerance map for all
  14 fixture pairs (guarded by `tests/process/test_fixture_provenance.py`).
- `docs/verification/live-smoke-retry-plan.md` - safe owner-coordinated retry plan for the
  remaining partial live-smoke scenarios (not executed; guarded by process test).
- `docs/verification/contact-sheet-review-worksheet.md` and
  `docs/verification/evidence/contact-sheet-manifest.tsv` - pinned sheet hashes and
  independent non-implementer sign-off (pass with disclosed caveats, 2026-12-21; not release/tag approval).
- `docs/verification/owner-authorization-2026-12-19.md` - blanket owner authorization through
  project end (live retry scheduled 2026-12-21 01:40 local; still subject to safety rules).
- `docs/verification/release-candidate-1.0.0.md`
- `docs/verification/verification-packet-1.0.0.md`
- `docs/verification/live-smoke-2026-12-18.md`
- `docs/verification/live-smoke-retry-2026-12-21.md` - blocked preflight record (no order placed)
- `docs/verification/evidence/R12-live-parity-summary.tsv`
- `specs/state.json`
