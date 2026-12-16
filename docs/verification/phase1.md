# Verification — Phase 1 / Feature 001 inputs contract (T-001-01, T-001-02)

- Date: 2026-12-16 · Feature: `001-reference-environment-and-inputs` · Tier: T3
- Merges: PR #10 `2b38ede` (inputs contract), PR #11 `4c5a30e` (verification/CI); feature 002 T-002-01 PR #12 `78e4861` (layout/budget ADR)
- Environment: Windows host; MetaEditor CLI on Windows (path not recorded); Python 3.14.5
- Reference environment per archived SRS: MT5 build 6380, LiteFinance, server `LiteFinance-MT5-Live`, symbol `XAUUSD_l`, M1 (no private account/license/balance data in tracked files).

## Codebase Memory check before structural edit (FR-PRC-004/005/006)

- Project `abf-expert` `index_status`: ready, indexed 2026-12-14T14:41:18Z, generation matches, 2 nodes/1 edge.
- `check_index_coverage` for `src/core/Inputs.mqh`, `src/core/Types.mqh`: `no_recorded_issue`, freshness `missing` (files absent before this task), source read/reindex advised; docs paths excluded subtree. MQL5 parser limitation recorded; STOP rule did not trigger.

## Commands and results

| Command / check | Result |
|---|---|
| `python -m unittest tests.pure.test_inputs_contract -v` | pass — 2 tests (SRS Appendix A ↔ fixture ↔ MQL5 declarations, 88 entries, order/defaults/types) |
| `python -m unittest discover -s tests/pure -p "test_*.py"` | pass — 2 tests |
| `python -m unittest discover -s tests/process -p "test_*.py"` | pass — 10 tests |
| MetaEditor CLI compile of temporary wrapper including `src/core/Inputs.mqh` | pass — log `Result: 0 errors, 0 warnings` (wrapper/log outside repo; not committed) |
| `python scripts/sync_constitution.py --check` | pass |
| `python scripts/check_traceability.py --check` | pass |
| `python scripts/check_state.py` | pass |
| `python scripts/check_redaction.py --tree` | pass — 146 files scanned clean |

## Acceptance evidence

- `src/core/Inputs.mqh` declares 88 inputs in SRS Appendix A order with exact names/defaults (MQL5 types inferred from preset literals and frozen in fixture).
- `tests/fixtures/inputs/asfound-inputs.json` contains sanitized names/defaults/order/types only; no preset file/account data.
- `tests/pure/test_inputs_contract.py` guards both contracts; environment metadata recorded in this file; redaction tree scan clean.
- CI workflow runs pure and process Python tests in addition to mirror/traceability/state/redaction gates.

## Quality foundation — T-002-02 source policy guard (2026-12-16)

- `python scripts/check_source_policy.py` — pass (1 MQL5 file scanned, clean tree)
- `python -m unittest tests.pure.test_policy_contract -v` — pass (5 tests: clean tree, planted DLL import, unauthorized URL, unauthorized WebRequest, allowlisted FfNews WebRequest, magic-zero order path)
- CI step `Source policy guard` added before pure/process tests; NFR-003 entry-test clause moved to T-005-04 in `specs/005-order-entry-modes/tasks.md` (plan refinement before implementation).

## Quality foundation — T-002-03 pure money/time math (2026-12-16)

- Added pure MQL5 modules `src/core/MoneyMath.mqh` (floor-to-step/clamp, sizing, RR live/quick arithmetic, partial close volume, DD %) and `src/core/TimeMath.mqh` (observed December offset conversion, DST close shift, countdown threshold/format/uncapped minutes).
- Added `tests/pure/test_money_math.py` (7 tests with derivation notes; synthetic example-safe values) and `tests/pure/README.md`.
- `python -m unittest tests.pure.test_money_math -v` — pass (7 tests); MetaEditor temp-wrapper compile of Inputs + MoneyMath + TimeMath — log `Result: 0 errors, 0 warnings`.
- Pure tests guard derived contracts only; fixture-parity remains the primary acceptance (FR-TST-001).

## Quality foundation — T-002-04 fixture-parity harness (2026-12-16)

- Added `tests/parity/tolerances.py`, `tests/parity/run_fixture_diff.py`, `tests/fixtures/README.md`; wired self-test and `--all` into CI fixture-parity step.
- `python tests/parity/run_fixture_diff.py --self-test` — pass (names/types/times/styles exact, price within 1 tick, price beyond 1 tick fails, countdown masked, other text exact).
- `python tests/parity/run_fixture_diff.py --all` — 0 fixture pairs committed yet (honest message, exit 0); per-feature directories `tests/fixtures/parity/<NNN>/` will populate as features implement.
- `python tests/parity/run_fixture_diff.py --feature 003` — accepts feature selector, reports 0 pairs currently.

