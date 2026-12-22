# Independent verification re-audit - live-parity sweep remediation (PR #151) - 2026-12-22

- **Verdict:** **FAIL / NOT QUALIFIED FOR PATCH RELEASE CLOSURE (documentation reconciliation residuals only)**. Blocking behavior findings B-1 and B-2 from the first audit are resolved and all automated gates are green, but required documentation fixes N-1/N-2 remain incomplete (spec/plan still contain stale time2, H1 5-line and 2026-12-23 text).
- **Audited revision:** `main` at `2dc0a1a` (merge of PR #151 remediation over `91d72ee`; base tag `v1.0.2`), working tree clean. Remaining release `1.0.3` closure metadata (VERSION/CHANGELOG/BOARD/README/state release, tag, PR/CI/graph counts) is still at `1.0.2` and expected to be synced after audit per prior audit convention, not treated as a blocking defect.
- **Verifier role / read-only statement:** Independent non-implementer re-auditor. No source, test, spec, state, VERSION, CHANGELOG, BOARD, README, tag or branch was modified; no live MT5 action was performed. The only file created is this sanitized report. No account numbers, balances, tickets, license data, credentials or machine paths are included; no sensitive data was found.

## Gates reproduced (read-only, on `2dc0a1a`)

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
| `scripts/check_redaction.py --tree` | **clean (407 files before this report; report rerun clean)** |
| `git diff --check v1.0.2..HEAD` | **clean** |

Line limits: all changed spec artifacts are <150 lines (max 108); all changed source is <300 lines, `src/engine/ToolEngineRsiSd.mqh` now 299 lines. No test weakening: only `tests/pure/test_key_levels.py` (R-19 row count 4→5 for the added live row) and `tests/pure/test_tool_engine.py` (tightened `assertLessEqual(..., 300)` to `assertLess(..., 300)`) changed; no test deleted, 167/23 counts unchanged. The FIB expected/actual fixture pair was updated explicitly with a provenance note (not silently) and the static diff still does not execute runtime.

## Verification of first-audit findings

- **B-1 RESOLVED:** `src/engine/ToolEngine.mqh` draws the FIB zone between level indices 4/5 (0.618/0.786). `tests/fixtures/parity/010/fibo_m1_live.expected.json` and `.actual.json` now record zone price2 `3715.56184` (0.786 level; price1 `3712.79992`), `docs/verification/fixture-provenance.tsv` records the explicit supersession note, and `specs/state.json` q007, `docs/open-questions.md` Q-007 and `specs/010-chart-tools-levels/spec.md` older lines reconcile the live build6416 0.618-0.786 override for 1.0.3 against historical 1.0.0 25x behavior. Residual note: live build6416 was observed on H1/H4 only; M1 was not recaptured, and the historical M1 R12 expectation was rewritten in place rather than retired.
- **B-2 RESOLVED (with documentation residual below):** H1 Key Levels code/spec/evidence agree on 4 lines + 4 labels (highs only); `docs/verification/evidence/R-19-keylevels-h4.tsv` retains archived C130 5+5 and appends `LIVE-20261222` 4+4 row; spec scope/acceptance/assumptions reconciled. H4/D1 branch in `src/engine/ToolEngineOverlay.mqh` is restored to the `v1.0.2`/C017/C018 logic (previous-day Asia high, `t1`/`t2`/label times, Arial 9) and live H4/D1 non-reexercise is explicitly bounded in spec 016, state/open-questions and `tests/parity/bounded_residuals.json`.
- **N-3 RESOLVED:** `RtToolActive` in `src/engine/RuntimePanelSync.mqh` now gates `RtSlotGet` on `ToolTfcSlotValid`/`ToolSubSlotValid`; `RtSlotButtonActive` and `RtToggleMultiToolButton` guards remain present.
- **N-4 RESOLVED:** `src/engine/ToolEngineRsiSd.mqh` is 299 lines (<300) and the test assertion is strict `<300`.
- **N-5 RESOLVED (bounded):** `tests/parity/bounded_residuals.json` now includes `ema_history_warmup`, `trendlines.live_2026_12_22_rule` (explicitly a five-line live fit, not an R-25 M1 replay) and `key_levels_live_h1_override`; `docs/open-questions.md` adds EMA warmup and Key Levels H1 override rows and qualifies Q-006. Minor wording residual: spec 010 FR-039 still places the live 198-bar rule inside the "Fixture-verified rule (R-25)" bullet, though the bounded residual file qualifies it.
- **N-6 PENDING CLOSURE SYNC (non-blocking per prior convention):** new task statuses are done, but `specs/state.json` still records release `1.0.2`, no PR #139-#151/CI/live-sweep/graph metadata, `VERSION` is `1.0.2`, no `v1.0.3` tag exists, and CHANGELOG/BOARD/README have no 1.0.3 entry. Expected standard closure sync after audit.

## Remaining findings (documentation reconciliation incomplete; blocking to closure checklist)

1. **R-1 - N-1 time2 wording only partially fixed.** `specs/010-chart-tools-levels/spec.md` line 42 (FR-042 POC) still says line/label `time2` equals current chart bar time (`iTime(PERIOD_CURRENT,0)`), "not a future bar offset", while `src/engine/ToolEngine.mqh` sets `tFuture = iTime(PERIOD_CURRENT,0) + InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT)` and live sweep Finding 3 records POC time2 current bar + 25 chart-TF bars. `specs/010-chart-tools-levels/plan.md` line 47 still says "FIB/POC: lines/labels/zone end at current chart bar time" (wrong for FIB and self-contradictory with its later POC + InpFibExtendBars clause). T-010-07 was corrected.
2. **R-2 - N-1/N-2 date and stale 016/014 text only partially fixed.** `specs/016-chart-tools-candle-timer-key-levels/plan.md` line 38 still says "Live 2026-12-23 H1 Key Levels"; line 10 still states "H1 five lines/labels" while the live appended line says 4 highs. `specs/016-chart-tools-candle-timer-key-levels/spec.md` line 25 still states "H1: five lines + five texts ... (C130)" unqualified as current behavior, contradicting Scope line 14 and live rule line 31 (4+4). `specs/014-chart-tools-supply-demand/plan.md` line 6 and risk line still say all-eight-slot rendering/8-TF loop without inline current-vs-historical qualification, although the appended live >=chart-TF rule and spec 014 clarification exist. Spec 011 stale M1-only/minutes and age<=260 text is fixed.

## Codebase Memory and evidence limitations

- Per re-audit instruction, no MCP/Codebase Memory calls were made. `specs/state.json` still records Codebase Memory generation `2026-12-22T07:56:31Z` / 3712 nodes / 8257 edges, stale relative to audited HEAD; graph evidence was therefore not relied upon. Documented limitations remain: MQL5 parser limitation and excluded `docs/`, `tools/`, `scripts/`; all changed source/tests/specs/evidence were read directly.
- Live evidence is accepted only as sanitized implementer black-box evidence (`docs/verification/live-parity-sweep-2026-12-22.md`) with raw captures local-only/uncommitted; this verifier did not re-execute MT5. Bounded residuals remain bounded and are not parity-claimed: FVG/IFVG D/C/S/display filters/DASH, OB score/grade/selection, EMA warmup depth dependency, trendline five-line live fit, Key Levels H1 override/H4-D1 non-reexercise, sessions bid delta, and the 1-px DDH/CTIMER fixture-vs-live offset.

## Verdict

**FAIL / NOT QUALIFIED FOR PATCH RELEASE CLOSURE** on `2dc0a1a`: B-1/B-2 code/evidence reconciliations and N-3/N-4/N-5 fixes are verified and all gates are green, but the required spec/plan cleanup for N-1/N-2 is incomplete (R-1/R-2). Correct the listed spec/plan lines before release closure.
