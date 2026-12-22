# Spec 016 — Candle Timer and Key Levels overlays

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.4 (FR-049, FR-050), Appendix B.2; R-19/R-23/C089–C092/C099/C130/C131/C017/C018
- **Requirements (2):** FR-049, FR-050
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the Candle Timer overlay text above DD and the timeframe-gated Key Levels lines/labels across M1/H1/H4/D1 with captured styles/colors/merged labels.

## Scope
- `DDH_CTIMER` present with `Candle MM:SS` when ON, absent when OFF; per-second updates inferred/assumed.
- Key Levels: M1 none; live H1 four highs lines + four labels (archived C130/R-19 recorded old 5+5 including lows; superseded by live build6416); H4/D1 eight lines with merged labels/colors/styles unchanged from C017/C018 verified behavior; no ABFKA; D1/MN1 future transitions only D1 captured.

## Requirements
### **FR-049** Candle Timer
When ON add `DDH_CTIMER` (text e.g. `Candle 00:54`, at 1456,800) above the DD overlay (C090); remove when OFF (C091). Per-second update is inferred, not timed.
- **Source:** 002-C089–C091. **Status:** proven object/text / ASSUMED cadence.
- **Acceptance:** DDH_CTIMER present with Candle MM:SS text C090, absent C091

### **FR-050** Key Levels
Key Levels behavior is timeframe-gated and now captured at M1, H1, H4 and D1 (R-19):
- **M1:** no `ABFKL` objects at all (C092/C099; live M1 capture C003 also has none).
- **H1:** archived C130/R-19 H1 capture had five lines + five texts (including lows); live 2026-12-22 build6416 reference draws 4 high entries before London close and 5 entries after London close when the last London session low is below current price (PDH, NY H, Asia H, Lon H, Lon L; see live rule below), sorted by price descending; objects `ABFKL_L_0..n-1/T_0..n-1`. Archived row retained as historical superseded evidence.
- **H4/D1:** eight lines: `PMH`, `PWH`, `PDH` (same price as `Asia H` in the captured session), `Asia H`, `Lon H`, `NY H`, `PWL`, `PML`; labels collapse co-located levels (H4: `Asia H | PDH`, `Lon H | NY H`; D1 additionally shows the Asia/Lon/NY merged label). Month colour 9456261, week colour 11564591, PDH colour 31671, session colour 8222311; styles 1 for PDH and 2 for the others.
- The tooltip's previous day/week/month and last Asia/London/NY level families are therefore all represented on H4/D1; H1 uses its live dynamic 4/5-entry set. H4/D1 implementation retained prior C017/C018 behavior (live H4/D1 not re-exercised); exact D1/MN1 future transitions remain captured only for D1; M1 is a definite no-draw.
- **Source:** 002-C092/C099, C130/C131, live captures C017 (H4) and C018 (D1), 001-C001 tooltip, runtime evidence R-19. **Status:** proven (M1/H1/H4/D1 gating and week/month levels).
- **Acceptance:** M1 no ABFKL; live H1 8 or 10 objects `ABFKL_L_0..n-1/T_0..n-1` match live reference dynamic selection/sort/right-edge extension (archived C130 10-object row retained as historical superseded evidence in R-19); H4 eight lines/six labels and D1 eight lines/five labels match C017/C018; no `ABFKA`/unknown level prefix.

- **Live 2026-12-22 H1 rule (refined 18:40 and 20:57/21:00 captures):** reference draws PDH + last completed NY/Asia/London session highs, plus last London session low only when below current bid (4 entries before London close, 5 after); entries are sorted by price descending and assigned `ABFKL_L_0..n-1`/`ABFKL_T_0..n-1`; line t1 is the exact M15 extreme bar time; line/label t2 extends to the chart right margin computed as `floor(CHART_WIDTH_IN_BARS * CHART_SHIFT_SIZE / 100) - 1` chart-TF bars beyond the current chart bar (observed 20/9/35/35 samples); line tooltips `Previous day high  <price>`, `Last New York session high  <price>`, `Last Asia session high  <price>`, `Last London session high  <price>`, `Last London session low  <price>`; PDH solid 31671, others dashed 8222311; labels Segoe UI 8 anchor4 tooltip newline.

## Acceptance scenarios
1. Given CANDLE TIMER toggle, when ON/OFF, then `DDH_CTIMER` appears at captured position/text and disappears on OFF; seconds update each second.
2. Given Key Levels enabled on M1/H1/H4/D1, when drawn, then M1 has no ABFKL objects, live H1 has 8 or 10 objects matching live reference dynamic rule (old C130 10-object archived row superseded), H4/D1 match C017/C018 labels/colors/styles.

## Success criteria
- C089–C092/C130/C131/C017/C018/R-19 fixtures match; unresolved MN1/future D1 boundary recorded.

## Out of scope
- Session bands/countdown and Ichimoku (017); other chart tools.
- Claiming MN1 behavior or future D1 transitions not captured.

## Assumptions, residuals and verification notes
- Candle Timer per-second update is inferred, not timed in captures; text format `Candle MM:SS` exact.
- Key Levels levels/labels: live H1 dynamic PDH + last completed NY/Asia/London highs + London low below price (4 or 5 entries sorted price descending; t2 right-margin formula; cross-day high-side/london-low persistence edge bounded); archived R-19/C130 H1 five highs+lows record superseded; H4/D1 PMH/PWH/PDH/Asia H/Lon H/NY H/PWL/PML with co-located label merges (retained prior behavior, live H4/D1 not re-exercised); M1 none; MN1 uncaptured.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
