# Changelog

All notable changes to ABF Expert are recorded here. The project remains unreleased until
all SRS 16.3 qualification gates are satisfied and the owner authorizes the `v1.0.0` tag.

## [Unreleased]

### Added

- Clean-room MQL5 manual assistant under `src/` covering panel behavior, order sizing/entry,
  partial/selective exits, RISK FREE, trailing/auto-close, drawdown and profit-limit locks.
- Chart tools: EMA group, POC, Fibonacci, FVG/IFVG, trendlines, key levels, BOS/CHoCH, order
  blocks, supply/demand, RSI 3-push divergence, Ichimoku, session bands and Candle Timer.
- Themes, allowlisted news fetch, chart screenshots, OBJECTS toggles and state persistence.
- Pure-logic and process test suites, fixture-parity harness, source-policy, traceability,
  state and redaction gates, and MetaEditor compile gate script.
- Sanitized parity fixtures: 14 reference/clone pairs (13 full tool captures plus a scoped R12
  RSI segment pair) across trendlines, TFC, EMA, Fibonacci, POC, structure, supply/demand,
  RSI segments, Candle Timer, sessions and Ichimoku.
- Independent non-implementer candidate audit report:
  `docs/verification/independent-verification-1.0.0.md` (PASS WITH DECLARED CAVEATS; findings
  fixed; not release/tag approval).
- Verification packet, per-feature readiness matrix, fixture provenance manifest, safe
  live-smoke retry plan, contact-sheet hash manifest/review worksheet, owner blanket
  authorization (2026-12-19), release review, masked contact sheets, R12/S3B live summary and
  partial 2026-12-18 live-smoke record.
- `README.md`, `BOARD.md` and automated FR-PRC-017 status-consistency enforcement in
  `scripts/check_state.py`; machine-checked feature readiness matrix
  (`docs/verification/feature-readiness-matrix.md`) and fixture provenance manifest
  (`docs/verification/fixture-provenance.tsv`)

### Changed

- Runtime alignment from R10-R12/S2/S3B live captures: structure event/protected swing rules,
  IFVG width heuristic, Fibonacci live 25x filled zone, live-price FVG state, Ichimoku cloud
  crossing tie-break, session sentinel prices, SD M1-only minimum age, RSI recency/min-age
  and label offset, and S3B exact trendline selection.
- Owner dispositions 2026-12-18: Q-007 live Fibonacci zone behavior and Q-008 live FVG state
  model are authoritative for `1.0.0`; SRS archive stays untouched.
- FR-014 DIR initial-state fix: runtime direction now starts SELL to match the panel/fixture
  default (previously the panel displayed SELL while runtime armed `MARKET BUY`), with a
  regression guard in `tests/pure/test_line_setup.py`; compile 0 errors/0 warnings.

### Known limitations and disclosures

- Bounded residuals are not claimed as exact parity: FVG/IFVG score/display filter/DASH,
  order-block score/grade/selection, trendline tolerance intervals, RSI recency/selection
  and scale-dependent label price, and the R-36 post-license owner-layout caveat.
- Q-005 historical license-row text in old commit `1b1c4e5` remains in public history by
  owner decision; Q-006 uses the actual R-25 TSV as authoritative evidence.
- Live smoke is partial (external reference-expert interference paused automation after the
  25% partial close); the 2026-12-21 morning preflight was blocked because the licensed reference
  expert remained active with Allow Algo Trading checked and magic 990011 (no order placed;
  flat 0/0). Later on 2026-12-21, with owner approval for a temporary reference Allow Algo
  Trading uncheck (restored), a partial attempt opened/closed 0.04 BUY at 3659.85/3659.80
  with broker SL/TP and Magic 990011 verified; a FR-014 DIR boot-state defect (display SELL,
  runtime BUY) was exposed and fixed (runtime now initializes SELL with regression guard;
  compile 0/0; reload/retest pending), reference-expert Alerts paused the session per
  FR-PRC-019, and cleanup restored 0 positions/0 orders and 48 PNG/51 journal files. Contact-sheet visual/masking review signed 2026-12-21 by independent
  non-implementer verifier (pass with disclosed caveats; visual only, not forensic/OCR proof;
  not release/tag approval); final owner/verifier sign-off and release-commit CI remain
  pending. No `v1.0.0` release is claimed.
