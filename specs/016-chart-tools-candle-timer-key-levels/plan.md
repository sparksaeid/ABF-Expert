# Plan 016 — Candle Timer and Key Levels overlays

**Spec:** `specs/016-chart-tools-candle-timer-key-levels/spec.md` · **Source:** `docs/source/SRS.md` · **Status:** planned (Phase 0 decomposition)

## Approach
Tiny independent overlay modules; `CandleTimer` draws/updates one DDH text; `KeyLevels` computes previous day/week/month and session highs/lows per gating table and draws lines/labels with merge logic.

## Interfaces and contracts
- `CandleTimer.OnTick(serverTime, barSeconds)` updates `DDH_CTIMER` text `Candle MM:SS`; toggle creates/deletes object.
- `KeyLevels.Draw(tf)` switches: M1 no objects; live H1 dynamic 4/5 entries (PDH + last completed NY/Asia/London highs + London low below price; sorted price descending; archived C130 5+5 superseded); H4/D1 retained C017/C018 eight lines + merged labels; colors styles per R-19/C130/C017/C018; prefix `ABFKL`.

## Files and modules
- `src/tools/CandleTimer.mqh` — DDH_CTIMER overlay
- `src/tools/KeyLevels.mqh` — TF-gated level computation/render/merge
- `src/tools/KeyLevelsData.mqh` — previous D/W/M and session level data helper
- `tests/pure/test_key_levels.py` — level gating/label merge tests
- `tests/fixtures/overlays/` — sanitized C130/C017/C018/R-19 fixtures

## Data and persistence notes
- Server time drives levels; candle timer uses server time/current bar period; prefix `ABFKL`; no `ABFKA`.

## Fixture tolerances
- Default FR-TST-001 tolerances; object names/labels/colors/styles exact against R-19 TSV/C130/C017/C018; Candle text exact pattern.

## Risks and mitigations
- Drawing on M1 (must be none) → explicit gating test C092/C099/live.
- Merged label text/order mismatch → R-19 fixture rows and label merge tests.
- MN1/future-D1 unproven → recorded boundary; no speculative behavior claim.

## Test strategy
- `python -m unittest tests.pure.test_key_levels`
- Fixture diff C089–C092/C099/C130/C131/C017/C018 + R-19 TSV.

## Decisions and open items
- Key Levels future-D1/MN1 behavior left unclaimed per SRS R-19 boundary.
- Global assumptions/decisions: `docs/open-questions.md`, `docs/constitution.md`, `docs/adr/`.

- Live 2026-12-22 H1 Key Levels: `KeyLevelsData` H1 dynamic 4/5 entries (PDH + last completed NY/Asia/London highs + London low when below current price), sorted by price descending; object names `ABFKL_L_i/T_i`; M15 session extreme/time helper; t2=current chart bar + `(floor(CHART_WIDTH_IN_BARS*CHART_SHIFT_SIZE/100)-1)` chart-TF bars; tooltip/format/labels match live reference.
