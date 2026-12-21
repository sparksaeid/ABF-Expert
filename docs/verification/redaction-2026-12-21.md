# Redaction remediation and strengthened scan - 2026-12-21

- Trigger: independent final verifier audit on `2ef0028` (REJECT / NOT QUALIFIED) identified current-tree and historical redaction issues under SEC-001/003 / FR-PRC-020.
- Owner decision 2026-12-21: public git history is **not rewritten** (no force-push); historical exposures are recorded as owner-accepted 1.0.0 deviations, while the current tree and scanner are fixed. This mirrors Q-005.
- Sanitized record: no matched secret values or machine-path strings are reproduced here.

## Current-tree fixes (PR #104)

- `docs/verification/evidence/R-10-panel-restored.png`: masked the license countdown row and initial-balance value with opaque rectangles; current image shows neither.
- `docs/verification/evidence/R-09-tester-panel.png`: masked the red `LICENSE INACTIVE` banner; tester-limitation labels retained.
- `AGENTS.md`, `docs/verification/phase0.md`: replaced local Windows drive-path strings with `<local-repo-root>` placeholders.
- `docs/verification/runtime-evidence-2026-12-14.md`: replaced synthetic Strategy Tester deposit/final-balance numbers with `<synthetic-deposit>` / `<synthetic-final-balance>` placeholders consistent with the sanitization statement.

## Scanner strengthening

- `scripts/check_redaction.py` machine-path rule now matches both backslash and forward-slash Windows drive paths plus UNC paths, while ignoring URL schemes.
- History scan applies the machine-path rule (no longer skipped) and additionally inspects historical image blobs against the reviewed manifest, reporting `historical-image` when an old blob differs from the current reviewed image.
- Tree scan covers raster images through `docs/verification/evidence/redaction-image-manifest.tsv` (SHA-256, bytes, dimensions, review status, masking notes for every tracked PNG/image) and scans PNG text metadata chunks (`tEXt`/`zTXt`/`iTXt`) with the same high-confidence rules.
- Process gate `tests/process/test_phase0_gates.py` exercises forward/backslash path matching, requires manifest coverage of all tracked images, and asserts the history scan reports only the known accepted deviations.

## Scan results at remediation branch

- `--tree`: clean (all tracked text files + 6 reviewed images; manifest hashes/dimensions match).
- `--history`: nonzero with exactly the known owner-accepted historical findings (rule/path/commit only):
  - `license-text`: old commit `1b1c4e5`, `docs/product/SRS.md` (Q-005, accepted 2026-12-16).
  - `machine-path`: old commits `422e94e` (`AGENTS.md`, `docs/verification/phase0.md`), `61a665f` (`docs/verification/phase0.md`), `52a8625` (`docs/dataset-handoff.md`) (Q-004, accepted 2026-12-21).
  - `historical-image`: old commit `fd2759d` blobs for `R-09-tester-panel.png` and `R-10-panel-restored.png` (Q-009, accepted 2026-12-21; current images masked and manifest-pinned).

## Limitations

- Pixel content review is manual (manifest sign-off), not OCR/forensic proof; metadata/text chunks are scanned automatically.
- Accepted historical blobs remain reachable in public history because the owner declined history rewrite/force-push; no new private data is added to tracked files.
- This remediation does not by itself resolve the non-redaction release blockers (remaining runtime verification/tests required before release); it only addresses SEC-001/003 / FR-PRC-020 findings.
