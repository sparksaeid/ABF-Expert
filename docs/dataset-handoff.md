# Dataset Handoff — for SRS drafting (Claude / any model)

This document packages the evidence dataset collected from the licensed
reference expert so an SRS can be written from it without re-observing
the reference. It is the input contract for the SRS step of the rebuild
plan (see `docs/capture-protocol.md`).

## Where the data lives

| Copy | Location (this machine) | Use |
|---|---|---|
| Private vault (raw) | `D:\SF\Projects\ABF-Expert-Evidence\` | Canonical evidence. Contains screenshots with the license row and trade-history label objects. **Never publish as-is.** |
| Redacted copy | `D:\SF\Projects\ABF-Expert-Evidence-Redacted\` | Shareable with external models. Produced by `tools/capture/Redact-Dataset.ps1`: drops all `autotrade*` rows (30,027 dropped), replaces license texts with `<redacted>`, skips all `.png` screenshots. Verified clean. |

Vault layout:

- `CAP-20261210-001\` — Phase A (panel inventory), captures C001–C024,
  `presets\CAP-20261210-asfound.set` (attach-time inputs, SHA-256 in its
  `manifest.json`), `manifest.json`.
- `CAP-20261210-002\` — Phase B defaults (C025–C108), input variations
  (C109–C122), Phase C themes/news/screenshot attempts (C123–C132),
  `manifest.json` (108 captures, per-file SHA-256, safety notes).

Per capture: `*_objects.csv` (every chart object: name, type, anchors,
times/prices, colors, fonts, text, tooltip, state), `*_bars_<TF>.csv`
(5000 bars for M1/M5/M15/M30/H1 at capture time), `*_chartinfo.txt`
(build, symbol, visible range, positions/orders counts, chart colors),
`*_chart.png` (private vault only). Toggle experiments are pairs of
captures; the diff between consecutive dumps isolates each tool's objects.

## What is proven (safe to spec) vs open

Proven by captures (cite capture IDs in the SRS):

- Panel geometry/tooltips/states at zoom steps 312x800, 284x727, 256x654;
  section collapse (contents deleted, heights recorded), OBJECTS,
  HIDE/SHOW PANEL, KEYS/SOUND/FREE toggles, panel drag.
- Trade-panel *state* (no trading captures yet — Phase D is separate).
- Per-tool object families and naming schemes: `ABFTL_` (trendlines with
  touch counts), `ABFEMA_<tf>_<period>_<seg>` (segment-drawn EMA),
  `ABFFIB_<tf>_L/T/LEG`, `ABFPOC_`, `ABFTFC_` (candles B/L/U triplets),
  `FVGQS_MT5_` (FVG), `ABFIFVG_`, `ABFSTR_` (shared BOS/CHOCH pool),
  `FM_OB_MT5_` (order blocks with MID/TEXT/ZONE), `PP_RSIDIV_BULL_`,
  `ABFZ_` (supply/demand), `DDH_CTIMER` (candle timer in the DD overlay),
  `ABFKL_` (key levels, H1), `PP_SESS_` (session rectangles),
  `ABFICH_` (Ichimoku segments), `PP_NEWS_` (news lines/texts).
- Input variations for EMA/Fibonacci/Candles/POC/Trendlines/Sessions/
  Ichimoku (one changed input each, before/after pairs).
- TV Dark / TV Light chart color sets (exact `CHART_COLOR_*` values in
  chartinfo of C123/C124; the terminal default equals TV Light).
- FF News endpoint: `https://nfs.faireconomy.media/ff_calendar_thisweek.json`
  (from the expert's own journal; fetch succeeded after allowlisting:
  23 events plotted). Failed fetches retry every ~5 minutes, error 4014.
- Reference quirks: fresh attach restores panel state from terminal
  globals (not compiled defaults); panel objects are *not* deleted on
  expert removal; OBJECTS visibility is session-only and resets to
  visible on restart; bottom-row tool toggles lag synthetic clicks by
  one cycle (long mouse holds required); PROFIT LIMIT latches LOCKED
  for the day once triggered and re-alerts on threshold re-crossings.

Open / not captured (must be `OPEN-xxx` in the SRS, never invented):

- All trading behavior (Phase D protocol amendment required; needs owner
  present and a clean test account/window).
- SCREENSHOT button file output (4 synthetic clicks produced no file;
  retry with a manual click).
- KEY LEVELS objects on M1 (none drawn; H1 capture exists, C130).
- Context variations (other symbols/timeframes) for FVG/IFVG/BOS/CHOCH/
  OB/RSI/SUPPLY-DEMAND/CANDLE TIMER.
- Robot sound: trigger moments only; assets are inside the EX5
  (owner-declared exception, see protocol section 9).
- License row: removed by design in the clone (owner decision); all
  other panel geometry is captured exactly.

## Rules for writing the SRS from this dataset

1. Every functional requirement cites at least one capture ID
   (`CAP-20261210-001-C###` / `CAP-20261210-002-C###`).
2. Anything not in the captures is an `OPEN-xxx` question — do not fill
   thresholds, grades, or algorithms from "standard" definitions.
3. Algorithm rules must be stated as hypotheses over the bars CSVs of
   the cited captures (e.g. "FVG object `FVGQS_MT5_R_11` spans bars X–Y
   in C075_M5 bars"), with counterexamples called out.
4. Keep the SRS modular (one chapter per area) and split it into Spec
   Kit feature specs afterwards; do not merge evidence into the SRS.
5. Implementation acceptance per feature is a machine diff of clone
   objects vs the golden capture dumps (same bars), verified by someone
   other than the implementer.

## Reproducing / extending the dataset

- Capture tool: `tools/capture/` (dump core + one-shot script + timer
  EA). Redeploy `.ex5` to `MQL5\Scripts\AbfCapture\` after recompiling.
- Protocol + safety gates: `docs/capture-protocol.md`.
- Session summaries: `docs/capture-log.md`.
- Redacted copy regeneration: `powershell -File tools\capture\Redact-Dataset.ps1`.
