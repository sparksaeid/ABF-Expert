# Spec 017 — Sessions bands/countdown and Ichimoku overlays

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.4 (FR-051, FR-052), Appendix B.2; R-21/R-23/R-24/C102–C105/C119–C122/C032–C044
- **Requirements (2):** FR-051, FR-052
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements session shading/countdown (server/DST/time conversion) and full Ichimoku lines/cloud displacement/opacity/spans/chikou/options with 74-row variant evidence.

## Scope
- Sessions: 39 full-height bands day offsets -3..+9, Tokyo/London/NY colors, DST/local inputs/open-close shifts, countdown `DDH_SESS` threshold/two-space format/per-second/uncapped minutes.
- Ichimoku: Tenkan/Kijun/cloud A/B displaced forward by Kijun, cloud opacity blend, span/chikou layer toggles, periods/bars/colors, exact object counts and hide flags.

## Requirements
### **FR-051** Sessions
Full-height shaded rectangles `PP_SESS_<dayOffset>_<0..2>` for Tokyo/London/New York from the hour inputs (`InpSessionStyle=0`, `InpSessionCountdown=true`, `InpSessionLocalDST=true`). Bands: 13 server days offsets ?3..+9 (39 rectangles), colors Tokyo16441037/London14216395/NY12903162. With `InpSessionLocalDST=true` (December, server UTC+2): Tokyo02:00?11:00, London10:00?19:00, NY15:00?next00:00; `InpSessionLocalDST=false` moves closes one hour earlier (02?10,10?18,15?23) while opens unchanged. `InpTokyoOpen` 9?7 shifts Tokyo open 02:00?00:00 (C119/C120); SESSIONS OFF removes all39.
- **Countdown (R-23):** when `InpSessionCountdown=true` and session remaining minutes ? `InpSessionCountdownMin` (default5), a `DDH_SESS` text type102 (Segoe UI Semibold 9, color16742697, x1440 above Daily DD) shows `<Session> closes in  MM:SS` with **two spaces** after `in`; minutes are not capped at two digits (`London closes in  209:35` C026), seconds update once per second; default min5 hides at ~73min, min600 shows at73:20, min70 hides at73:xx while min80 shows at72:17; `InpSessionCountdown=false` removes `DDH_SESS` while keeping39 bands.
- **Live countdown sync (2026-12-23, owner Q-016/ADR-0005):** remaining time uses full server seconds (`closeMinutes*60 - serverNowSeconds`, +86400 wrap); `DDH_SESS` is visible only when enabled and `0 < remainingSeconds <= InpSessionCountdownMin*60`; `RtRuntimeTimer` updates text every second and deletes `DDH_SESS` when no session qualifies so it stays hidden until the next session's final window; format `<Session> closes in  MM:SS` unchanged.
- **Acceptance:** 39 bands offsets -3..+9 colors; InpSessionLocalDST=false closes one hour earlier; countdown text/format/threshold/per-second updates match R-23; seconds visibly tick down in the final window and the label disappears at 0/when outside until next session; live evidence recorded.
- **Source:** 002-C104/C105, C119/C120, C026?C029, C040?C044, preset, runtime evidence R-23 + `R-23-sessions-countdown.tsv` (47 rows). **Status:** proven.

