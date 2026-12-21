# Independent re-audit (second pass) - 2026-12-22

- Status: **REJECT / NOT QUALIFIED for `1.0.0` release closure** on audited commit `990050c`.
- Verifier role: independent non-implementer read-only audit (second fresh pass); no code edits, commits, tags or live operations performed by verifier.
- Release remains `unreleased`; no `VERSION` and no `v1.0.0` tag at audit time.
- Graph evidence: Codebase Memory project `abf-expert`, generation `2026-12-21T22:01:37Z`, 2173 nodes/5120 edges, ready; MQL5 parser limitation applies; changed paths checked for coverage and inspected directly.

## Gates reproduced on `990050c`

- MetaEditor compile: 0 errors / 0 warnings.
- Pure tests: 167 passed. Process tests: 23 passed.
- Fixture parity: self-test OK; 14 pairs, 0 diffs.
- Source policy clean (90 MQL5 files); constitution/traceability/state OK; redaction tree clean (394 files); history scan only accepted Q-004/Q-005/Q-009 findings.
- Line limits: max source 299 lines (<300); max spec artifact 143 lines (<150).
- CI runs recorded for #120-#127 verified; main run `50910600145` for `990050c` succeeded.

## Previous findings disposition

- R-1 core wiring present and live record internally consistent; remaining concerns folded into B-1/B-3/minor notes.
- R-2 substantially implemented but not formally closed; see B-2/B-3/M-1.
- R-3 resolved (FF News init retry ordering + test).
- R-4 resolved (real-newline tooltips across panel/KEYS/setup-zone/FVG + rendered-semantics tests).
- Non-blocking cleanup: AutoClose `appct`/`acpct` split fixed; README history wording and Q-011 comment fixed; state metadata missing PR #128/main CI; tautologies remain (M-2); stale docs remain (minor); residual honesty improved.

## Blocking findings

### B-1 - `InpLockSLAfterEntry` fails open when stop loss is removed

`src/entry/TradeLabels.mqh` returned `true` from `TradeSlMoveAllowed` for `newSl <= 0` and `RuntimeTradeTrack.mqh` skipped enforcement when `currentSl <= 0`, so removing an existing SL bypassed the closest-only lock. Fix required: treat removal of an existing tracked SL as disallowed and restore prior SL, with regression test (`oldSl > 0`, `newSl = 0`).

### B-2 - `InpTFStyle=0/2` alternate TF row non-functional and tooltip strings unsupported by tracked evidence

`PanelLayout.mqh` replaced the TFC row with `PPUI_BTN_TF0..4` and added vertical-close tooltip strings not recorded in any tracked fixture/evidence; runtime only toggled a flag/color and persisted it without drawing/refreshing/deleting lines. Fix required: implement draw/cleanup behavior (or formally bound with owner acceptance and remove unsupported tooltip claims), add tracked evidence for strings/layout, and test actual draw/delete behavior.

### B-3 - Unproven R-2 input semantics shipped without formal bounded/owner-accepted closure

New assumptions not directly observed in reference evidence and not formally recorded as bounded/accepted under SRS 16.3:
- non-zero `InpCommissionPerLot` conversion (`RiskFree.mqh`);
- `InpEMALabels` box/end-label gating (`Ema.mqh`, `ToolEngineEma.mqh`);
- custom `InpHotkeys` CSV mapping (`Hotkeys.mqh`);
- `InpQuickSnapPx` rounding law (`ScalpDrag.mqh`);
- dark-theme `InpLineSoftPct` blend (`SetupStyle.mqh`);
- >1 trade plural wording (`DrawdownOverlay.mqh`).
Fix: live-verify or formally record and owner-accept bounded non-parity closure in `specs/state.json`, `tests/parity/bounded_residuals.json` and `docs/open-questions.md`; docs must not imply exact parity.

## Major findings

### M-1 - `InpRRBasis=0` wrong for MARKET setups

MARKET mode has `setup.entry = 0.0`, so geometric basis computed `|TP|/|-SL|` instead of configured risk/reward. Fix: use actual market arming reference price for MARKET geometric basis; add test.

### M-2 - Tautological and mainly static/token-level tests

`tests/pure/test_state_persistence.py` still had literal-to-identical-literal assertions (including the new lines replacing the flagged tautology); `test_dd_overlay_text.py` added four more literal-to-same-literal assertions; `test_panel_input_options.py` compared list literals to identical lists. Replace tautologies with checks that fail on behavior changes, especially money/risk and input semantics; strengthen coverage for new paths and label cleanup.

## Minor findings

- Pending labels refresh/cleanup relied on next tick after CANCEL or pending modify; call label refresh explicitly.
- `specs/state.json` one merge behind (PR #128 and main CI `50910600145` absent; `next_action` still named `d2db924`).
- Matrix overstated live `InpTradeOkSec` threshold coverage: live record only showed below-threshold `DDH_OPEN`, not `ok` transition.
- Stale docs: `docs/open-questions.md` provenance still said Codebase Memory indexed 2026-12-14 with 2 nodes/1 edge; `docs/verification/phase2.md` still said history redaction gate needs later owner decision; `tfl0..4` keys absent from state suffix taxonomy/test or spec artifacts.

## Live evidence/residual assessment

Live remediation record consistent with source for claims made; implementer-run with local-only raw captures. Disclosed residuals mostly honest; disclosures do not cover B-1/B-2/B-3/M-1.

## Remediation after this audit

- PR #129 fixes B-1, B-2 (tracked `R-31-tfstyle-row.tsv` evidence + TF close-line draw/delete runtime + tests), B-3 (`Q-012` bounded closure in `bounded_residuals.json`/open-questions/state), M-1 (MARKET `refEntry`), M-2 (tautology replacement/stronger runtime contract tests), and minor cleanup (explicit label refresh, state suffix taxonomy `tfl0..4`, stale docs, matrix wording, state metadata). Fresh independent re-audit is required; this second-pass report remains REJECT until a new PASS is issued.
