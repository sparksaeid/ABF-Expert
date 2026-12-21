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
| Live smoke (FR-TST-003/FR-PRC-019) | Partial - paused by reference-expert Alerts | 2026-12-18: 0.04 market sell with broker SL/TP, 25% partial deal/log, entry/exit screenshots, cleanup 0/0; external reference-expert daily-profit lock closed remaining 0.03. 2026-12-21 morning preflight blocked (`docs/verification/live-smoke-retry-2026-12-21.md`). Later 2026-12-21 explicit-approval retry (`docs/verification/live-smoke-2026-12-21.md`): opened/closed market BUY 0.04 at 3659.85/3659.80 with broker SL/TP and Magic 990011 verified, but direction was wrong (FR-014 DIR boot-state defect), reference expert raised Alerts/duplicate screenshots despite blocked OrderSend, and cleanup restored flat 0/0; 25%/75%/below-minimum skip/final partial and full screenshot review remain pending |
| No leftover test orders/positions/files | Pass for executed/cleanup attempt | Before/after 0 positions/0 orders; panel restored; 2026-12-18 new files removed; 2026-12-21 4 new journal PNGs counted/removed, 48 PNG/51 total restored; reference Allow Algo Trading restored checked |

## Current blockers

1. **Live smoke completion:** 2026-12-21 later retry opened/closed 0.04 BUY (wrong direction: FR-014 DIR boot-state defect to fix) with SL/TP/Magic 990011 verified and cleanup 0/0; reference expert still raised Alerts/attempted trades even with Allow Algo Trading unchecked. Fix DIR initial state, then a clean retry needs the reference expert fully disabled/removed/isolated (or an isolated account/terminal), not only its Allow Algo Trading checkbox.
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
- `docs/verification/live-smoke-2026-12-21.md` - partial authorized retry/cleanup and DIR defect
- `docs/verification/evidence/R12-live-parity-summary.tsv`
- `specs/state.json`
