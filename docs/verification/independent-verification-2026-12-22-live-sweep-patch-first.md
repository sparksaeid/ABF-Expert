# Independent verification audit - live-parity sweep patch (PRs #140-#150) - 2026-12-22

- **Verdict:** **FAIL / NOT QUALIFIED FOR PATCH RELEASE CLOSURE** (blocking consistency/evidence conflicts B-1 and B-2; all automated gates are green).
- **Audited revision:** `main` at `91d72ee` (merge of PR #150), diff `v1.0.2..91d72ee`, 61 changed files (26 MQL5 source, 11 pure-test, specs/plan/tasks/state/traceability, `BOARD.md`, `CHANGELOG.md`, and `docs/verification/live-parity-sweep-2026-12-22.md`). PR #139 is the prior 1.0.2 closure sync; PRs #140-#150 are the live-parity fixes.
- **Verifier role / read-only statement:** Independent non-implementer verifier. No source, test, spec, state, release file, tag or branch was modified; no live MT5/terminal action was performed. The only file created by the verifier is this report. Sanitized report only: no account numbers, balances, tickets, license text/countdowns, credentials, machine paths or raw captures. No sensitive data was found in the changed files.
- **Working-tree note:** The tree was clean at audit start. During the audit an external/concurrent (non-verifier) edit appeared in `docs/verification/live-parity-sweep-2026-12-22.md`, appending BOS/CHoCH/RSI, Order Block residual, final live state and 1-px caveat sections (83 -> 95 lines). This report audits HEAD `91d72ee` plus that observed working-tree evidence text; it was not reverted or edited by the verifier. Standard closure metadata is expected to be synced after audit (state tasks/PRs/CI/graph counts/version/tag) and was not treated as a blocking defect.

## Gates reproduced (read-only, on `91d72ee` working tree)

| Gate | Result |
|---|---|
| `scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5` | **0 errors, 0 warnings** |
| `python -m unittest discover -s tests/pure -p "test_*.py"` | **167 tests, OK** |
| `python -m unittest discover -s tests/process -p "test_*.py"` | **23 tests, OK** |
| `tests/parity/run_fixture_diff.py --self-test` / `--all` | self-test OK; **14 pair(s), 0 diff(s)** |
| `scripts/check_source_policy.py` | **OK (92 MQL5 files scanned)** |
| `scripts/sync_constitution.py --check` | **OK (mirror)** |
| `scripts/check_traceability.py --check` | **OK** |
| `scripts/check_state.py` | **OK** |
| `scripts/check_redaction.py --tree` | **406 files scanned, clean** |
| `scripts/check_redaction.py --history` (extra) | Only previously accepted Q-004/Q-005/Q-009 findings; no new findings |
| `git diff --check v1.0.2..HEAD` | clean |

Line limits: all changed spec artifacts are <150 lines (max 108); changed source is <300 lines except **`src/engine/ToolEngineRsiSd.mqh` = exactly 300 lines** (see N-4). Pure tests were not weakened: changes update expected values/tokens for the new live behavior; no test file was deleted. However, most pure tests remain static token-presence checks rather than executable MQL5 logic tests (N-5).

## Codebase Memory evidence and limitations

- Tools were accessible in this session. `list_projects`/`index_status` confirm project `abf-expert` at the audited checkout, branch `main`, status `ready`. Generation moved during the audit from `2026-12-22T16:50:52Z` (3751 nodes / 8387 edges) to `2026-12-22T18:14:33Z` (3764 nodes / 8425 edges), apparently a concurrent refresh; `generation_matches=true`, recording complete.
- `check_index_coverage` on all 35 changed source/test paths (both pages, `path_offset` 0 and 20): all `no_recorded_issue`; changed MQL5 paths report freshness `not_tracked` / `read_source_and_reindex`; changed pure-test paths report `metadata_match`. Per the tool caveat, clean coverage is best-effort, not proof of completeness.
- Limitations: MQL5 symbols are not exposed by the graph parser (`search_graph` returned 0 hits for the new MQL5 function names such as `ToolTrendlineBetter`, `RtIchimokuShiftedTime`, `ToolSubButtonLabels`, `FfNewsParseDate`); `docs/`, `scripts/`, `tools/` are excluded by design; non-MQL5 `parse_partial` `.specify/scripts/powershell/common.ps1` lines 421/425 remains recorded. All changed source/tests/specs were therefore read directly (FR-PRC-006 source fallback).
- `specs/state.json` still records the older generation `2026-12-22T07:56:31Z` / 3712 / 8257; expected to be synced in closure.

## Blocking findings

### B-1 - Fibonacci zone change conflicts with owner Q-007 disposition and committed live reference fixture
- `src/engine/ToolEngine.mqh` now draws `ABFFIB_<slot>_ZONE` between level indices 4 and 5 (0.618-0.786 prices) for all timeframes; `specs/010-chart-tools-levels/spec.md` new live rule line 37 says this live H1/H4 observation "supersedes" the earlier 25x zone capture; tests were changed to token-check the new formula.
- However `specs/state.json` (`owner_decisions.q007_fibonacci_zone`), `docs/open-questions.md` Q-007, and `specs/010-chart-tools-levels/spec.md` lines 67 and 70 still record the owner disposition that live build6410 zone `leg_end + (leg_start - leg_end) * InpFibExtendBars` (25x default) is authoritative for `1.0.0` and that the 0.786 corner was historical. The spec now contradicts itself.
- The committed golden parity fixture `tests/fixtures/parity/010/fibo_m1_live.expected.json` (live R12 reference capture per `docs/verification/fixture-provenance.tsv`, "R12 live exact 16 objects (levels/legs/zone)") records `ABFFIB_0_ZONE` price1 `3712.79992` and price2 `4113.64`, exactly the 25x extension (`3702.64 + (3719.08 - 3702.64) * 25`), while the new code would render the 0.786 level `3715.56184` (and a different end time). `run_fixture_diff.py --all` only diffs the frozen expected/actual JSON pair, so its green result does not exercise the changed runtime and masks this divergence.
- Required before closure: reconcile the conflicting live reference evidence (e.g., confirm whether reference behavior differs by timeframe/build/input, or re-capture M1) and record the resolution/Q-007 update explicitly; update `specs/state.json`, `docs/open-questions.md`, and the older contradictory spec lines; explicitly update or retire the affected golden expectation rather than silently superseding it.

### B-2 - H1 Key Levels live behavior contradicts existing spec acceptance/R-19 evidence and spec remains internally inconsistent
- `src/tools/KeyLevelsData.mqh` and `src/engine/ToolEngineOverlay.mqh` now draw 4 H1 lines + 4 labels (`ABFKL_L_0..3`/`ABFKL_T_0..3`, highs only: PDH/Lon H/NY H/Asia H), matching the newly added live rule in `specs/016-chart-tools-candle-timer-key-levels/spec.md` line 31 (8 objects).
- The same spec still states H1 has five lines + five texts including lows (Scope line 14, FR-050 lines 23-29, Acceptance line 29) and `H1 has 10 objects matching C130` / `H1 ten objects` in acceptance scenarios; `docs/verification/evidence/R-19-keylevels-h4.tsv` still records H1 C130 as 5 lines + 5 texts. The old and new live observations are not reconciled or recorded as a build/evidence discrepancy, and the test was changed to expect 4/4 rather than resolving R-19.
- Side effects on H4/D1 were not live-verified in this sweep but changed: Asia high is now computed from the current day rather than previous day, and line/label `t2` changed to `current chart bar + 20 * PeriodSeconds(PERIOD_CURRENT)` (with H4/D1 labels at `t2 - 86400`), replacing the previous fixed +2 days. Spec acceptance still references only old C017/C018 behavior. Update the spec/acceptance/R-19 record with the supersession/discrepancy and verify or explicitly bound the H4/D1 side effects.

## Non-blocking findings (recommended before closure)

- **N-1 - FIB/POC end-time wording is wrong in spec/plan/tasks.** `specs/010-chart-tools-levels/spec.md` lines 37 and 42, `plan.md` line 47, and T-010-07 Goal/Acceptance say FIB/POC `time2` equals current chart bar time (`iTime(PERIOD_CURRENT,0)`), while the code and live record use current chart bar + `InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT)` (25 chart-TF bars, e.g. 18:00 -> next day 19:00). Correct the wording. Several added spec/plan lines say "Live 2026-12-23" although the sweep/evidence/tasks are dated 2026-12-22.
- **N-2 - Stale 011/014 spec/plan text.** `specs/011-chart-tools-fvg-ifvg/spec.md` line 20 and `plan.md` still say M1-only/minutes, and spec line 45 still presents `original-candidate age<=260 bars` as part of the current IFVG filter even though `ToolEngineFvg.mqh` removed that filter (T-011-05). `specs/014-chart-tools-supply-demand/spec.md`/`plan.md` still state "all eight TF slots" without noting the live >=chart-TF filter context. Clarify current vs historical fixture text.
- **N-3 - Invalid H1 `-` button active state guard misses the actual panel sync path.** The new guard was added to `RtSlotButtonActive` in `src/engine/RuntimeTools.mqh`, but `RtSyncPanelButtons` calls `RtToolActive` in `src/engine/RuntimePanelSync.mqh`, which returns raw `RtSlotGet(family, slot)` without `ToolSubSlotValid`/`ToolTfcSlotValid`. A persisted true slot key for an invalid H1 slot (e.g., `emah3`/`fibh3`/`poch3`/`tlh3` or `tfc3`, possible from earlier M1/1.0.2 state) can highlight the `-` button active with role color while toggling is a no-op, leaving it stuck active (objects are not drawn by `RtRefreshMultiToolSlots`). Route `RtToolActive` through the validity guard.
- **N-4 - Source line limit violation.** `src/engine/ToolEngineRsiSd.mqh` is exactly 300 lines (299 at `v1.0.2`), one over the strict `<300` source rule; `tests/pure/test_tool_engine.py` uses `assertLessEqual(..., 300)`, masking it. Compact below 300 and tighten the assertion.
- **N-5 - Verification/overclaim wording.** The live fit for the new 198-bar window / 1x wick validity / higher-anchor1 tie-break covered five H1-H4-W1 lines; the spec still labels it the "Fixture-verified rule (R-25)" reproducing 50/50 M1 rows, and no executable test replays the new algorithm against R-25 or the M1 EMA seeding change ("M1 fixture behavior remains compatible" is asserted without replay). `EmaHistoryBars = sourceBars + 1609` is calibrated to the observed terminal history depth (1910 H1 bars) and is not listed in `tests/parity/bounded_residuals.json`; record it as a bounded snapshot-specific residual or qualify the claim.
- **N-6 - Process/task metadata.** Several new tasks list files not changed in the diff (e.g., `tests/pure/test_sd_rules.py`, `tests/pure/test_news_cache.py`, `test_poc_bins.py`) and span far more than the recommended <=5 files; note scope in closure like prior audits. Expected closure sync still needed for new task done states, PRs #139-#150/CI, live-sweep evidence link, graph generation/counts, and release version/tag metadata.

## Honest residual notes and evidence honesty

- The live-parity record honestly marks itself as owner-authorized black-box comparison with raw captures/dumps local-only and uncommitted, and does not claim separate independent MT5 re-execution. This verifier did not perform live MT5 operations; live claims are accepted only as sanitized implementer evidence supported by static/source checks.
- Bounded residuals are stated honestly and are not parity-claimed: FVG D/C/S component proxies, FVG residual display filter (extra clone zones), DASH nearest-distance/xsize, IFVG width/preTouch/wick/proxy-score/retest display filter (reference Dec10 H1 zones still excluded), OB score/grade/selection (reference raw scores vs clone bounded proxies; checked, not fixed), EMA forming-bar tick timing, Sessions Bid-movement delta, and the 1-px `DDH_CTIMER`/DDH reference offset vs the owner R-36 layout fixture plus reference panel/license-row/z-order legacy differences. These disclosures are appropriately bounded rather than overclaimed.
- The blocking issues above are not bounded residuals: FIB zone and Key Levels H1 are claimed exact live parity while contradicting committed reference evidence/owner disposition/spec acceptance.

## Verdict

**FAIL / NOT QUALIFIED FOR PATCH RELEASE CLOSURE** on `91d72ee`: all automated gates are green and the live-parity code changes are largely coherent, but B-1 (FIB zone vs owner Q-007/state/spec and committed live reference fixture) and B-2 (H1 Key Levels vs spec acceptance/R-19 evidence, plus unverified H4/D1 side effects) must be reconciled and the non-blocking documentation/guard/line-limit items addressed before release closure.
