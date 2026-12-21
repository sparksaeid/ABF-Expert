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
- Live smoke evidence is recorded: 2026-12-18 partial SELL/25% was paused by external
  reference-expert interference; 2026-12-21 morning preflight was blocked with reference
  active; a later temporary reference-toggle attempt opened/closed a 0.04 BUY and exposed/fixed
  the FR-014 DIR boot-state defect (runtime now initializes SELL with regression guard;
  compile 0/0) before reference-expert Alerts paused it. The clean isolated 2026-12-21 sequence
  (`docs/verification/live-smoke-2026-12-21-clean.md`) temporarily detached/restored the
  reference expert, loaded the rebuilt EA, filled market SELL 0.04 XAUUSD_l at 3657.39 with
  broker SL 3658.40/TP 3647.40 and Magic 990011 verified, observed 25%->0.03, 75%->0.01,
  below-minimum 25% skip (no deal, stayed 0.01), 100%->0/0 with exact journal templates and
  4 session screenshots, and restored panel/flat 0/0 and 48 PNG/51 journal files. Pending-order/
  CANCEL and RISK FREE/trailing/auto-close live sequences remain matrix gaps; contact-sheet
  visual/masking review signed 2026-12-21 by independent non-implementer verifier (pass with
  disclosed caveats; visual only, not forensic/OCR proof; not release/tag approval); final
  independent/owner verifier sign-off and release-commit CI remain pending. No `v1.0.0`
  release is claimed.
