# Independent verification - clone magic separation patch (990012) - 2026-12-22

- **Verdict:** **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** on merge commit `4008ebd` (PR #137).
- **Audited revision:** `main` at `4008ebd` (merge of branch commit `ce87858` onto base `e2ec218`, release 1.0.1).
- **Diff scope:** 24 changed files, `e2ec218..4008ebd`: clone default/input footer, R-36 panel fixture/evidence footer row, focused pure tests, current specs/plans/tasks/ADR/open-questions, live smoke protocol, `specs/state.json`, `specs/traceability.md`, and the new implementer evidence record `docs/verification/clone-magic-990012-2026-12-22.md`.
- **Verifier role / read-only statement:** Independent non-implementer verifier. This audit was read-only: no source, test, spec, state, release doc, branch, tag or history was modified. The only file created is this report. No live MT5 terminal action was performed. Sanitized report only: no account numbers, balances, tickets, license text, credentials, machine paths or raw captures.

## Requirements verified

1. **Clone default and footer = 990012.** `src/core/Inputs.mqh` declares `input long InpMagic = 990012;`; `src/panel/PanelLayout.mqh` `PPUI_FOOT` contains `XAUUSD_l  |  Magic 990012`; `tests/fixtures/panel/R-36-layout.tsv` and `docs/verification/evidence/R-36-panel-post-license-layout.tsv` carry the identical footer row; `tests/pure/test_panel_layout.py` asserts the exact footer text.
2. **Reference/SRS baseline untouched.** `docs/source/SRS.md` and `docs/product/SRS.md` are unchanged in the diff; SHA-256 matches `specs/state.json` (`35c28ac5...20ab78c`). `tests/fixtures/inputs/asfound-inputs.json` is unchanged and keeps the reference preset default `990011`.
3. **Dynamic filtering.** `src/entry/OrderMeta.mqh` returns `InpMagic`; no `990011` literal remains anywhere in `src/`. Cancel/close/modify filters in `OrderGateway.mqh`, `PartialClose.mqh`, `RiskFree.mqh`, `SelectiveClose.mqh`, `Trailing.mqh` and runtime filters in `Runtime*.mqh` compare against `InpMagic` or the passed `magic` (callers pass `InpMagic`), so configured clone magic `990012` is acted on and `990011`, magic-0 and other-symbol/foreign entries are skipped.
4. **State/account-init keys = 990012.** `StateAccountInitBalanceKey` preserves the `ABF_ACC_<account>_<magic>_initbal` shape driven by `InpMagic` (`RuntimePersist.mqh`); `test_state_keys.py`/`test_state_persistence.py` assert the `990012` key and its difference from the `990011` reference-key shape.
5. **Input contract exception is honest.** `tests/pure/test_inputs_contract.py` still enforces declaration count (88), names, types and order for all inputs and full fixture defaults for the other 87; for `InpMagic` it explicitly asserts fixture baseline `990011` and MQL5 literal `990012`, then continues. No validation was weakened elsewhere.
6. **Docs/specs/traceability.** `spec.md`/`plan.md`/`tasks.md` for features 004/005/007, `docs/open-questions.md` Q-013, `docs/adr/0002-module-layout.md`, `docs/verification/live-smoke-protocol.md`, `specs/state.json` owner decision and `specs/traceability.md` rows (FR-011, FR-016, FR-061-adjacent rows unchanged, FR-016, FR-ENV-002, SEC-004) are consistent: clone default `990012`; historical 1.0.0/1.0.1 `990011` evidence records are explicitly retained as historical. No current spec/doc claims the clone default remains `990011`.
7. **Limits/privacy.** Changed source files are 123 and 246 lines (<300); changed spec files are 39-77 lines (<150); new evidence record is 34 lines. New/changed docs are sanitized (account placeholder `<account>` only); no personal or license data introduced.

## Codebase Memory evidence and limitations

- The Codebase Memory MCP graph tools were **not accessible in this verifier session** (no graph tool interface exposed); I could not call `list_projects`, `index_status` or `check_index_coverage` live, so no fresh graph state is claimed here.
- Recorded implementer evidence in `docs/verification/clone-magic-990012-2026-12-22.md`: project `abf-expert` ready at generation `2026-12-22T07:56:31Z`, 3712 nodes / 8257 edges; coverage on `src/core/Inputs.mqh` and `src/panel/PanelLayout.mqh` returned `no_recorded_issue` / `freshness=not_tracked` / `read_source_and_reindex`; changed pure-test paths `no_recorded_issue` / `metadata_match`.
- Known limitations recorded: MQL5 parser limitation (source-read fallback used for all changed MQL5 paths), `docs/`, `scripts/`, `tools/` excluded, non-MQL5 `parse_partial` `.specify/scripts/powershell/common.ps1` unchanged.
- **Discrepancy (minor):** `specs/state.json` `environment`, `BOARD.md` and `docs/open-questions.md` still record the prior generation `2026-12-22T07:21:49Z` / 3659 nodes / 8115 edges, while the T-004-07 evidence records the post-refresh `2026-12-22T07:56:31Z` / 3712 / 8257.

## Gates reproduced locally (read-only)

| Gate | Result |
|---|---|
| `scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5` | `0 errors, 0 warnings` |
| Pure tests (`unittest discover -s tests/pure`) | Ran 167 tests, OK |
| Process tests (`unittest discover -s tests/process`) | Ran 23 tests, OK |
| `tests/parity/run_fixture_diff.py --self-test` | OK |
| `tests/parity/run_fixture_diff.py --all` | 14 pair(s), 0 diff(s) - PASS |
| `scripts/check_source_policy.py` | OK, 92 MQL5 file(s) scanned (all 88 inputs referenced) |
| `scripts/sync_constitution.py --check` | constitution mirror OK |
| `scripts/check_traceability.py --check` | traceability OK |
| `scripts/check_state.py` | state OK |
| `scripts/check_redaction.py --tree` | 404 files scanned, clean |
| `scripts/check_redaction.py --history` | Only the previously owner-accepted historical findings (Q-004 machine paths, Q-005 license-row text, Q-009 old image blobs); no new findings |
| `git diff --check e2ec218..4008ebd` | clean |
| Working tree after gates | clean (only this untracked report) |

## Findings

- **No blocking (critical/major) findings.**
- **M-1 (Minor, non-blocking, closure sync):** Post-audit closure metadata is not yet synced: release remains `1.0.1` (`VERSION`, `CHANGELOG.md`, `README.md`, `BOARD.md`, tag `v1.0.1`), `specs/state.json` has no PR #136/#137 `merged_prs` entries or fix/closure CI run links, and the graph generation/count discrepancy above exists. This is expected before the post-audit closure PR per the audit brief; sync all of it when closing the patch as `1.0.2` (state/board/README/CHANGELOG/VERSION/tag, PR/CI metadata, graph generation) after green closure CI per FR-PRC-017.
- **M-2 (Minor, non-blocking, process record):** T-004-07 spans 24 files versus the <=5-file task guideline; the semantic code change is two MQL5 lines plus matching fixture/tests/docs. Record the scope note in closure; no code defect.
- **O-1 (Informational residual):** Pre-existing `990011` clone globals are intentionally left untouched and no migration to `990012` keys is implemented, so a clone upgrading to `990012` starts a fresh account init/daily baseline. This follows directly from the owner-directed separation and is reflected in the evidence record; no mixing with the reference expert occurs.

## Live evidence honesty and residuals

- `docs/verification/clone-magic-990012-2026-12-22.md` is honestly labeled as **implementer live verification recorded; independent verification required before release closure**. It claims Inputs tab `InpMagic = 990012`, footer `Magic 990012`, account-scoped `990012` init key, and flat `0 positions / 0 orders` before/after reload without SET/CANCEL/trade actions. No account numbers, balances, tickets, license text or raw screenshots are tracked; raw captures remain local-only.
- I did not perform live MT5 operations; these runtime claims are accepted only as sanitized implementer evidence, supported by the static/source and automated contract results reproduced above.
- Residuals remain bounded/disclosed: reference `.ex5` unsupported by REA; historical 1.0.0/1.0.1 evidence retains `990011`; owner can still enter a custom `InpMagic`; no claim that existing foreign/reference orders or objects were touched.

## Verdict

**PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** for `4008ebd` (PR #137, T-004-07). The clone default and footer are `990012`, archived SRS/reference fixture remain `990011`, filters and state/account-init keys follow dynamic `InpMagic`, tests and all gates are green, and no sensitive data is exposed. No remediation is required beyond the standard post-audit closure sync (M-1) and optional scope note (M-2) when releasing `1.0.2`.
