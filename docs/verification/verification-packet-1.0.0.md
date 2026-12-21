# ABF Expert 1.0.0 - independent verification and owner live-smoke packet

- Status: **released 1.0.0; annotated tag `v1.0.0`** (updated 2026-12-22 after third fresh independent audit PASS on `a243ad0` and release closure PR #131 merged as `88b1c3c`; release commit `ec6e26b`, PR CI `50920166558`, main CI `50920250495`; bounded/disclosed residuals remain non-parity)
- Source: `docs/source/SRS.md` v3.13 (SHA-256 in `specs/state.json`)
- Target: clean-room MQL5 clone of the licensed reference expert; T3 process (`docs/constitution.md`)

This packet lists what is ready for an independent non-implementer verifier (FR-PRC-016/017)
and what still needs the owner (FR-TST-003/FR-PRC-019). It is a checklist, not a sign-off.

## Ready evidence

- 14 sanitized fixture pairs under `tests/fixtures/parity/`:
  - `010`: `trendlines_m1_live`, `trendlines_m1_live_s3`, `tfc_m1_live`, `tfc_m1_live_r12`, `ema_m1_live`,
    `fibo_m1_live`, `poc_m1_live`
  - `012`: `structure_m1_live`
  - `014`: `supply_demand_m1_live`
  - `015`: `rsi_segments_m1_live_r12` (scoped R12 bear segments; label scale/recency residuals remain bounded)
  - `016`: `candle_timer_m1_live`
  - `017`: `sessions_m1_live`, `sessions_m1_live_r12`, `ichimoku_m1_live`
- Redacted contact sheets:
  - `docs/verification/evidence/contact-sheet-1.0.0-core.png`
  - `docs/verification/evidence/contact-sheet-1.0.0-price-action.png`
  - Hash/dimension manifest: `docs/verification/evidence/contact-sheet-manifest.tsv` (`visual_signoff=pass-with-disclosed-caveats-2026-12-21`)
  - Signed review worksheet: `docs/verification/contact-sheet-review-worksheet.md` (independent non-implementer verifier sign-off 2026-12-21; pass with disclosed caveats; visual only, not forensic/OCR proof; not release/tag approval)
- Sanitized live summary: `docs/verification/evidence/R12-live-parity-summary.tsv`
- Per-feature readiness map: `docs/verification/feature-readiness-matrix.md` (implementer-prepared evidence map, not sign-off)
- Independent non-implementer candidate audit: `docs/verification/independent-verification-1.0.0.md` (PASS WITH DECLARED CAVEATS; not release/tag approval)
- Fixture provenance manifest: `docs/verification/fixture-provenance.tsv` (capture IDs, filters, tolerances for all 14 pairs)
- Live-smoke retry plan (not executed): `docs/verification/live-smoke-retry-plan.md`
- Owner blanket authorization 2026-12-19: `docs/verification/owner-authorization-2026-12-19.md`
- Fresh 2026-12-22 independent re-audit report: `docs/verification/independent-verification-2026-12-22.md` (commit `666224a`: REJECT / NOT QUALIFIED; R-1..R-4 + cleanup remediated in PR #121-#127; fresh re-audit required)
- Second fresh 2026-12-22 re-audit report: `docs/verification/independent-verification-2026-12-22-second.md` (commit `990050c`: REJECT / NOT QUALIFIED; B-1..B-3/M-1/M-2 and cleanup remediated in PR #129, merged `4a45bd9` with main CI `50916755730`)
- Third fresh 2026-12-22 independent qualification audit: `docs/verification/independent-verification-2026-12-22-third.md` (commit `a243ad0`: **PASS / QUALIFIED FOR RELEASE CLOSURE** with declared caveats/disclosures; Minor N-1/N-2 corrected in release closure PR #131; release tag `v1.0.0`)
- 2026-12-22 remediation live evidence: `docs/verification/live-remediation-2026-12-22.md` (FR-019/020/021 labels/DD/scalp drag/pending modify live; ShowLiveRR/ShowTradeSLTP, SL lock, RRBasis, line styling, TFStyle/icon presets live; controlled allowances and cleanup)
- Owner-directed live completion record: `docs/verification/live-completion-2026-12-21.md` (pending/CANCEL/fill, high-risk, selective/RISK FREE/trailing/auto-close, DD/locks, FR-034 no-enforcement, FF News, themes, multi-TF, OBJECTS, hotkeys, persistence, drag/free scroll, hide/show/zoom header fix; controlled disclosures and residuals stated; final flat 0/0, 674 objects, journal 48 PNG/51 restored)
- Live-smoke records: `docs/verification/live-smoke-2026-12-18.md` (partial SELL/25%), `docs/verification/live-smoke-retry-2026-12-21.md` (morning blocked preflight), `docs/verification/live-smoke-2026-12-21.md` (partial BUY 0.04 open/close, Magic 990011/SL/TP verified, DIR fix, reference-expert Alerts paused, cleanup 0/0 and journal restored), and `docs/verification/live-smoke-2026-12-21-clean.md` (clean isolated sequence: SELL 0.04 / Magic 990011 / SL-TP verified; 25%/75%/skip/100% exact logs; cleanup 0/0 and journal restored; reference restored)
- Release review: `docs/verification/release-candidate-1.0.0.md`
- Bounded residuals: `tests/parity/bounded_residuals.json` and the per-feature specs.
- Latest validation evidence:
  - RSI third-pivot minimum age 10 (R12B excluded age 7; C022 showed age 16, R12 age 39) is validated by offline replay; a later S2 capture had no qualifying triplet (0/0), so live confirmation with a qualifying pattern is still pending.
  - Trendline R12 apparent support mismatch was a capture-tick race; next-day S3B live recapture matched both resistance and support lines exactly (13th fixture pair), with the strict-loop trial reverted.

## Reproduce the automated gates

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\compile_mql5.ps1
python tests\parity\run_fixture_diff.py --self-test
python tests\parity\run_fixture_diff.py --all
python -m unittest discover -s tests\pure -p "test_*.py"
python -m unittest discover -s tests\process -p "test_*.py"
python scripts\sync_constitution.py --check
python scripts\check_traceability.py --check
python scripts\check_state.py
python scripts\check_source_policy.py
python scripts\check_redaction.py --tree
```

Expected current results: compile 0 errors/0 warnings; 14 fixture pairs / 0 diffs;
167 pure + 23 process tests; 92 MQL5 files policy clean; all 88 inputs referenced; redaction tree clean. Raw captures are
local-only and must never be committed; check mask integrity visually on the two contact sheets.

## Independent verifier checklist (FR-PRC-016/017)

- [x] Confirm release closure commit and that `specs/state.json`, `BOARD.md`, `README.md`,
      `CHANGELOG.md` (`[1.0.0]`), `VERSION` (`1.0.0`) and annotated tag `v1.0.0` agree `released`
      (`python scripts\check_state.py` enforces FR-PRC-017); release-commit and main CI run IDs
      are recorded in `specs/state.json` via post-release docs sync.
- [ ] Re-run all automated gates above and record output/date/verifier.
- [ ] Trace each fixture pair to `expected` (reference) and `actual` (clone) capture IDs/filters;
      confirm both used `tools/parity/objects_to_fixture.py` with the same prefix filters.
- [ ] Inspect fixture tolerances: `tfc_m1_live` 2 ticks forming-bar snapshot; `sessions_m1_live`
      full-height sentinel-bound; `sessions_m1_live_r12` 20000 ticks snapshot-price delta;
      `mask_countdown` and `mask_candle_timer` mask per-second text only.
- [x] Inspect both contact sheets for license/account redaction and visual parity within the
      documented caveats (reference panel license rows masked; reference chart visible range
      is zoomed-in vs clone, so absolute chart-scale labels are not visually identical).
      Closed by independent non-implementer sign-off 2026-12-21: pass with disclosed caveats;
      visual only, not forensic/OCR proof; not release/tag approval.
- [ ] Review bounded residuals and confirm they are not claimed as parity:
      FVG/IFVG score/display-filter/DASH, OB score/grade/selection, trendline tolerance
      intervals, RSI recency/selection/chart-scale label, key-level MN1/future-D1,
      supply/demand lookback, line-soft/font-scale, untested hotkey modifiers, R-36 owner layout,
      and Q-012 bounded input semantics (commission conversion, EMA label/box gating, hotkey CSV
      mapping, quick-snap rounding, dark soft blend, plural trade wording, TFStyle close-line
      naming/style/lifecycle).
- [ ] Review independent non-implementer audit reports: `docs/verification/independent-verification-1.0.0.md` (candidate PASS WITH DECLARED CAVEATS), `docs/verification/independent-verification-2026-12-21.md` (2ef0028 REJECT), `docs/verification/independent-verification-2026-12-22.md` (666224a REJECT), `docs/verification/independent-verification-2026-12-22-second.md` (990050c REJECT) and `docs/verification/independent-verification-2026-12-22-third.md` (a243ad0 **PASS / QUALIFIED FOR RELEASE CLOSURE**); review remediation PR #104-#129, release closure PR #131 and live-completion/live-remediation disclosures.
- [ ] Review evidence discrepancies Q-007/Q-008 (resolved by owner), Q-004/Q-005/Q-009 (accepted historical deviations), Q-010 (owner presence waived for clean smoke), Q-011 (clone zoom key isolation; exact reference zoom trigger not claimed) and Q-012 (bounded non-parity input semantics recorded in `specs/state.json`, `docs/open-questions.md`, `tests/parity/bounded_residuals.json`).
- [ ] Confirm no raw captures, account data, tickets, balances or machine paths are tracked.
- [ ] Record verifier identity/date/decision (pass with declared bounded residuals, or reject).

## Owner-present live smoke prerequisites (FR-TST-003/FR-PRC-019)

Do not start without per-session owner authorization. Required fields:

- Authorization timestamp/session id; permitted symbol/timeframe and max lot (0.01-0.04);
  own magic only (`990011` per SRS); never touch magic-0 or foreign positions/orders.
- Snapshot before: positions count/list by own magic, orders count/list, relevant files.
- Scenarios to cover: MARKET/P.BUY/P.SELL fill, broker-side SL/TP placement, partial 25/75/100
  close behavior, risk-free/trailing/auto-close behavior, journal screenshot file names, and
  CANCEL/setup cleanup where applicable.
- Snapshot after: positions/orders returned to pre-test counts (account flat for own magic),
  screenshots/files recorded, no leftover orders/charts/EAs from the session.
- Note: external/shared-account activity pauses automation (FR-PRC-019); never modify
  external objects to make a test pass.
- **Session 2026-12-18 result (partial, see `live-smoke-2026-12-18.md`):** owner
  authorized live smoke while absent. Clone filled a 0.04 market sell with broker SL/TP,
  closed 25% (0.01) with the captured log template, created entry/exit screenshots, and
  cleaned up to 0 positions/0 orders with panel restored. The reference expert on the
  shared account then triggered its daily profit limit, closed the remaining 0.03 and
  raised an Alert; automation paused per FR-PRC-019. Retry needed for 75%/100%/skip and
  full screenshot review with reference expert disabled/isolated or next-day session.
- **Session 2026-12-21 clean isolated result (see `live-smoke-2026-12-21-clean.md`):** owner
  explicitly authorized full disable/remove/isolate/reload; reference expert temporarily
  detached and clone reloaded with rebuilt DIR-fixed EA. Market SELL 0.04 at 3657.39 with
  broker SL 3658.40/TP 3647.40, Magic 990011 verified; 25% -> 0.03 (`closed 25%`), 75% -> 0.01
  (`closed 75%`), below-minimum 25% stayed 0.01/no deal (`1 position(s) skipped ...`), 100% ->
  0/0 (`closed 100%`). 4 session PNGs created; panel restored; all 7 day PNGs removed (48 PNG/51
  restored); reference EA reattached loaded successfully; no external activity/Alerts.
  Independent/final verifier sign-off on this updated candidate and release-commit CI remain.
- **Session 2026-12-21 result (partial/aborted, see `live-smoke-2026-12-21.md`):** morning
  preflight blocked with reference Allow Algo Trading checked (no order placed). With owner
  explicit approval for a temporary reference Allow Algo Trading uncheck (restored afterward),
  clone prepared LOT 0.04/SL 100/TP 1000/SCREENSHOT ON but DIR boot-state defect opened a
  market **BUY 0.04** at 3659.85 (broker SL 3657.78/TP 3668.78, Magic 990011 verified) instead
  of SELL; fixed afterward (runtime SELL default + regression guard; compile 0/0). Reference
  expert OrderSend attempts were blocked (`auto trading disabled by client`) but it still
  attempted market sell 0.04 repeatedly and raised profit-limit Alerts (0.53%-1.17%) plus
  duplicate screenshots; automation paused per FR-PRC-019 before 25%/75%/below-minimum/100%
  sequence. CLOSE100 closed 0.04 at 3659.80 (`closed 100% on 1 position(s)`, EXIT_LOSS);
  final flat 0 positions/0 orders, panel restored, 4 new journal PNGs counted/removed
  (48 PNG/51 total restored), Alert dismissed, reference setting restored checked. Clean
  retry requires full reference expert disable/remove/isolation (checkbox alone insufficient)
  and reloading the rebuilt EA.

## Owner dispositions recorded (2026-12-18; Q-012 recorded 2026-12-22)

- **Q-007 resolved by owner:** live build6410 Fibonacci zone geometry
  (`leg_end + (leg_start - leg_end) * InpFibExtendBars`, default 25x, filled rectangle) is
  authoritative for `1.0.0`; archived build6380 0.786 discrepancy remains historical only;
  SRS archive untouched.
- **Q-008 resolved by owner:** live location-aware FVG state (`Fresh` fill<=0,
  `PartiallyFilled` while current bid inside zone, `Tested` after prior touch, removed at
  fill>=1) is authoritative for `1.0.0`; archived R-27 fill cutoffs remain historical only;
  SRS archive untouched.
- **Q-012 bounded R-2 input semantics (recorded 2026-12-22):** non-zero commission conversion,
  EMA label/box gating, custom hotkey CSV mapping, quick-snap quantization, dark soft blend,
  >1 trade plural wording and TFStyle close-line naming/style/future-close lifecycle are
  bounded non-parity defaults under the owner-accepted bounded residual policy (2026-12-16)
  and owner blanket authorization 2026-12-19; no exact parity is claimed and no runtime gap
  is deferred (state decision `q012_bounded_r2_input_semantics`).
- **Verifier designation:** owner designated self as verifier (with agent preparation if
  absent). The implementer completed this packet/checklists without self-certifying; third
  fresh independent non-implementer audit on `a243ad0` returned **PASS / QUALIFIED FOR RELEASE
  CLOSURE** (`docs/verification/independent-verification-2026-12-22-third.md`), followed by
  release closure PR #131/tag `v1.0.0`.
- **Contact sheets:** generated/masked; independent non-implementer visual/masking review
  signed 2026-12-21: **pass with disclosed caveats** (`docs/verification/contact-sheet-review-worksheet.md`)
  - scoped to visual/masking checklist only, visual inspection only (not forensic/OCR proof),
  not release/tag approval.

## Release decision state

**Released 1.0.0** on 2026-12-22 with annotated tag `v1.0.0`, `VERSION` `1.0.0`, and
README/BOARD/CHANGELOG/state agreement after the third fresh non-implementer audit returned
**PASS / QUALIFIED FOR RELEASE CLOSURE** on `a243ad0`
(`docs/verification/independent-verification-2026-12-22-third.md`). Minor N-1/N-2 audit notes
were corrected in release closure PR #131. Contact-sheet review is signed 2026-12-21 (pass with
disclosed caveats; visual only, not release/tag approval). Clean isolated live smoke
(`live-smoke-2026-12-21-clean.md`), owner-directed live completion
(`live-completion-2026-12-21.md`) and 2026-12-22 remediation live evidence
(`live-remediation-2026-12-22.md`) are recorded; prior audits on `2ef0028`, `666224a` and
`990050c` remain REJECT as history and all findings were remediated in PR #121-#127/#129
(merged `4a45bd9`/`a243ad0`). Accepted Q-004/Q-005/Q-006/Q-009/Q-010/Q-012 disclosures, resolved
Q-007/Q-008, Q-011 note, bounded residuals and controlled-test disclosures remain part of
release notes; deployment is not performed.
