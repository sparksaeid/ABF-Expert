# Release board - ABF Expert

- Release status: `unreleased`
- Target release: `1.0.0` (Tier 3)
- Phase: 5 - parity closure and release qualification (in progress; second fresh 2026-12-22 re-audit on `990050c` rejected; PR #129 remediates B-1..B-3/M-1/M-2 and cleanup, pending merge/CI and fresh re-audit)
- Decision: **candidate only**; do not tag `v1.0.0` until every gate below is met or an
  owner-accepted disclosure is recorded. `python scripts/check_state.py` enforces agreement
  between this board, `README.md`, `CHANGELOG.md`, `specs/state.json` and the git tag.

## SRS 16.3 qualification gates

| Gate | Status | Evidence / remaining action |
|---|---|---|
| Requirements proven or bounded with owner acceptance | Pass with disclosures | All 97 traceability rows mapped; Q-007/Q-008 resolved 2026-12-18; Q-004/Q-005/Q-009 historical redaction deviations accepted without rewrite; Q-010 owner presence waived for clean 2026-12-21 smoke; Q-011 clone zoom key isolation recorded; bounded residuals accepted in `specs/state.json` as non-parity disclosures; Q-012 bounded input semantics recorded (state decision `q012_bounded_r2_input_semantics`); live completion controlled-test disclosures recorded |
| MetaEditor compile 0 errors / 0 warnings | Pass on current code | `scripts/compile_mql5.ps1` result `0 errors, 0 warnings` on PR #129 remediation branch; final release commit must re-run 0/0 |
| CI green on release commit | Pending final commit | PRs #107-#128 green on main including #114-#117 live fixes, #121-#127 remediation and #128 docs sync; main CI run `50910600145` for #128 recorded; PR #129 pending merge/CI; final release commit must pass all gates after merge |
| Fixture suite / independent verification | Automated points pass; fresh independent re-audit pending | 14 fixture pairs / 0 diffs (13 full + scoped R12 RSI segments); 167 pure + 23 process tests; source policy 92 MQL5 files; all 88 inputs referenced. Earlier candidate audit PASS WITH CAVEATS (`independent-verification-1.0.0.md`); 2026-12-21 audit on `2ef0028`, first 2026-12-22 audit on `666224a`, and second fresh 2026-12-22 audit on `990050c` were **REJECT / NOT QUALIFIED** (`independent-verification-2026-12-21.md`, `independent-verification-2026-12-22.md`, `independent-verification-2026-12-22-second.md`). R-1..R-4 were remediated in PR #121-#127; B-1..B-3/M-1/M-2 and cleanup are remediated in PR #129 (`R-31-tfstyle-row.tsv`, TF close-line draw/delete runtime, Q-012 bounded inputs, MARKET `refEntry` RRBasis, SL-removal lock, tautology/behavior tests). Fresh independent non-implementer re-audit on the remediated main is required and is not self-certified |
| Status consistency (FR-PRC-017) | Automated in unreleased state | `README.md`, `BOARD.md`, `CHANGELOG.md`, `specs/state.json` agree `unreleased`; no `VERSION`; no `v1.0.0` tag; `check_state.py` blocks contradictions |
| Redaction tree + history (SEC-001/003) | Tree clean; history accepted deviations | Tree scan clean (current remediation docs included); history scan reports only accepted findings: machine-path old commits (Q-004), license-row text `1b1c4e5` (Q-005), historical image blob `fd2759d` (Q-009), accepted 2026-12-21 without history rewrite; image manifest/metadata checks active |
| Visual contact sheet review | Pass with disclosed caveats (2026-12-21) | Masked sheets under `docs/verification/evidence/`; worksheet signed by independent non-implementer verifier: pass with disclosed caveats, scoped to visual/masking review only, not forensic/OCR proof and not release/tag approval; manifest updated |
| Live smoke (FR-TST-003/FR-PRC-019) | Clean isolated sequence + owner-directed live completion + re-audit remediation live verification recorded; independent sign-off pending | `docs/verification/live-smoke-2026-12-21-clean.md`: SELL 0.04, Magic 990011, SL/TP, 25/75/skip/100, 4 screenshots, cleanup 0/0, 48 PNG/51 restored. `docs/verification/live-completion-2026-12-21.md`: pending BUY/SELL STOP + CANCEL + fill/broker SL; high-risk modal Yes/No; selective profit/loss; RISK FREE success/skip; TRAIL/PROFIT TRAIL gate + close reset; AUTO CLOSE level-1 partial + break-even; RISK GUARD; AUTO-CLOSE DD + PROFIT LIMIT lock/block/release; FR-034 no-enforcement; FF News fetch/filter/cache; themes; multi-TF slots; OBJECTS visibility/reset; hotkeys + full KEYS tooltip; persistence across detach + graceful restart; drag/free-scroll; hide/show/zoom header fix #114/#116/#117. Controlled disclosures/residuals: ProfitLimit day-baseline setup script; AutoClose 0.02/60% with level-2 partial not re-exercised; earlier-build exits; Q-011 reference zoom trigger unproven; higher-TF trendline snapshot/label limits. `docs/verification/live-remediation-2026-12-22.md`: FR-019 labels/visibility/DD expanded, FR-020 scalp drag pending + one-shot off, FR-021 resting entry/SL modify + comment/CANCEL, InpLockSLAfterEntry restore/closer, InpRRBasis=0, line colors/dotted/width/font, TFStyle/icon presets; flat 0/0; 686 capture rows = 674 EA baseline + 12 terminal autotrade history objects from sanitized test round-trips. Second-pass checks: B-1 live removal attempt blocked by market-closed retcode 10018 (no order placed; source/behavior tests added), MARKET `InpRRBasis=0` screenshot showed `R:R 10.00`, tracked `R-31-tfstyle-row.tsv` evidence, TF close-line draw/delete runtime, final 0/0 and default preset restored |
| No leftover test orders/positions/files | Pass for executed/cleanup sessions | Final MT5 API/log check: 0 positions / 0 orders; no alerts/dialogs; clone baseline restored with default preset (SCALP/EMA/tools off, setup empty, no `PP_RTXT_*`/`PP_QLINE_*`/`PP_TFLINE_*`/`PP_LINE_*`/`ABFEMA_*`/`ABFEMB_*`), BG 312x785, header controls visible/clickable, fields/colors restored, temporary test objects/scripts/files removed; journal 48 PNG/51 files from clean smoke; raw logs/captures stay local; final remediation capture 686 chart objects = 674 EA baseline + 12 terminal autotrade history objects from own-magic test round-trips |

## Current blockers

1. **Fresh independent re-audit PASS:** the 2026-12-21 audit on `2ef0028`, fresh 2026-12-22
   audit on `666224a` and second fresh 2026-12-22 audit on `990050c` rejected the candidate.
   Redaction (#104/#105), runtime/live (#107-#117), docs (#118-#120), R-1..R-4 (#121-#127)
   and second-pass B-1..B-3/M-1/M-2 (#129) remediation are recorded; an independent
   non-implementer re-audit on the remediated main must verify evidence and controlled-test
   disclosures and issue PASS. The implementer cannot self-certify FR-PRC-016.
2. **Release-commit CI:** final release commit must have green CI across compile 0/0, 167 pure
   + 23 process tests, 14 fixture pairs/0 diffs, source policy, traceability, state and redaction
   gates.
3. **Release closure/tag:** only after the gates above pass; until then status remains
   `unreleased` and no `VERSION` / `v1.0.0` tag exists.

## Evidence links

- `docs/verification/feature-readiness-matrix.md` - per-feature evidence/fixture/gap map
  (machine-checked by `tests/process/test_feature_readiness_matrix.py`).
- `docs/verification/fixture-provenance.tsv` - sanitized capture/filter/tolerance map for all
  14 fixture pairs (guarded by `tests/process/test_fixture_provenance.py`).
- `docs/verification/live-completion-2026-12-21.md` - sanctioned live/complete runtime evidence,
  exact templates, controlled-test disclosures, residuals and final cleanup.
- `docs/verification/live-smoke-protocol.md` and `docs/verification/live-smoke-retry-plan.md` -
  protocol and safe retry plan.
- `docs/verification/contact-sheet-review-worksheet.md` and
  `docs/verification/evidence/contact-sheet-manifest.tsv` - pinned sheet hashes and
  independent non-implementer sign-off (pass with disclosed caveats, 2026-12-21; not release/tag approval).
- `docs/verification/owner-authorization-2026-12-19.md` - blanket owner authorization through
  project end (still subject to safety rules).
- `docs/verification/independent-verification-1.0.0.md` (earlier candidate audit),
  `docs/verification/independent-verification-2026-12-21.md` (REJECT audit on `2ef0028`),
  `docs/verification/independent-verification-2026-12-22.md` (REJECT audit on `666224a`),
  `docs/verification/independent-verification-2026-12-22-second.md` (second-pass REJECT audit on `990050c`),
  `docs/verification/evidence/R-31-tfstyle-row.tsv` (tracked C057/C152/C153 alternate TF row evidence),
  `docs/verification/live-remediation-2026-12-22.md` (live verification after #121-#127 + second-pass checks).
- `docs/verification/release-candidate-1.0.0.md`
- `docs/verification/verification-packet-1.0.0.md`
- `docs/verification/live-smoke-2026-12-18.md`
- `docs/verification/live-smoke-retry-2026-12-21.md` - blocked preflight record (no order placed)
- `docs/verification/live-smoke-2026-12-21.md` - partial authorized retry/cleanup and DIR defect
- `docs/verification/live-smoke-2026-12-21-clean.md` - clean isolated SELL/partial/skip/cleanup sequence (FR-TST-003 live evidence)
- `docs/verification/evidence/R12-live-parity-summary.tsv`
- `specs/state.json`
