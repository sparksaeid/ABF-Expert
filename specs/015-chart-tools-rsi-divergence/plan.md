# Plan 015 — RSI 3-push divergence tool

**Spec:** `specs/015-chart-tools-rsi-divergence/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Pure RSI/pivot/triplet detection in `RsiMath.mqh`; renderer in `RsiDivergence.mqh` draws base 3 objects plus optional 5-object sub-window; unit tests consume R-22 rows directly.

## Interfaces and contracts
- `RsiMath.WilderRsi14(closes)` returns series; `FindPivots` strict ±5 fractals; `FindTriplets` returns latest qualifying bull/bear anchors and RSI values within declared window.
- `RsiDivergence.Render()` draws `PP_RSIDIV_BEAR/BULL_<thirdPivotEpoch>_L1/L2/_LBL`; optional `_R0/_R1/_R2/_RL1/_RL2` when `InpShowRSIWindow=true`.

## Files and modules
- `src/tools/RsiMath.mqh` — pure RSI/pivot/triplet math
- `src/tools/RsiDivergence.mqh` — detection orchestrator/render/cleanup
- `tests/pure/test_rsi_math.py` — R-22 RSI/pivot/triplet tests
- `tests/fixtures/rsi/` — sanitized R-22/C106/C025 fixture data

## Data and persistence notes
- M1 source; prefix `PP_RSIDIV`; toggle state persists; no extra state beyond FR-058.

## Fixture tolerances
- Default FR-TST-001 tolerances; R-22 34 rows exact for proven parts; recency constant bounded and reported.

## Risks and mitigations
- RSI warmup/seeding mismatch → match C025 values exactly in pure test.
- Window choice accidentally claims exactness → keep window parameter bounded and record deviation note.
- Object epoch naming collision/reuse → derive `<thirdPivotEpoch>` exactly per fixture and cleanup PP_RSIDIV prefix.

## Test strategy
- `python -m unittest tests.pure.test_rsi_math`
- Fixture diff C085/C086/C106/C107/C025 + R-22 TSV.

## Decisions and open items
- Recency/lookback constant kept bounded (`docs/open-questions.md` bounded table); no exact parity claim.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
