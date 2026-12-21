# Release Candidate 1.0.0 - integration & qualification review

- Date: 2026-12-18 · Tier: T3 · Release target: `1.0.0` · Current state: **candidate only; NOT released / NOT tagged**
- Source: `docs/source/SRS.md` v3.13 (SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`)

## What was integrated

- `src/ABFExpert.mq5` is a thin lifecycle entry including all feature modules and delegating to `src/engine/Runtime.mqh`.
- `src/engine/Runtime.mqh` wires panel clicks (sections/zoom/hide/objects/sizing/entry modes/DIR/SET/CANCEL/exit partials/selective/risk-free/trailing/auto-close/risk locks/themes/sound/keys/screenshot/free-scroll/tool buttons/SCALP), hotkeys, OnTick new-bar refresh + drawdown/profit-limit/auto-close-DD/risk-guard/trailing, OnTimer candle timer + session countdown + news retry, and OnTradeTransaction screenshot capture.
- `src/engine/RuntimeSetupUi.mqh` renders dynamic setup objects on arming P.BUY/P.SELL/MARKET and removes them on toggle-off: HLINE/ZONE entry/SL/TP, texts, 1R..5R grid, `PP_RRLBL`, `PP_RRLOCK`, `PP_RR_1..5`, `PP_PFLOCK`; object drag updates lines.
- `src/engine/RuntimeAutoClose.mqh` evaluates AUTO CLOSE R-levels on tick for own-magic positions only (initial SL tracking, 0.01-step partials, stop progression to BE/1R/2R...).
- `src/engine/ToolEngine.mqh` renders the full chart-tool set through contract names/math: EMA (5 periods), POC, Fibonacci 7 levels/zone/legend, FVG/IFVG, higher-TF candles, trendlines, key levels, BOS/CHoCH structure, order blocks, supply/demand, RSI 3-push divergence, Ichimoku, session bands and Candle Timer.
- `tools/parity/objects_to_fixture.py` + `tools/parity/README.md`: shared capture-CSV-to-fixture converter for reference and clone dumps; **14 golden fixture pairs pass**:
  - `010`: `trendlines_m1_live`, `trendlines_m1_live_s3`, `tfc_m1_live`, `tfc_m1_live_r12`, `ema_m1_live`, `fibo_m1_live`, `poc_m1_live`
  - `012`: `structure_m1_live`
  - `014`: `supply_demand_m1_live`
  - `015`: `rsi_segments_m1_live_r12` (scoped R12 bear segment pair; chart-scale label/recency residuals remain bounded)
  - `016`: `candle_timer_m1_live`
  - `017`: `sessions_m1_live`, `sessions_m1_live_r12`, `ichimoku_m1_live`
- Per-feature readiness matrix: `docs/verification/feature-readiness-matrix.md` maps every feature 000-020 to its evidence, fixture coverage and remaining gaps; `tests/process/test_feature_readiness_matrix.py` guards coverage of all 21 folders and 14 fixture cases.
- Fixture provenance manifest: `docs/verification/fixture-provenance.tsv` traces all 14 pairs to sanitized capture IDs, equal expected/actual converter filters and tolerances; `tests/process/test_fixture_provenance.py` guards completeness.
- Contact sheets (reference license/account areas masked): `docs/verification/evidence/contact-sheet-1.0.0-core.png`, `contact-sheet-1.0.0-price-action.png`; independent non-implementer sign-off 2026-12-21: pass with disclosed caveats (`docs/verification/contact-sheet-review-worksheet.md`; visual/masking only, not release/tag approval).
- Verification/live-smoke packet: `docs/verification/verification-packet-1.0.0.md`.
- Live smoke session record: `docs/verification/live-smoke-2026-12-18.md` (**partial, paused by external-activity rule**); safe retry sequence for remaining scenarios: `docs/verification/live-smoke-retry-plan.md` (plan only, not executed); 2026-12-21 retry preflight blocked by active reference expert (`docs/verification/live-smoke-retry-2026-12-21.md`; no order placed); owner blanket authorization recorded 2026-12-19 (`docs/verification/owner-authorization-2026-12-19.md`).
- Release-status artifacts: `README.md`, `BOARD.md`, `CHANGELOG.md` recorded as `unreleased`; `scripts/check_state.py` enforces FR-PRC-017 agreement and blocks target VERSION/tag/changelog claims until release.
- MetaEditor CLI compile: **0 errors, 0 warnings**. Python gates: **148 pure + 23 process tests**, 14 fixture pairs / 0 diffs, source policy 80 MQL5 files clean, traceability 97/97, state/constitution OK, redaction tree clean.

## §16.3 release qualification - NOT met (hard blockers)

1. **Bounded/unqualified runtime residuals:** core live captures match for EMA/FIBO/POC/TFC/trendlines S3B/structure/Ichimoku/SD/CTIMER/SESS, but declared non-parity residuals remain: FVG/IFVG score/display-filter/DASH (R12 FVG 29/27, IFVG 32/28 objects), OB score/grade/selection (15/18), trendline R10 tolerance-factor difference, RSI recency/selection and chart-scale label-price difference, key-level H1 capture, and full multi-TF/panel/UI visual parity. These are accepted as bounded/non-parity only for disclosure, not as exact parity.
2. **Live smoke incomplete:** owner authorized live smoke 2026-12-18 (owner absent allowed). Session executed a 0.04-lot market sell with broker SL/TP, verified own magic/volume/SL/TP, executed partial 25% close (0.01 closed, log template) and created entry/exit screenshots; cleanup returned positions/orders to 0/0 and restored panel. The licensed reference expert on the shared account then triggered its daily profit limit and closed the remaining 0.03 (external activity), so partial 75%/100%, below-minimum skip, and full screenshot review remain incomplete; automation paused per FR-PRC-019. The 2026-12-21 retry preflight was blocked because the reference expert remained attached with Allow Algo Trading checked and magic 990011; no order was placed and the account stayed flat 0/0 (`docs/verification/live-smoke-retry-2026-12-21.md`). A clean retry with the reference expert disabled/isolated (or an isolated account/terminal) is required.
3. **Independent verification (FR-PRC-016/017):** non-implementer candidate-evidence audit completed 2026-12-19 (`docs/verification/independent-verification-1.0.0.md`): **PASS WITH DECLARED CAVEATS**, not a release/tag approval. Findings were remediated in the same PR (matrix count/guard, legacy state test counts, expanded bounded-residual manifest). Final release-commit CI and owner/release sign-off remain pending.
4. **Contact sheet review:** sanitized sheets generated; hashes/dimensions are pinned in `docs/verification/evidence/contact-sheet-manifest.tsv`, and the worksheet `docs/verification/contact-sheet-review-worksheet.md` was signed 2026-12-21 by an independent non-implementer verifier (read-only audit subagent): **pass with disclosed caveats**, scoped to visual/masking checklist only (visual inspection only, not forensic/OCR proof; not release/tag approval). Recorded caveats: reference license rows masked, R-36 owner layout, reference/clone zoom and visible-range differences, bounded residuals not exact parity.
5. **Owner evidence dispositions:** Q-007 and Q-008 resolved 2026-12-18 in favor of live build6410 behavior (Fibonacci live 25x zone/fill; live location-aware FVG state); archived discrepancies remain historical and SRS archive untouched. Q-005 historical license-row deviation and Q-006 R-25 TSV basis remain owner-accepted disclosures with bounded residuals.
6. **Status consistency (FR-PRC-017):** `specs/state.json`, `README.md`, `BOARD.md` and `CHANGELOG.md` now agree `unreleased`; `scripts/check_state.py` rejects marker/CHANGELOG/VERSION/tag contradictions and requires matching artifacts on release. No `v1.0.0` tag exists.

## Decision

**Do not tag `v1.0.0` and do not claim release.** The repository is a compile-green candidate with 14 passing sanitized fixture pairs and live R10-R12/S2/S3B parity evidence, but live smoke is only partially complete due to external reference-expert interference and the 2026-12-21 retry preflight was blocked by the still-active reference expert (no order placed). Contact-sheet visual/masking review was signed 2026-12-21 by an independent non-implementer verifier (pass with disclosed caveats; visual only, not release/tag approval). Next action: owner/isolated clean live-smoke retry, final owner/verifier release sign-off, final release-commit CI; then reconcile status and tag only if all gates genuinely pass.

## Live capture parity iteration R10-R12/S2/S3B (2026-12-17/18, raw outside Git)

- Capture-only UI toggles on `XAUUSD_l,M1`; account flat before/after capture sessions; raw dumps/screenshots remain outside Git; reference license/account-like areas masked in committed images.
- Runtime alignment merged in PR #68-#84: structure protected-swing machine, left-2 warmup, seed-event-only display; IFVG width heuristic (bounded/non-universal); Fibonacci live 25x filled zone; live-price FVG state; Ichimoku CB crossing anchors/color tie-break; session sentinels `1001*Bid+1000` / `-(999*Bid+1000)`; SD M1-only min mother age; RSI recency 250, min age 10, 1.2%-range label offset/anchor1; trendline R12 race correction with S3B exact match.
- Live exact comparisons: EMA 1512/1512, FIBO 16/16, POC 2/2, TFC 90/90, trendlines S3B 4/4, STRBOTH 38/38, ICHI 652/652, ZONES 84/84, CTIMER 1/1 (masked timer), SESS 39/39 within snapshot tolerance, S2 RSIDIV 0/0.
- Remaining live bounded differences: FVG/IFVG display/score/DASH filters, OB selection, R10 trendline tolerance, RSI selection/chart-scale label price.
- Sanitized evidence: `docs/verification/evidence/R12-live-parity-summary.tsv`, contact sheets `contact-sheet-1.0.0-core.png` / `contact-sheet-1.0.0-price-action.png`, `verification-packet-1.0.0.md`, `live-smoke-2026-12-18.md`.
