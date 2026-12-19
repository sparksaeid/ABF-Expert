# Parity fixture ingestion

1. Capture the reference (golden) chart state and the clone chart state with the same
   `tools/capture/CaptureDump.mqh` schema. Keep raw captures outside Git.
2. Convert both `*_objects.csv` files with the same tool and filters, for example:

   ```powershell
   python tools\parity\objects_to_fixture.py --csv <reference_objects.csv> --prefix FVGQS `
     --output tests\fixtures\parity\011\<case>.expected.json
   python tools\parity\objects_to_fixture.py --csv <clone_objects.csv> --prefix FVGQS `
     --output tests\fixtures\parity\011\<case>.actual.json
   ```

3. Run the diff harness: `python tests\parity\run_fixture_diff.py --feature 011`.
4. Commit only sanitized fixtures that contain no account/login/ticket/machine-path data.
   The independent verifier records the capture IDs, filters and harness output before any
   release parity claim. Until both files exist and pass, the case is **not** a parity pair.

Current sanitized pairs live under `tests/fixtures/parity/010` (trendlines including `trendlines_m1_live_s3`, TFC, EMA, Fibonacci,
POC), `012` (BOS/CHoCH structure), `014` (Supply/Demand), `015` (scoped R12 RSI divergence segments only),
`016` (Candle Timer), and `017` (Sessions, Ichimoku). Default comparator masks license text,
session countdown and `Candle MM:SS` timer text; `sessions_m1_live_r12.tolerances.json` allows
the documented snapshot-price delta of full-height session sentinel bounds. The RSI 015 pair
intentionally excludes the chart-scale-dependent `_LBL` price and new-triplet recency edge; those
remain bounded residuals alongside the FVG/IFVG score/display-filter/DASH, OB
score/grade/selection, and trendline tolerance residuals, which are not committed as parity pairs
and remain explicitly non-parity.
