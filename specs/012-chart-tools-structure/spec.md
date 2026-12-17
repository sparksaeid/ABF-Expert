# Spec 012 — BOS / CHoCH structure tool

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §9.3 (FR-045), Appendix B.2; R-20/C079–C082/C001 tooltips
- **Requirements (1):** FR-045
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Implements the shared BOS/CHoCH object pool with fixture-verified pivot/break/trend-state rules and exact styles/texts/indices.

## Scope
- Shared `ABFSTR_L_<i>` line + `ABFSTR_T_<i>` text pool with chronological indices; strict ±5 fractal pivot start; first M1 close through pivot; BOS/CHoCH running trend state; exact style/width/color/text case.

## Requirements
### **FR-045** BOS / CHoCH
Shared pool `ABFSTR_L_<i>` + `ABFSTR_T_<i>` (text `BOS` or `CHoCH`, exact mixed case). C079 BOS: indices {0,2,4,7,9,11,13,14,15}, line style 1, width 1, color 4536050. C081 CHoCH: disjoint set {1,3,5,6,8,10,12,16,17}, style 0, width 2, color 8493320. The pool is partitioned by index but **not by index parity**.
- **Definitions (tooltips, normative):** BOS — price *closes* beyond the last real swing high (uptrend) / low (downtrend), trend continues. CHoCH — price closes beyond the protected low (uptrend) / high (downtrend), trend changing.
- **Fixture-verified rules (R-20):** every one of the 18 C079/C081 lines starts at a strict ±5-bar fractal pivot (also ±3); the line ends at the first M1 bar whose close crosses that pivot price; direction is bullish for a close above the pivot high / bearish for a close below the pivot low. The BOS/CHoCH type matches running trend state across all 18 chronological indices: BOS continues the current trend, CHoCH flips it; at the start of this capture pool the running trend is bearish (index 0 is BOS bearish). Index assignment is chronological 0…17 across both styles.
- **Stateful protected-swing closure (live capture004/005/R6/R8/R9/R10/R11/R12B):** strict left-2/right-5 fractal pivots; in trend bull, BOS breaks the highest pending swing high since the prior event and CHoCH breaks the protected low; in trend bear, BOS breaks the lowest pending swing low and CHoCH breaks the protected high. The protected opposite extreme is the raw extreme over the previous event's leg `[selected pivot bar .. break bar]` inclusive (earliest bar on ties); pending swings clear on every event. A fresh rolling window's first event is classified BOS and seeds trend/protection state without being rendered; subsequent events are rendered without a pivot-age cutoff. Processing uses 685 closed bars (exact constant bracket 683–686 across all seven live captures). CHoCH text font is Segoe UI Semibold 9 (BOS 8); trend lines/text use background drawing (`OBJPROP_BACK=true`). This reproduces all 24 capture004, 11 capture005, 9 R6, 9 R8, 9 R9, 7 R10, 14 R11 and 19 R12B reference events (lines, texts, tooltips, geometry and styles) exactly. R10 exposed the required left-2 warmup; R11 disproved the earlier pivot-age<675 display interpretation (the hidden seed pivot had age 670 while R9/nonR display age 671/672 events), proving the hidden oldest event is the window seed.
- **Source:** 002-C079–C082, 001-C001 tooltips, runtime evidence R-20, live captures 004/005/R6/R8. **Status:** proven on captured events (objects/definitions, stateful protected-swing selection and exact rendering; lookback constants bracketed by captures).
- **Acceptance:** BOS/CHoCH objects, exact text case, fonts, styles and colors match C079/C081 and live captures; all 18 R-20 lines plus 24/11/9/9 live events match pivot start, first-close break, protected-swing selection, direction and trend sequence.

## Acceptance scenarios
1. Given frozen M1 bars for C079/C081, when structure draws, then 18 lines match chronological index set, pivot starts, first-close break ends, directions and BOS/CHoCH labels/style split.
2. Given toggle-off, when tool cleans up, then only `ABFSTR_*` objects delete and baseline returns.

## Success criteria
- C079/C081 objects and R-20 18/18 rules match; live capture004/005/R6/R8 structure event pools match exactly; lookback bracket recorded as evidence boundary.

## Out of scope
- Other price-action tools (011/013–015).
- Claiming behavior before observed pool start beyond documented initial trend boundary.

## Assumptions, residuals and verification notes
- Initial trend at old R-20 pool start is bearish; fresh-window first event is BOS in its break direction; indices chronological across displayed events only (older state-seeding events do not consume indices).
- Definitions from tooltips are normative: BOS closes beyond last real swing, CHoCH closes beyond protected swing; exact mixed-case labels `BOS`/`CHoCH`; CHoCH font size 9 vs BOS 8 per live reference.
- Lookback process window exact constant lies in 683–686 bars (implementation 685); the first window event seeds state without display and subsequent events render without a pivot-age cutoff; matches all captured events across eight live captures.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
