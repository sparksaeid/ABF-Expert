# Independent verification report - ABF Expert 1.0.0 candidate

**Verifier role:** Independent non-implementer verifier (read-only audit)  
**Audited commit:** `20880a2` on `main` (repository advanced from `08d126b` via PR #93 during audit; all final gates re-run at `20880a2`; working tree remained clean)  
**Scope:** Candidate evidence and claims only - **not** a release/tag approval.

## Reproducible gates

| Gate | Result |
|---|---|
| MetaEditor compile (`scripts/compile_mql5.ps1`, run against a read-only temp copy) | **PASS** - exit 0, `0 errors, 0 warnings` |
| `tests/parity/run_fixture_diff.py --self-test` | **PASS** - exit 0 |
| `tests/parity/run_fixture_diff.py --all` | **PASS** - 14 pairs, 0 diffs |
| Pure tests (`tests/pure`) | **PASS** - 148 tests OK |
| Process tests (`tests/process`) | **PASS** - 23 tests OK |
| `scripts/sync_constitution.py --check` | **PASS** - mirror OK |
| `scripts/check_traceability.py --check` | **PASS** |
| `scripts/check_state.py` | **PASS** - state OK |
| `scripts/check_source_policy.py` | **PASS** - 80 MQL5 files scanned |
| `scripts/check_redaction.py --tree` | **PASS** - 364 files scanned, clean |
| `scripts/check_redaction.py --history` | **EXPECTED DEVIATION ONLY** - exit 1 with a single `license-text` finding at old commit `1b1c4e5`, `docs/product/SRS.md`; matches owner-accepted Q-005. No matched value printed. |

## Fixture, provenance, and readiness findings

- All **14 expected/actual fixture pairs** exist and pass with matching object counts: 7 under `010`, 1 under `012`, 1 under `014`, 1 scoped pair under `015`, 1 under `016`, 3 under `017`.
- `docs/verification/fixture-provenance.tsv` has exactly 14 rows, set-equal to the committed fixture pairs; all capture IDs follow the sanitized `CAP-...` format; expected/actual prefix filters match for every row; tolerance files exist for `tfc_m1_live` (2 ticks), `sessions_m1_live` (sentinel-bound), and `sessions_m1_live_r12` (20,000 ticks), and are absent where marked `none`.
- All **21 spec feature folders (`000`-`020`)** exactly match the 21 rows in `docs/verification/feature-readiness-matrix.md`.
- Process guards exist and pass for provenance, readiness-matrix completeness, scoped RSI fixture, contact-sheet manifest, live-smoke retry plan, release-status artifacts, and Phase 0 gates. These are static/consistency guards; self-tests show internal consistency, not independent behavioral parity.

## Bounded residuals and owner dispositions

- `tests/parity/bounded_residuals.json` explicitly marks FVG D/C/S formulas, residual display filter and DASH value as `bounded`; Order Block score/grade/selection as `bounded`; trendline ATR tolerance intervals as `bounded`; RSI recency/lookback as `bounded`; and R-36 panel layout as `owner-derived`. None are promoted to exact parity; documentation repeatedly labels them **bounded/non-parity**.
- `specs/state.json` records owner acceptance of the declared bounded residuals (2026-12-16); Q-005 historical deviation and Q-006 TSV basis accepted (2026-12-16); Q-007 Fibonacci live zone and Q-008 live FVG state resolved to live behavior (2026-12-18); Q-001/Q-002 accepted; owner blanket authorization recorded 2026-12-19. Q-007/Q-008 remain distinct from the bounded residuals and are not claimed as exact parity of archived behavior.
- **Minor completeness gap:** residuals also named in `docs/constitution.md` / `docs/open-questions.md` - FR-057 line-soft/font-scale behavior, key-level MN1/future D1 transitions, supply/demand active lookback, untested hotkey modifiers, and the IFVG width heuristic - are disclosed as bounded in docs but are not individually enumerated in `bounded_residuals.json`, which is the file cited by the state acceptance entry.

## Contact-sheet visual review

- Independently confirmed SHA-256, byte size, and pixel dimensions match `docs/verification/evidence/contact-sheet-manifest.tsv` for both committed sheets. Manifest `visual_signoff` is `pending`; worksheet is unsigned.
- Visually inspected both sheets and zoomed panel regions:
  - `docs/verification/evidence/contact-sheet-1.0.0-core.png`
  - `docs/verification/evidence/contact-sheet-1.0.0-price-action.png`
- **No visible account numbers, balances, ticket IDs, license text/countdowns, credentials, or machine paths** were observed in the panels or chart areas inspected. Opaque black masks cover the reference license row area and the drawdown/account-like section on every reference panel row, plus the reference chart top-right header area. Clone panels show a placeholder rather than a real balance and carry no license rows.
- **Visual caveats observed:** reference and clone chart visible ranges/zoom differ materially (reference more zoomed-in; clone broader/different displayed window), consistent with the documented caveat; reference vs clone panel layout differs according to the R-36 owner-derived post-license layout; visible tool differences in FVG/IFVG/Order Block/RSI rows align with declared bounded residuals. This was visual inspection, not forensic/OCR proof; these notes do not modify the unsigned worksheet or replace owner sign-off.

## Release-status and consistency findings

- `specs/state.json`: `release_status=unreleased`, `deployment_status=not_deployed`; `README.md` and `BOARD.md` agree `unreleased`; `CHANGELOG.md` has `[Unreleased]` and no `[1.0.0]` section; `VERSION` is absent; no local or remote `v1.0.0` tag exists. `scripts/check_state.py` passes.
- Live smoke is correctly documented as **partial/paused** after external reference-expert activity; the retry plan is plan-only and not executed. No claim of live-smoke completion was found.

## Defects / inconsistencies

1. **Stale test count in readiness matrix:** `docs/verification/feature-readiness-matrix.md` release-gate summary said `148 pure + 19 process tests`, but actual process tests were **23**. The matrix guard did not assert this count.
2. **Stale legacy counts in state:** `specs/state.json` recorded evidence-level `"pure_tests": 147` and `"process_tests": 15`, while actual runs were 148 pure and 23 process tests. Later per-artifact counts 20/21/22/23 are historical milestones and should not be read as the current total.
3. **Bounded-residual manifest scope gap** noted above: additional disclosed residuals were not listed in `tests/parity/bounded_residuals.json`.
4. **Audit limitation:** Codebase Memory project `abf-expert` was available and ready, but its index freshness for the updated `specs/state.json` was `metadata_changed`, with `docs/`, `scripts/`, and `tools/` excluded by design and the MQL5 parser limitation documented; no structural edits were made, and current docs/source were read directly.

## Verdict

**PASS WITH DECLARED CAVEATS** - as an independent read-only verification of the candidate evidence at commit `20880a2`. Compile, fixtures, tests, traceability, state, source-policy, redaction-tree, provenance, readiness coverage, residual disclosures, and contact-sheet masking all meet the stated candidate-evidence claims, subject to the minor documentation inconsistencies above and the stated visual-review limits.

This is **not** a release qualification or `v1.0.0` tag approval: live smoke remains incomplete/paused, the contact-sheet worksheet and owner/final verifier sign-off remain pending, and final release-commit CI remains unverified.

## Post-audit remediation (same PR)

- Matrix stale count fixed and guarded (`148 pure + 23 process tests`).
- Legacy `evidence.pure_tests`/`evidence.process_tests` updated to current 148/23.
- `tests/parity/bounded_residuals.json` expanded to enumerate FR-057 line-soft/font-scale, IFVG width heuristic, key-level MN1/future-D1, supply/demand active lookback and untested hotkey modifier bounds.
- Report recorded as independent candidate-evidence audit; release tag and live smoke remain open gates.