## Quality foundation — T-002-06 redaction gate closure (2026-12-16)

- Tree scan `python scripts/check_redaction.py --tree` pass; history scan detects the known owner-accepted historical license-row text finding (`Q-005`) and records it honestly; gitleaks history scan 0 leaks; pre-existing path hygiene note Q-004 recorded.
- Process test `test_redaction_tree_and_history_gate_evidence` guards these evidence links (SEC-001, SEC-003).

## Quality foundation — T-002-07 single-network / own-positions policy (2026-12-16)

- Extended `scripts/check_source_policy.py`: all order/position mutation APIs (`OrderSend*`, `OrderOpen/Close/Modify/Delete`, `PositionOpen/Close/ClosePartial/Modify`) are restricted to `src/entry/OrderGateway.mqh`; gateway is the single magic/own-position filter gate per ADR-0002.
- Added planted `direct-trade-api` contract test in `tests/pure/test_policy_contract.py`; single URL/WebRequest tests remain green.
- `python scripts/check_source_policy.py` — pass (3 MQL5 files); policy tests 6 pass.

## Quality foundation — T-002-08 MetaEditor compile gate (2026-12-16)

- Added `scripts/compile_mql5.ps1` (requires `METAEDITOR` or default MetaTrader 5 install on Windows; parses `Result: X errors, Y warnings`; fails unless 0/0) and CI conditional step when `METAEDITOR` is configured; hosted runners without MetaEditor print an honest skip/limitation message.
- Local verification with temporary MQL5 wrappers: valid Inputs+MoneyMath+TimeMath wrapper log `Result: 0 errors, 0 warnings` -> script exit 0; intentional broken source fails gate (nonzero exit, log errors >0). Temporary files/logs stay outside repo (`build/` ignored).
- OPS-001 release qualification still requires running the gate on a MetaEditor-equipped Windows host for final `src/ABFExpert.mq5`.

## Quality foundation — T-002-09 full CI gate wiring (2026-12-16)

- CI workflow runs constitution mirror, traceability `--check`, state check, source policy, MetaEditor compile step when `METAEDITOR` configured, pure/process unit tests, redaction tree scan, fixture-parity self-test and `--all` on every push/PR.
- `python -m unittest tests.process.test_phase0_gates` — pass (15 tests after adding full-gate assertion); feature 002 tasks 01–09 complete.

## Feature 003 — T-003-01 R-36 panel layout data (2026-12-16)

- Copied sanitized R-36 fixture to `tests/fixtures/panel/R-36-layout.tsv` (139 surviving panel + DD objects; no license objects).
- Added `src/panel/PanelLayout.mqh` (`PanelObject`, `PanelLayoutCount`, `AddPanelObject`, `BuildPanelLayout`) encoding all 139 rows; MQL5 `color` keyword avoided via `textColor`/`bgColor` field names; MetaEditor temp-wrapper compile `Result: 0 errors, 0 warnings`.
- `python -m unittest tests.pure.test_panel_layout -v` — pass (2 tests: Appendix B -> R-36 transform/coords exact, 139/139 MQL5 rows match fixture exactly).
- R-36 remains owner-decision-derived, not reference-observed post-removal; contact-sheet release gate still pending.
- Source policy guard found the observed `ABF_TELEGRAM_TAG` UI label URL (`https://t.me/abf_expert`); policy now allowlists it as a non-network UI literal alongside the FR-054 WebRequest URL and tests it.

## Feature 003 — T-003-02…T-003-08 panel implementation (2026-12-16)

- Added MQL5 modules: `src/core/State.mqh` (D-10 key helpers), `src/panel/PanelControls.mqh` (type mapping/render/delete), `src/panel/PanelSections.mqh` (section classifier + collapse shifts sum 592 → BG 193), `src/panel/PanelFrame.mqh` (state, zoom ladder, hide/show 4 headers, section/ALL toggles, title drag, persistence) and `src/panel/FreeScroll.mqh` (scale fix max/min + auto-scroll policy).
- Added 7 pure contract test files (`test_panel_render/sections/zoom/visibility/geometry/state_keys/free_scroll.py`) and copied `tests/fixtures/panel/R-17-zoom-levels.tsv`; total pure tests now 32 pass.
- MetaEditor temp-wrapper compile of Inputs + State + PanelFrame + FreeScroll: `Result: 0 errors, 0 warnings`; source policy scans 9 MQL5 files clean.
- Evidence limit: tests are derived MQL5/contract checks and compile only; the MT5 runtime clone dump diff for C001/C004–C024/C098/C108 and visual contact sheet (FR-TST-001/FR-PRC-016) still require an MT5 capture run and are recorded as pending release-gate evidence, not claimed as parity-proven. R-36 level-0 BG remains 312×785 (owner-derived); zoom ladder function returns R-17 reference values 312×800→…→170×436 with restore/no-op clamped.

