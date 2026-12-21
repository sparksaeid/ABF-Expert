# Independent re-audit - 2026-12-22

- Status: **REJECT / NOT QUALIFIED for `v1.0.0`** on audited commit `666224a`.
- Verifier role: independent non-implementer read-only audit (not the implementer; no code changes made by the verifier).
- Scope: fresh independent review after remediation PRs #104-#120, covering SRS 16.3 qualification evidence, runtime wiring, tests/tooltips/state and redaction/status gates.
- Release remains `unreleased`; no `VERSION` and no `v1.0.0` tag. This report is historical audit evidence; remediation after it is recorded in `specs/state.json` and `docs/verification/live-remediation-2026-12-22.md`; a fresh independent re-audit is required before release.

## Verified in this audit (accepted prior findings)

- Redaction/tree/manifest gates clean, manifest/image rules active; Q-004/Q-005/Q-009 historical deviations owner-accepted; history scan reports only those accepted findings.
- FR-TST-003 clean isolated smoke and owner-presence waiver Q-010 recorded; earlier clean smoke and many live runtime scenarios recorded and accepted as evidence.
- Automated gates reproduced on `666224a`: MetaEditor compile 0 errors / 0 warnings; 152 pure + 23 process tests; 14 fixture pairs / 0 diffs; source policy 85 MQL5 files; traceability/state/constitution/redaction tree clean; all source files <300 lines.

## Blocking findings (must be fixed before another qualification audit)

### R-1 - FR-019 / FR-020 / FR-021 runtime wiring absent

- `src/entry/ScalpDrag.mqh` helpers (`ScalpDragAccepted`, `ScalpTpPrice`, `ScalpActionRr`, `ScalpArmShouldTurnOff`, `ScalpDragBlockedByRiskLocks`) had no runtime callers and no chart press/drag/release event handling; no `ABF-Quick#<suffix>` pending order path, one-shot auto-off or FR-033 lock refusal from scalp drag.
- Resting scalp pending modify path was absent: `OrderGatewayModifyPending` and `RestingEntryLineDrag` / `RestingSlLineDrag` / `RestingPendingComment` had no runtime callers; no draggable resting pending entry/SL lines and cleanup.
- Open-trade labels were absent: no runtime drawing/update/cleanup for `PP_RTXT_RR_<ticket>`, `PP_RTXT_SL_<ticket>` / `_H`, `PP_RTXT_TP_<ticket>`; `InpShowLiveRR` and `InpShowTradeSLTP` were unused; open-trade DD expanded lines (`DDH_OPEN` / `DDH_FLOAT`) and `InpTradeOkSec` behavior were absent.
- Live-completion/matrix text overstated SCALP status as complete and omitted FR-019 / FR-021 verification state.

### R-2 - 20 documented inputs were unused

Unused input declarations (no references outside `Inputs.mqh`): `InpShowLiveRR`, `InpEMALabels`, `InpTFStyle`, `InpLineSoftPct`, `InpSLTPDotted`, `InpLineColEntry`, `InpLineColSL`, `InpLineColTP`, `InpLineWidth`, `InpRRBasis`, `InpCommissionPerLot`, `InpHotkeys`, `InpIconButtons`, `InpTradeOkSec`, `InpFontScalePct`, `InpLineFontSize`, `InpShowTradeSLTP`, `InpQuickSnapPx`, `InpQuickMinPx`, `InpLockSLAfterEntry`.

Documented SRS/R-31/R-32 semantics were absent, including TFStyle row replacement, RRBasis fixed/live label, line soft-color/explicit colors/dotted/width/font, LockSLAfterEntry closest-only behavior, TradeOkSec open/floating DD lines, quick drag thresholds/snap, EMA labels, commission cost, hotkey input mapping and icon/font-scale behavior.

### R-3 - FF News init retry state erased

`src/engine/Runtime.mqh` called `RtFetchAndPlotNews()` during `RtRuntimeInit()` and then unconditionally reset `g_rtNewsLastFetch=0` / `g_rtNewsRetryPending=false`, erasing a failed initial fetch timestamp and pending retry. Ordering fix and regression test required.

### R-4 - Tooltip newline encoding wrong

`src/panel/PanelLayout.mqh` escaped tooltip strings and `HotkeyKeysTooltip` in `src/diag/Hotkeys.mqh` used `\\n` (rendering literal backslash-n) instead of MQL5 newline escapes; test compared raw escaped fixture text through `ast.literal_eval` and missed the mismatch. Screenshot tooltip backslash and setup-zone/FVG newline literals had the same class of defect. Fix encoding and test actual rendered semantics; recheck FR-001/FR-057 claims.

## Non-blocking audit notes

- `src/exit/AutoClose.mqh` used key `acpct` in load/save while runtime partial percent uses `appct` and AUTO-CLOSE DD uses `acpct` (R-05 evidence: `appct` partial %, `acpct` DD limit %).
- `tests/pure/test_state_persistence.py` line 21 was a tautological assertion (`"ABF_PANELSCALE"=="ABF_PANELSCALE"`).
- `specs/state.json` did not record PR #120 / main CI run `50897606487`, and its history-redaction detail retained a stale sentence claiming an owner SEC-003 decision was still required before 1.0.0.
- `README.md` described the history scan as reporting only Q-005, omitting accepted Q-004/Q-009 findings.
- `src/panel/PanelFrame.mqh` Q-011 comment still said the reference used a "different 90..0 scale encoding"; recorded truth is shared baseline `ABF_PANELSCALE=90.0000` with the exact reference zoom trigger unproven.
- Owner acceptance was not explicitly recorded for the new AutoClose level-2 controlled-test residual and higher-TF trendline same-tick snapshot/label limits.

## Remediation record (after this audit)

- PR #121: R-3 news init reset ordering + regression test.
- PR #122: R-4 real-newline tooltip encoding in panel, KEYS, setup zones and FVG + rendered-semantics tests.
- PR #123: R-1/R-2 open-trade/pending labels, expanded DD open/floating lines and SL lock tracking/enforcement.
- PR #124: R-1 scalp drag gesture, FR-033 lock refusal, resting pending line modify and cleanup.
- PR #125: R-2 setup line colors/softness/dotted/width/font, RR basis and commission cost.
- PR #126: R-2 hotkey CSV mapping, icon buttons, TFStyle row, EMA labels and bounded font-scale input.
- PR #127: AutoClose `appct` key, state-test/comment cleanup and all-88-inputs reference guard.
- Fresh live remediation evidence and updated gates are in `docs/verification/live-remediation-2026-12-22.md`;
  this report remains REJECT until a fresh independent non-implementer re-audit issues PASS.
