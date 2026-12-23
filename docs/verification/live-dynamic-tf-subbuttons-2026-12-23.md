# Live dynamic chart-TF sub-button labels and slot mapping - 2026-12-23

- **Status:** fixed and live-verified (owner report: timeframe buttons in front of the indicators change dynamically per chart timeframe; T-009-06, FR-035/FR-037).
- **Scope:** reference vs clone panel sub-button texts and slot/timeframe mapping for TLH/EMAH/FIBH/POCH/TFC rows on every tested MT5 chart timeframe.
- **Privacy:** only sanitized object names/texts/times/counts are recorded; raw screenshots and UI dumps remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** the timeframe buttons next to the indicator rows change dynamically on each chart timeframe in the reference expert; find the mapping and match it.

## Live-derived rule

- Standard ladder: `M1, M5, M15, M30, H1, H4, D1, W1` (period seconds 60, 300, 900, 1800, 3600, 14400, 86400, 604800).
- Floor the current chart TF to the highest ladder step with seconds <= chart period seconds; then show the **next four ladder TFs** on all five sub-button rows (TLH/EMAH/FIBH/POCH/TFC), replacing entries beyond W1 with `-`.
- Exotic MT5 periods floor to the same buckets: `M2/M3/M4 -> M1 floor`; `M6/M10/M12 -> M5`; `M20 -> M15`; `H2/H3 -> H1`; `H6/H8/H12 -> H4`; `MN1 -> W1` (all `-` sub-buttons).
- Slot mapping follows the displayed labels:
  - EMA/FIB/POC/Trendlines: internal slot 0 = current chart TF; internal sub-slots 1..4 = next four ladder TFs after the floor, valid only while ladder index <= 7.
  - Higher-TF candles `ABFTFC`: internal slots 0..3 = the same next four ladder TFs (no current-TF slot), valid only while ladder index <= 7.
  - Invalid `-` slots are no-ops.

## Reference live observations

- Reference labels were probed across 21 chart periods: `M1, M2, M3, M4, M5, M6, M10, M12, M15, M20, M30, H1, H2, H3, H4, H6, H8, H12, D1, W1, MN1`. Exact table: `docs/verification/evidence/R-39-dynamic-tf-subbuttons.tsv`.
- Examples observed on all five rows: M1/M2/M3/M4 -> `M5/M15/M30/H1`; M5/M6/M10/M12 -> `M15/M30/H1/H4`; M15/M20 -> `M30/H1/H4/D1`; M30 -> `H1/H4/D1/W1`; H1/H2/H3 -> `H4/D1/W1/-`; H4/H6/H8/H12 -> `D1/W1/-/-`; D1 -> `W1/-/-/-`; W1/MN1 -> `-/-/-/-`.
- **Click mapping proof (reference M10 chart):** clicking `EMAH0` (label M15) activated green 24535 and drew `ABFEMA_1_*` with 1015 segments and 15-minute transition times (`2026.12.21 06:45 -> 07:00 -> 07:15 ...`), labels `M15 20/60/100/200/400`. Clicking `EMAH3` (label H4) activated green 2954440 and drew `ABFEMA_4_*` with 85 segments / 4-hour transitions, labels `H4 20..400`. Clicking `TFC3` (label H4) drew 90 `ABFTFC_3_*` objects. Each second click restored the clean 691-object reference chart; no orders.

## Clone before fix

- `ToolNaming` special-cased only H1 (`H4/D1/W1/-`); every other chart TF fell back to the M1 labels `M5/M15/M30/H1`.
- On reference M5 the clone showed `M5/M15/M30/H1` instead of `M15/M30/H1/H4`; H4, D1, W1, MN1 and exotic chart TFs were also wrong/missing. Base panel labels were not refreshed with chart-TF changes before render.

## Fix

- `src/tools/ToolNaming.mqh`: added `ToolStandardTfIndexForChart` (floor by `PeriodSeconds` thresholds 300/900/1800/3600/14400/86400/604800), `ToolStandardTimeframeForIndex` (M1..W1 ladder), generalized `ToolSubSlotValid`/`ToolTfcSlotValid` and `ToolSlotTimeframeForChart`/`ToolTfcSlotTimeframeForChart` to the floor-index rule.
- `src/tools/ToolBase.mqh`: `ToolSubButtonLabels` now derives the next four ladder labels from the floor index and emits `-` beyond W1.
- `src/engine/RuntimePanelSync.mqh`: `RtSyncSubButtonLabels` also calls `PanelApplySubButtonLabels(g_rtPanelBase)` so later panel renders/collapse-expand keep the current chart-TF labels.
- Evidence: `docs/verification/evidence/R-39-dynamic-tf-subbuttons.tsv`; tests `tests/pure/test_tf_subbuttons.py`, `test_tool_naming.py`, `test_tool_engine.py`.

## Clone live verification after re-attach

- Clone label cycle across all 21 chart periods matched R-39 on all five rows (`EMAH/TLH/FIBH/POCH/TFC`); 21 of 21 chart TFs OK.
- Clean reloaded clone on M10: labels `M15/M30/H1/H4`; `EMAH0` active green 24535 drew `ABFEMA_1_*` 1015 objects with labels `M15 20/60/100/200/400` (matches reference M10 count/mapping); toggled off cleanly to 689 objects.
- M10 -> M15 chart switch (reference active while hidden clone changed; then clone active): labels `M30/H1/H4/D1`; `EMAH0` drew `ABFEMA_1_*` 765 objects / 153 M30 transitions starting `2026.12.18 04:30 -> 05:00 -> 05:30`, labels `M30 20..400`; `TFC3` (label D1) drew 90 `ABFTFC_3_*` objects; toggled off cleanly to 689.
- H4 clone: labels `D1/W1/-/-`; clicking invalid `EMAH3` and `TFC3` left states 0 and object count 689 (no-op). Collapsing and expanding CHART TOOLS removed/restored the sub-buttons with labels still `D1/W1/-/-`.
- Real UI chart-TF change via chart context `Timeframes`: clone M5 -> M15 updated labels to `M30/H1/H4/D1`; clicking `EMAH0` drew `ABFEMA_1_*` (770 objects at the live bar) and toggled off; UI restore to M5 restored labels `M15/M30/H1/H4` and 689 objects.
- **Final live state:** both charts `XAUUSD_l,M5`, light theme, tools off, all five rows `M15/M30/H1/H4`, clone 689 objects / reference 691 (intentional D-03 license-row removal), no tool objects left; MT5 API `0 positions / 0 orders`; no dialogs; raw captures local-only.

## Bounded notes

- Labels verified on all 21 tested MT5 chart timeframes; click slot mapping was spot-verified live on reference M10 and clone M10/M15 plus H4 invalid and prior H1 (- invalid) evidence, not clicked on every one of the 21 TFs. Active-tool behavior while switching chart timeframe was not re-exercised.
- Codebase Memory graph evidence: project `abf-expert`, generation `2026-12-23T09:47:59Z` (3896 nodes / 8838 edges); `check_index_coverage` over the 13 cited source/test/spec/evidence paths reported no recorded issue (MQL5/TSV paths not tracked by graph parser; direct source read fallback per FR-PRC-006).