### **FR-052** Ichimoku
Default values (`InpIchiTenkan=9`, `InpIchiKijun=26`, `InpIchiSenkouB=52`, `InpIchiBars=150`) draw `ABFICH_T_*` and `ABFICH_K_*` lines (150 segments each, points ending at latest M1 bar; p=(highest high+lowest low)/2 over respective period), `ABFICH_CA_*`/`ABFICH_CB_*` cloud lines (count `Bars+Kijun`; displaced forward by Kijun: displayed p(t)=raw span(t?K); A=(Tenkan+Kijun)/2, B=SenkouB; CA holds A(t),B(t), CB holds A(t),B(t+1); cloud colors = round(alpha*input+(1-alpha)*background) per channel in MT5 COLORREF order with alpha=IchiCloudOpacity/100 against current chart background; equality sign excluded when rounded equal). `InpIchiShowSpans=true` adds A/B lines (176 default; 76 at Bars50) colored exact `InpIchiColBull/Bear`; `InpIchiShowChikou=true` adds `H` line of `close(t+K)` (124 default=Bars?K; 24 at Bars50) colored `InpIchiColChikou`; current forming bar can differ by a tick from later exported close. `InpIchiDShowTenkan/ShowKijun/ShowCloud=false` suppress families; `InpIchiTenkan=20` updates T; Kijun30/SenkouB60 updates K/A/B; custom colors exact (C034). `R-24-ichimoku-variants.tsv` (74 rows; malformed fixture C102 CB rows with seconds excluded) reproduces default 652 objects and all variations.
- **Acceptance:** C102 652 objects and C121 Tenkan change match; non-default spans/chikou/hide/period/opacity/colors match R-24.
- **Live 2026-12-17 cloud-crossing/color evidence:** across 7 default live captures (R6/R7/R10/nonR/capture004/001/003; 2,464 CA/CB objects) all CA/CB geometry matched exactly when a CB segment whose raw `aSpanA-aSpanB` and `bSpanA-bSpanB` have opposite signs uses the intra-segment A/B intersection `(tCross,pCross)` as anchor0 with second-rounded offset, followed by anchors `(tb,bSpanA)` and `(tb,bSpanB)` (39 crossing segments reproduced exact second-bearing times and prices); cloud color tie-break uses the other endpoint when the primary span difference is exactly zero, defaulting to bull when both differences are zero (0/2,464 color mismatches). The six second-bearing C102 CB rows previously excluded as malformed are consistent with this crossing construction; archived R-24 rows remain as recorded.
- **Live 2026-12-22 H1 cloud-displacement rule:** reference cloud timestamps (`ta`/`tb`, object names and CB split header) are displaced by `IchimokuKijunPeriod` **bars** using the loaded bar timeline (`bars[index+kijun].time`), extrapolating past the latest bar with `periodSec`; they are not shifted by calendar seconds. Clone before fix added `kijun*periodSec` calendar seconds, shifting source bars across the weekend daily breaks into impossible weekend times and mismatching names/times/prices/colors for 96 cloud objects.
- **Live session sentinel geometry:** across 7 live captures reference `PP_SESS` rectangles center on the live Bid at toggle time with half-span `1000*(Bid+1)` (`price1=1001*Bid+1000`, `price2=-(999*Bid+1000)`); clone now uses this formula, leaving only snapshot-price delta covered by the existing full-height tolerance.
- **Live R12 validation:** after the cloud-crossing/tie-break fix, R12 matched 652/652 Ichimoku objects exactly; session bands changed only by snapshot Bid (`price1` delta 10.01 = 0.01*1001 on the 3710 price).
- **Source:** 002-C102/C103, C121/C122, C032?C035, preset, runtime evidence R-21/R-24. **Status:** proven.

## Acceptance scenarios
1. Given session inputs, when bands render/update, then 39 bands/colors, DST shift, Tokyo open shift and countdown threshold/format/per-second match R-23 47-row TSV and captures.
2. Given Ichimoku inputs/variants, when rendered, then default 652 objects and 74 R-24 variant rows match, cloud blend equals `round(alpha*input+(1-alpha)*background)` per channel, spans/chikou/hide options exact.

## Success criteria
- R-23 and R-24 TSVs pass; R-21 color role pairs applied; malformed C102 CB fixture rows excluded per R-24 note.

## Out of scope
- Theme palettes beyond Ichimoku role colors (018); other tools.
- Inventing behavior for malformed fixture C102 CB rows excluded by R-24.

## Assumptions, residuals and verification notes
- Session time conversion uses server time + DST flag: Tokyo 02:00–11:00, London 10:00–19:00, NY 15:00–next 00:00 with default local DST true; false shifts closes one hour earlier; Tokyo open input shifts observed 9→7.
- Ichimoku cloud displacement forward by Kijun and display equality rounded equals; malformed fixture C102 CB rows with seconds excluded per R-24.
- Countdown minutes not capped at two digits; `DDH_SESS` text has two spaces after `in`; per-second updates; default min5 hides ~73min.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
