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