## Feature 004 — T-004-01…T-004-06 sizing/input modules (2026-12-16)

- Added MQL5 modules `src/entry/Sizing.mqh` (mode labels, raw edit accept/display, parsed action lots, LOT ±0.01 stepper floor, armed non-redraw rule, signed USD formatting), `InputBoxes.mqh` (SL/TP ±10 steppers, nonpositive fallback to InpDefaultSL/TP, RR ±0.5 stepper + QR=0 fallback InpQuickDefaultR), `RiskWarning.mqh` (threshold >=, exact four-line MessageBox Yes/No text, no Alert/journal) and `OrderMeta.mqh` (magic InpMagic 990011, last-4 suffix, Market/PendBuy/Quick/PendSell comments, empty close comment).
- Added 6 pure contract test files (`test_sizing/sizing_inputs/sl_tp_inputs/rr_input/risk_warning/order_meta.py`); total pure tests now 44 pass.
- MetaEditor temp-wrapper compile of all entry/input modules: `Result: 0 errors, 0 warnings`; source policy scans 13 MQL5 files clean.
- Evidence limit: contract/compile evidence only; live MT5 fixture traces C134/C136/C138/C150/C160/R-08/R-13/R-16/R-32 and actual UI edit/dialog execution remain pending release-gate capture evidence.

## Feature 005 — T-005-01…T-005-06 entry modes/gateway modules (2026-12-16)

- Added `src/core/Log.mqh` (verbatim order-failure/cancel/validation templates) and `src/entry/{LineSetup,EntryModes,OrderGateway}.mqh` (pending/market price setup, toggle removal, live R:R, DIR toggle, centralized trade submission via `OrderSend` with magic/comment, failure Alert+journal, CANCEL filter by symbol + magic 990011).
- Added 3 pure contract test files (`test_line_setup.py`, `test_retcode_templates.py`, `test_cancel_filter.py`) covering FR-012/013/014/015/016/017 and NFR-003; total pure tests now 51 pass.
- MetaEditor temp-wrapper compile of entry/gateway modules: `Result: 0 errors, 0 warnings`; source policy scans 17 MQL5 files clean (trade APIs only inside `OrderGateway.mqh`).
- Evidence limit: contract/compile only; runtime fixture traces C134–C145/C162/C163/C166/R-01/R-02/R-10 and broker execution/Alert behavior remain pending MT5 release-gate capture evidence. Pending order type uses SRS FR-015 wording (STOP orders).

## Feature 006 — T-006-01…T-006-05 live R:R and scalp modules (2026-12-16)

- Added `src/entry/RrControls.mqh` (live BUY/SELL R:R, lock toggle/persist/retarget/clear, locked new-setup TP, InpShowLiveRR label visibility/name) and `src/entry/ScalpDrag.mqh` (min-pixel threshold, spread-cost TP formula, QR=0 fallback, one-shot auto-off, resting entry/SL line drag, comment passthrough); extended `OrderGateway.mqh` with `OrderGatewayModifyPending`.
- Added 5 pure contract test files (`test_rr_controls/quick_rr/live_rr_visibility/scalp_tp/resting_pending.py`); total pure tests 56 pass; MetaEditor wrapper compile 0/0; source policy scans 19 MQL5 files clean.
- Evidence limit: contract/compile only; runtime fixture captures C112/C113/C134/C135/C139/C162/C163/C186/C189/R-02/R-03/R-11/R-32 and actual drag gestures remain pending MT5 release-gate capture evidence.

## Feature 007 handoff

- Exit management implementation and verification evidence moved to `docs/verification/phase2.md` (T-007-01…08).

## Not tested / limitations

- No live trading, screenshot journal, fixture-parity harness or UI automation yet (later features).
- Fixture-parity primary acceptance (FR-TST-001) awaits `tests/parity/run_fixture_diff.py`; strategy tester not an oracle (R-09).
- MQL5 input types were inferred from preset literal forms (SRS only fixes names/defaults/order); type mapping is recorded in the fixture.
- No independent verifier review recorded yet for product parity (FR-PRC-016); self-tests prove internal contract only.
