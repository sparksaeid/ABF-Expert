# ABF Expert

Clean-room MQL5 clone of the licensed MT5 manual trading assistant described by the
archived SRS v3.13 (`docs/source/SRS.md`). The project is an internal parity candidate;
there is no public release yet.

**Release status:** `unreleased` - candidate only; not qualified; no `v1.0.0` tag.

## What is implemented

`src/ABFExpert.mq5` wires the manual assistant surface on an MT5 chart:

- panel frame, zoom, section controls, themes, persistence and hotkeys;
- order sizing, line/market/pending entry setup, CANCEL and risk-reward display;
- partial closes (25/50/75/100%), selective exits, RISK FREE, trailing, auto-close and
  drawdown/profit-limit protection on own-magic positions only;
- chart tools: EMA group, POC, Fibonacci, FVG/IFVG, trendlines, key levels, BOS/CHoCH,
  order blocks, supply/demand, RSI 3-push divergence, Ichimoku, session bands, Candle Timer;
- news panel using the single allowlisted WebRequest URL, screenshots and OBJECTS control.

The project has no DLL imports and no license emulation (D-03; FR-PRC-007). It acts only on
its own magic (`990011`); magic-0 and foreign positions are never touched.

## Repository map

- `docs/source/SRS.md` - archived authoritative requirements (immutable).
- `docs/constitution.md` - canonical process rules; mirror under `.specify/`.
- `specs/000..020` - feature specs, plans and tasks; `specs/state.json` is the live state.
- `src/` - MQL5 sources; `tests/pure` and `tests/process` - Python standard-library tests.
- `tests/fixtures/parity/` - sanitized reference/clone fixture pairs (14 pairs, including the scoped R12 RSI segment pair).
- `docs/verification/` - release review, verification packet, live-smoke record and evidence.
- `BOARD.md` - release readiness board; `CHANGELOG.md` - unreleased change log.

## Local verification

Run from the repository root (PowerShell; MetaEditor is required for the compile gate):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\compile_mql5.ps1
python scripts\sync_constitution.py --check
python scripts\check_traceability.py --check
python scripts\check_state.py
python scripts\check_source_policy.py
python scripts\check_redaction.py --tree
python tests\parity\run_fixture_diff.py --self-test
python tests\parity\run_fixture_diff.py --all
python -m unittest discover -s tests/pure -p "test_*.py"
python -m unittest discover -s tests/process -p "test_*.py"
```

Raw MT5 captures, account/ticket data, license values and machine paths must stay outside Git;
only sanitized fixtures and reports may be committed. `python scripts\check_redaction.py
--history` currently reports the owner-accepted historical deviation Q-005 (old commit
`1b1c4e5`); do not rewrite history.

## Qualification status and disclosures

The candidate is not ready to tag. Current evidence and blockers are tracked in
`docs/verification/feature-readiness-matrix.md`, `docs/verification/fixture-provenance.tsv`,
`docs/verification/live-smoke-retry-plan.md`, `BOARD.md`,
`docs/verification/release-candidate-1.0.0.md` and
`docs/verification/verification-packet-1.0.0.md`:

- 14 sanitized fixture pairs pass (13 full tool pairs plus scoped R12 RSI segment pair); MetaEditor compile and automated gates pass;
- declared bounded residuals (FVG/IFVG score/filter/DASH, OB score/grade/selection, trendline
  tolerance intervals, RSI recency/selection and scale-dependent label price, R-36 owner
  layout caveat) are accepted for disclosure only and are not claimed as exact parity;
- Q-007/Q-008 live dispositions are recorded; Q-005 history deviation and Q-006 R-25 TSV
  basis are owner-accepted disclosures;
- live smoke on 2026-12-18 is partial and paused by external shared-account activity; the
  2026-12-21 morning retry preflight was blocked because the licensed reference expert remained
  active (Allow Algo Trading checked, magic 990011), so no order was placed and the account
  stayed flat 0/0 (`docs/verification/live-smoke-retry-2026-12-21.md`); later on 2026-12-21,
  with explicit owner approval for a temporary reference Allow Algo Trading uncheck (restored),
  a partial attempt opened/closed a 0.04 BUY with broker SL/TP and Magic 990011 verified,
  exposed and fixed the FR-014 DIR initial-state defect (runtime now starts SELL matching the
  panel; compile 0/0), but reference-expert blocked OrderSend attempts and Alerts still paused
  automation (`docs/verification/live-smoke-2026-12-21.md`; cleanup flat 0/0, 4 new journal
  PNGs removed, 48 PNG/51 total restored); a clean retry still needs full reference isolation;
- independent/owner verifier sign-off and contact-sheet visual review:
  independent non-implementer candidate audit completed with **PASS WITH DECLARED CAVEATS**
  (`docs/verification/independent-verification-1.0.0.md`; not release/tag approval); contact-sheet
  visual/masking review signed 2026-12-21 by independent non-implementer verifier: **pass with
  disclosed caveats** (visual only, not forensic/OCR proof; not release/tag approval:
  `docs/verification/contact-sheet-review-worksheet.md`); final release sign-off remains pending.
