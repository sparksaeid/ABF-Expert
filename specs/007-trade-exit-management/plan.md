# Plan 007 — Trade exit management: partials, selective closes, risk-free, trailing and auto-close

**Spec:** `specs/007-trade-exit-management/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Each exit control gets a small module that queries CTrade positions filtered by magic/symbol, computes pure volume/price math via `MoneyMath`, executes close/modify and logs via `Log` exact templates.

## Interfaces and contracts
- `PartialClose.ClosePct(pct)` floors `currentVolume*pct/100` to volume step; skips/closes and logs per-position counts.
- `SelectiveClose.CloseProfit/Loss()` closes only positive/negative-profit EA positions; logs closed/remaining counts.
- `RiskFree.Apply()` moves SL to spread-safe break-even using cost inputs; skips too-close/not-owned with exact template.
- `Trailing` handles TRAIL/PROFIT TRAIL toggles, tick updates, no-op modify suppression and close reset log; `AutoClose` computes BE/nR levels and per-level partials.

## Files and modules
- `src/exit/PartialClose.mqh`, `SelectiveClose.mqh`, `RiskFree.mqh` — partial/selective/risk-free controls
- `src/exit/Trailing.mqh` — TRAIL STOP and PROFIT TRAIL
- `src/exit/AutoClose.mqh` — R-level auto-close and percent precedence
- `src/core/MoneyMath.mqh`, `src/core/Log.mqh` — pure volume/price math and templates
- `tests/pure/test_partial_volume.py`, `test_trailing.py`, `test_auto_close.py` — pure logic tests

## Data and persistence notes
- No new persistent keys beyond state feature; auto-close partial percent displayed value comes from persisted panel state `ABF_<symbol>_<account>_appct` (R-05: `appct` 45 partial %, `acpct` 4.8 AUTO-CLOSE DD limit %) overriding input default on re-attach.

## Fixture tolerances
- Default FR-TST-001 tolerances; exact log templates and volume-step rounding; prices within 1 tick; toggles reset OFF on close.

## Risks and mitigations
- Rounding/partial close over-close → pure floor-to-step tests including 0.04/0.03/0.01 sequence.
- Closing foreign positions → central magic/symbol filter and explicit skip tests.
- Trail tight loop/no-op modifies → tick-driven update and no-op suppression; verify against R-33 sequences.

## Test strategy
- `python -m unittest tests.pure.test_partial_volume tests.pure.test_trailing tests.pure.test_auto_close`
- Fixture traces C145–C161/C257/C260/C261 + R-01/R-02/R-10/R-33.

## Decisions and open items
- AUTO CLOSE BE = entry ± spread; nR stops = BE ± n*(BE − initialSL) as proven in R-33; no extra cost term beyond observed formulas.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.
