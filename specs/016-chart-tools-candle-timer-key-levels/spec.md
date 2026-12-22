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
- Key Levels: M1 none; H1 five lines/labels; H4/D1 eight lines with merged labels/colors/styles; no ABFKA; D1/MN1 future transitions only D1 captured.

## Requirements
### **FR-049** Candle Timer
When ON add `DDH_CTIMER` (text e.g. `Candle 00:54`, at 1456,800) above the DD overlay (C090); remove when OFF (C091). Per-second update is inferred, not timed.
- **Source:** 002-C089–C091. **Status:** proven object/text / ASSUMED cadence.
- **Acceptance:** DDH_CTIMER present with Candle MM:SS text C090, absent C091

### **FR-050** Key Levels
Key Levels behavior is timeframe-gated and now captured at M1, H1, H4 and D1 (R-19):
- **M1:** no `ABFKL` objects at all (C092/C099; live M1 capture C003 also has none).
- **H1:** five lines + five texts: `PDH`, `NY H`, `Lon H`, `Lon L`, `Asia L`; line 0 style 1 solid color 31671, lines 1–4 style 2 dashed color 8222311 (C130).
- **H4/D1:** eight lines: `PMH`, `PWH`, `PDH` (same price as `Asia H` in the captured session), `Asia H`, `Lon H`, `NY H`, `PWL`, `PML`; labels collapse co-located levels (H4: `Asia H | PDH`, `Lon H | NY H`; D1 additionally shows the Asia/Lon/NY merged label). Month colour 9456261, week colour 11564591, PDH colour 31671, session colour 8222311; styles 1 for PDH and 2 for the others.
- The tooltip's previous day/week/month and last Asia/London/NY level families are therefore all represented on H4/D1; H1 uses its smaller five-level set. Exact D1/MN1 future transitions remain captured only for D1; M1 is a definite no-draw.
- **Source:** 002-C092/C099, C130/C131, live captures C017 (H4) and C018 (D1), 001-C001 tooltip, runtime evidence R-19. **Status:** proven (M1/H1/H4/D1 gating and week/month levels).
- **Acceptance:** M1 no ABFKL; H1 ten objects/labels/styles match C130; H4 eight lines/six labels and D1 eight lines/five labels match C017/C018; no `ABFKA`/unknown level prefix.

- **Live 2026-12-23 H1 rule:** reference draws 4 lines + 4 labels (`ABFKL_L_0..3` / `ABFKL_T_0..3`) for highs only: PDH, Lon H, NY H, Asia H; line t1 is the exact M15 bar time of that high (prev-day PDH/London/NY, current-day Asia), line/label t2 extends 20 chart-TF bars beyond the current chart bar; line tooltips `Previous day high  <price>` etc with two spaces; labels Segoe UI 8 anchor4 tooltip newline. Lows are not drawn on this build.

## Acceptance scenarios
1. Given CANDLE TIMER toggle, when ON/OFF, then `DDH_CTIMER` appears at captured position/text and disappears on OFF; seconds update each second.
2. Given Key Levels enabled on M1/H1/H4/D1, when drawn, then M1 has no ABFKL objects, H1 has 10 objects matching C130, H4/D1 match C017/C018 labels/colors/styles.

## Success criteria
- C089–C092/C130/C131/C017/C018/R-19 fixtures match; unresolved MN1/future D1 boundary recorded.

## Out of scope
- Session bands/countdown and Ichimoku (017); other chart tools.
- Claiming MN1 behavior or future D1 transitions not captured.

## Assumptions, residuals and verification notes
- Candle Timer per-second update is inferred, not timed in captures; text format `Candle MM:SS` exact.
- Key Levels levels/labels per R-19: H1 PDH, NY H, Lon H, Lon L, Asia L; H4/D1 PMH/PWH/PDH/Asia H/Lon H/NY H/PWL/PML with co-located label merges; M1 none; MN1 uncaptured.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
