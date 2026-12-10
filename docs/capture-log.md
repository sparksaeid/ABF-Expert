# Capture Log

Sanitized session summaries. Raw captures live in the private evidence
vault outside Git (`ABF-Expert-Evidence\`); nothing here contains account,
balance, ticket, or license data.

## CAP-CALIB-20261210 — calibration smoke test (2026-12-10)

Goal: prove the capture pipeline end to end (dump script -> object CSV ->
GUI click -> verification dump) before any formal Phase A capture.

- Environment as found: MT5 build 6380, chart `XAUUSD_l` M1, terminal
  maximized 1920x1080 @ 100% DPI. Navigator / Market Watch / Toolbox were
  visible and many chart tabs were open (freeze deviations, see below).
- Reference expert already attached; panel state as persisted from prior
  use (not a fresh default preset). One automated-feature toggle
  (PROFIT LIMIT) was armed in the panel; no positions were open, so it
  stayed inert.
- Baseline dump via `AbfCaptureScript`: 376 chart objects, plus bar CSVs
  (5000 bars x M1/M5/M15/M30/H1), chartinfo and chart screenshot.
  `chartinfo`: terminal_trade_allowed=1, account_trade_allowed=1,
  positions_total=0, orders_total=0.
- Panel geometry sample (dump): `PPUI_BG` at (-1, 8) size 312x800;
  OBJECTS button `ABF_OBJ_BTN` at (175, 10) size 66x24. All button
  geometries and tooltips are in the dump's `tooltip`/`text` columns.
- Calibration click: OBJECTS button center at screen (417, 92), derived
  from chart-window rect (197, 41, 1733x880) plus panel offset estimated
  from `PPUI_BG`. Result verified by dump diff: only the OBJECTS row
  changed (color/state), plus the license-countdown text rolling over one
  minute. Positions/orders remained 0. Clicked again to restore.
- Evidence: 16 files in private vault `CAP-CALIB-20261210\`
  (`CAP-CALIB-baseline\`, `CAP-CALIB-after-objects1\`).

Deviations from the frozen environment (protocol section 3), to fix before
the formal Phase A baseline: side panels visible, extra chart tabs open,
panel state not reset to the default preset, AlgoTrading was already ON as
found (formal sessions must record and gate this explicitly, section 6).

Result: capture + GUI automation loop proven. Formal Phase A (frozen
environment, default preset) is next.
