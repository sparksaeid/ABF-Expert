# Live parity sweep - 2026-12-22 (black-box reference vs clone)

- Method: owner-authorized black-box comparison with the licensed reference expert and clone running side-by-side on two `XAUUSD_l,H1` charts in the same terminal. The reference expert is the primary oracle; pre-existing fixtures/evidence are only supporting references. Both panes are queried via local diagnostic object dumps/screenshots kept outside Git; only sanitized observations and fixes are recorded here.
- Safety/privacy: clone default magic `990012`; reference preset magic `990011` never traded/touched by clone; no account number, balance, initial-balance value, ticket, license text/countdown, credential, raw log or machine path recorded. Raw captures/screenshots remain local and uncommitted.

## Finding 1 - H1 sub-button labels and chart-aware timeframe mapping (T-009-05)

- Live reference (H1 chart, scale 110): all five multi-TF rows show `H4 / D1 / W1 / -` (TLH, EMAH, FIBH, POCH, TFC), not the Appendix B static `M5/M15/M30/H1`.
- Clicking reference `EMAH0` activates H4 (`ABFEMA_1_*`, active text H4, bg role color 24535); `EMAH1` activates D1 (`ABFEMA_2_*`, bg 13107360); `EMAH3` `-` changes neither state nor objects. Reference `TFC0..2` draw H4/D1/W1 as `ABFTFC_0..2`; `TFC3` `-` is a no-op.
- Clone before fix: labels `M5/M15/M30/H1`; H1 sub-slots mapped to M5/M15/M30/H1; `-` slot could activate and draw H1. Fixed by `ToolNaming` chart-TF-aware mapping/validity, `PanelApplySubButtonLabels`/`RtSyncSubButtonLabels`, and invalid-slot guards in `RuntimeTools`/`ToolEngineSlots`/`RtRefreshMultiToolSlots`.
- Clone live after fix (re-attached): all five rows show `H4/D1/W1/-`; `EMAH0` active H4 bg 24535 with `ABFEMA_1_*`; `EMAH1` active D1 bg 13107360 with `ABFEMA_2_*`; `EMAH3` and `TFC3` no-op; `TFC0` draws 90 objects as `ABFTFC_0_*`. Compile 0/0; targeted tests and gates green.
- Residual/new observation queued for next task: reference higher-TF EMA draws only higher-TF bars overlapping the chart-TF `InpEMABars` window and prefixes higher-TF end labels with the timeframe (e.g. `H4 20`, `D1 20`), while clone still draws 300 target-TF bars and labels `20`. Tracked as next finding rather than mixed into T-009-05.
