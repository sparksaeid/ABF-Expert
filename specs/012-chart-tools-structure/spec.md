# Spec 012 — BOS / CHoCH structure tool

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `a90ca609c2af6baf401bc50bab66dae367b298b9d9a5f0e0d1b1df6acac7377d`; archived verbatim from `docs/product/SRS.md`)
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
- **Source:** 002-C079–C082, 001-C001 tooltips, runtime evidence R-20. **Status:** proven (objects/definitions + fixture-verified swing/break/type/index rules; initial trend carry-in is bearish at the observed pool start).
- **Acceptance:** BOS/CHoCH objects, exact text case and style/width/colors match C079/C081; all 18 lines match ±5 pivot start, first-close break bar, direction and BOS/CHoCH trend-state sequence in R-20.

## Acceptance scenarios
1. Given frozen M1 bars for C079/C081, when structure draws, then 18 lines match chronological index set, pivot starts, first-close break ends, directions and BOS/CHoCH labels/style split.
2. Given toggle-off, when tool cleans up, then only `ABFSTR_*` objects delete and baseline returns.

## Success criteria
- C079/C081 objects and R-20 18/18 rules match; initial pool trend bearish at observed start recorded as evidence boundary.

## Out of scope
- Other price-action tools (011/013–015).
- Claiming behavior before observed pool start beyond documented initial trend boundary.

## Assumptions, residuals and verification notes
- Initial trend at observed pool start is bearish; type flips on CHoCH and continues on BOS per R-20; indices chronological 0..17 across both styles (not parity partition).
- Definitions from tooltips are normative: BOS closes beyond last real swing, CHoCH closes beyond protected swing; exact mixed-case labels `BOS`/`CHoCH`.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
