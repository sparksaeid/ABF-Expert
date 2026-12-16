# ADR-0001 — Phase 0 Spec Kit feature split

- **Status:** Accepted (owner-approved split, 2026-12-16)
- **Source:** `docs/source/SRS.md` §16.2 (proposed feature folders; refine by ADR)
- **Deciders:** owner + Phase 0 conversion agent

## Context

SRS v3.13 §16.2 proposes 9 feature folders, but several contain 22–36 requirements. The repository rule (SRS §16.2, professional-engineering, weak-model execution guidance) requires short files (target <150 lines each), one concern per file, and ordered ~1-hour tasks with at most 5 files. Two proposed folders cannot fit that limit as single `spec.md`/`tasks.md` files without losing the required `Source`/`Acceptance`/`Status` metadata.

The owner approved a finer split of the 9 proposed areas into 21 small feature folders. Requirement IDs (`FR-*`, `FR-ENV-*`, `FR-PRC-*`, `FR-TST-*`, `NFR-*`, `SEC-*`, `OPS-*`) remain unchanged and each maps to exactly one feature folder; no requirement is renumbered, merged or split.

## Decision

Create `specs/NNN-<feature>/{spec,plan,tasks}.md` for the following folders (all IDs copied from SRS §16.2 groups):

| New folder | Requirements | Origin (§16.2 proposed folder) |
|---|---|---|
| `000-process-and-toolchain` | FR-PRC-001…020 | 000-process-and-foundations |
| `001-reference-environment-and-inputs` | FR-ENV-001, FR-ENV-002 | 000-process-and-foundations |
| `002-quality-security-and-release-foundations` | NFR-001…004, SEC-001…004, OPS-001/002, FR-TST-001…004 | 000-process-and-foundations |
| `003-panel-frame-and-behavior` | FR-001…006, FR-061 | 001-trade-panel-order-entry |
| `004-order-sizing-and-inputs` | FR-007…011 | 001-trade-panel-order-entry |
| `005-order-entry-modes` | FR-012…017 | 001-trade-panel-order-entry |
| `006-live-rr-and-scalp` | FR-018…021 | 001-trade-panel-order-entry |
| `007-trade-exit-management` | FR-022…028 | 002-trade-exit-management |
| `008-drawdown-and-risk-protection` | FR-029…034 | 003-drawdown-protection |
| `009-chart-tools-common-rules` | FR-035…038 | 004-chart-tools-core |
| `010-chart-tools-levels` | FR-039…043 | 004-chart-tools-core |
| `011-chart-tools-fvg-ifvg` | FR-044 | 005-chart-tools-price-action |
| `012-chart-tools-structure` | FR-045 | 005-chart-tools-price-action |
| `013-chart-tools-order-block` | FR-046 | 005-chart-tools-price-action |
| `014-chart-tools-supply-demand` | FR-047 | 005-chart-tools-price-action |
| `015-chart-tools-rsi-divergence` | FR-048 | 005-chart-tools-price-action |
| `016-chart-tools-candle-timer-key-levels` | FR-049, FR-050 | 006-chart-tools-overlays |
| `017-chart-tools-sessions-ichimoku` | FR-051, FR-052 | 006-chart-tools-overlays |
| `018-themes-and-news` | FR-053, FR-054 | 007-themes-news-screenshot |
| `019-screenshot-and-objects` | FR-055, FR-056 | 007-themes-news-screenshot |
| `020-diagnostics-hotkeys-persistence-sound` | FR-057…060 | 008-diagnostics-persistence |

Timeline mapping stays per SRS §16.1: 003–006 Phase 1; 007–008 Phase 2; 009–017 Phase 3; 018–019 Phase 4; 020 crosses panel/persistence and follows the same task loop; 000–002 are continuous Phase 0/quality gates.

## Consequences

- Every spec/plan/tasks file targets <150 lines; complex tools (FVG/IFVG, Order Block, Supply/Demand, RSI, Ichimoku) get isolated folders.
- Traceability (`scripts/check_traceability.py`) reads the same `specs/*/spec.md` and `tasks.md` conventions; requirement families were extended for `FR-ENV-*`, `FR-PRC-*`, `FR-TST-*`.
- Owners may still merge or rename folders later via a new ADR; requirement IDs remain the stable key.
- D-09 module layout (`files <300 lines`, pure math separated) is applied as a safe default in plans pending owner ratification; D-11 performance budgets stay assumed (`docs/open-questions.md`).
