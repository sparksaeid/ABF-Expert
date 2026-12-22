# ADR-0002 — Baseline module layout (D-09) and performance budgets (D-11)

- **Status:** Proposed planning assumption — safe defaults applied; owner ratification pending
- **Date:** 2026-12-16
- **Source:** `docs/source/SRS.md` §3.2, §3.3, §4 D-09/D-11, NFR-001, NFR-002, §16.2
- **Related:** `docs/open-questions.md` Q-001, Q-002; `docs/adr/0001-phase0-feature-split.md`

## Context

SRS D-09 (`ASSUMED`) directs the module layout to mirror observed object families, keep files below 300 lines and separate pure math from drawing; NFR-002 remains SHOULD until owner ratification. SRS D-11 (`ASSUMED`) sets performance budgets with no timing captures: tool toggle <200 ms warm, heavy tools (EMA group ≈1500 objects) <1 s; NFR-001 says measure during implementation and tighten by ADR.

## Decision (safe defaults applied in all plans)

1. **One canonical MQL5 source tree, split by responsibility** (`src/**/*.mqh`, `src/ABFExpert.mq5` thin lifecycle entry):
   - `core/` — `Inputs.mqh`, `State.mqh` (D-10 terminal global keys), `Log.mqh` (verbatim journal/Alert templates), `MoneyMath.mqh` / `TimeMath.mqh` (pure, terminal-free helpers).
   - `panel/` — `PanelLayout`, `PanelFrame`, `PanelSections`, `PanelControls`, `FreeScroll`.
   - `entry/` — `Sizing`, `InputBoxes`, `RiskWarning`, `OrderMeta`, `LineSetup`, `EntryModes`, `OrderGateway`, `RrControls`, `ScalpDrag`.
   - `exit/` — `PartialClose`, `SelectiveClose`, `RiskFree`, `Trailing`, `AutoClose`.
   - `risk/` — `DrawdownOverlay`, `ProfitLimit`, `RiskGuard`, `AutoCloseDD`, `RiskLocks`, `DdLimits`.
   - `tools/` — `ToolRegistry`, `ToolBase`, `ToolNaming` and one module per tool (`Trendlines` + `TrendlineFit`, `Ema`, `Fibonacci` + `FibonacciLevels`, `Poc` + `PocBins`, `HigherTfCandles`, `Fvg` + `FvgScore`, `Ifvg`, `Structure` + `StructureMath`, `OrderBlock` + `OrderBlockScore`, `SupplyDemand` + `SupplyDemandMath`, `RsiMath` + `RsiDivergence`, `CandleTimer`, `KeyLevels` + `KeyLevelsData`, `Sessions`, `Ichimoku` + `IchimokuMath`).
   - `themes/`, `news/`, `shots/`, `objects/`, `diag/` — one concern each (`Themes`, `FfNews`, `ScreenshotJournal`, `ObjectVisibility`, `Hotkeys`, `Sound`).
2. **File rule:** source files target <300 lines; functions small and single-purpose; split rather than exceed. Pure functions stay free of MT5 terminal/drawing calls so pure-logic tests can cover sizing, partial rounding, RR, DD and time conversion (NFR-004).
3. **No speculative abstraction or dependency:** reuse existing mechanisms; no DLL imports; no network outside FR-054; new dependency requires owner-approved ADR (NFR-002). All order/position mutation APIs (`OrderSend`, `PositionClose`, `PositionModify`, etc.) are centralized in `src/entry/OrderGateway.mqh`; `scripts/check_source_policy.py` rejects direct trade-API calls elsewhere, and the gateway owns configured `InpMagic` (clone default `990012` per owner decision 2026-12-22 to avoid colliding with the reference expert preset `990011`)/own-position filtering (SEC-004).
4. **Performance measurement:** measure warm toggle and heavy redraw on the evidence-class host during implementation; record timings in `docs/verification/phase*.md`. Budgets <200 ms warm / <1 s heavy are provisional targets until measured and tightened by ADR.

## Ratification trigger

Before claiming `1.0.0` (or changing the layout/dependency policy), owner ratifies or amends Q-001/Q-002 and this ADR; a contradiction between implementation and this ADR stops work and is reported. Status changes only by owner-approved ADR update.

## Consequences

- Feature plans reference these paths; each task stays <=5 files and can split pure math modules cleanly.
- NFR-002 remains SHOULD and NFR-001 measurable targets, not parity-proven claims, until owner ratification/measurement.
