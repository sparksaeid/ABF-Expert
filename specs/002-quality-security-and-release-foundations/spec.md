# Spec 002 — Quality, security and release foundations

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `a90ca609c2af6baf401bc50bab66dae367b298b9d9a5f0e0d1b1df6acac7377d`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §3.3, §12, §14, §16.3
- **Requirements (14):** NFR-001, NFR-002, NFR-003, NFR-004, SEC-001, SEC-002, SEC-003, SEC-004, OPS-001, OPS-002, FR-TST-001, FR-TST-002, FR-TST-003, FR-TST-004
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Establishes the cross-cutting quality bar before product code: pure testable money math, fixture-parity acceptance harness, compile/CI gates, privacy/redaction rules, single outbound network, own-positions-only policy and release evidence.

## Scope
- Non-functional constraints: performance budgets (D-11 assumed), module layout <300 lines (D-09 assumed), no-order-on-ambiguity, pure money math.
- Security/privacy policies: redaction tree+history, single outbound WebRequest, own magic only; compile and CI gates; test strategy (fixture-diff primary, pure-logic unit, live smoke, per-feature DoD).

## Requirements
### **NFR-001** Performance budget *(ASSUMED, D-11)*
Tool toggles SHOULD complete (draw + cleanup) within 200 ms warm on the evidence-class machine; heavy tools (EMA group ≈1500 objects) within 1 s.
- **Acceptance:** timings measured during implementation; budgets recorded/tightened by ADR.
- **Source:** D-11 ASSUMED budget (no timing capture)
- **Status:** ASSUMED D-11

### **NFR-002** Code structure *(ASSUMED, D-09)*
Source files SHOULD stay below 300 lines, split by responsibility; exceptions by ADR. Becomes MUST only if the owner ratifies D-09. No DLL imports; no network beyond FR-054; no new dependency without owner-approved ADR.
- **Acceptance:** compile, no-DLL and no-extra-network checks pass.
- **Source:** D-09 ASSUMED; §6/§17; skill owner defaults
- **Status:** ASSUMED D-09

### **NFR-003** No orders on ambiguity
The expert MUST NOT send an order on ambiguous validation (unknown mode, invalid stops beyond the broker's answer, locked state). Failures surface as Alert + journal (FR-015, FR-059), never as silent retries with invented prices.
- **Acceptance:** ambiguous-validation tests send no order and emit Alert/journal.
- **Source:** FR-015/FR-059; skill evidence-first-parity
- **Status:** proven design requirement

### **NFR-004** Testable money math
All money-path math (sizing, partial rounding, RR labels, DD %) MUST be pure functions testable without MT5.
- **Acceptance:** unit tests cover each money path without a terminal.
- **Source:** §18; skill testing-and-quality-gates
- **Status:** proven design requirement

### **SEC-001** No private data in artifacts
No account numbers, balances, tickets, license data, credentials or machine paths in tracked files, shared evidence, committed logs or chat reports. Shared evidence MUST pass the redaction scan (FR-PRC-020): strip `autotrade*` history objects, mask digit runs ≥ 6 in journal excerpts, replace license texts, exclude private screenshots. This SRS keeps license texts `<redacted>`.
- **Acceptance:** redaction scan + manual grep clean.
- **Source:** SEC-001; skill security-privacy/evidence-first-parity; redaction script
- **Status:** proven policy

### **SEC-002** Single outbound call
The only outbound network call is the FR-054 WebRequest GET to the allowlisted faireconomy host. No analytics, update checks or other services.
- **Acceptance:** network audit shows only that request.
- **Source:** §13/§17; FR-054; capture journal-news
- **Status:** proven policy

### **SEC-003** History scan before publication
Before any publication, scan the tree **and** history for private material (the predecessor repo was deleted and recreated twice over residual license metadata). A clean tree does not prove clean history.
- **Acceptance:** Tree + history scan clean before any publication; clean tree alone not accepted
- **Source:** §19 Phase 0 note; skill security-privacy
- **Status:** proven policy

### **SEC-004** Own positions only
The expert MUST act only on its own magic positions/orders; foreign positions are skipped. The entry-blocking lock contract (FR-030/FR-033) MUST NOT be bypassed.
- **Acceptance:** live tests show foreign / magic-0 positions untouched and locked state blocks entries.
- **Source:** FR-016/FR-030; capture-protocol §6; manifest safety notes
- **Status:** proven policy

### **OPS-001** Compile gate
MetaEditor CLI compile: **0 errors, 0 warnings** for any release candidate.
- **Acceptance:** MetaEditor CLI compile log shows 0 errors, 0 warnings
- **Source:** §6; capture-protocol compile gate · owner default
- **Status:** proven release gate

### **OPS-002** CI gate
CI MUST run `scripts/check_traceability.py --check`, `scripts/check_state.py` and the fixture-parity suite on every PR.
- **Acceptance:** CI job runs traceability --check, state check and fixture-parity suite
- **Source:** §18/§20; skill delivery-workflow CI gates
- **Status:** proven release gate

### **FR-TST-001** Fixture-parity diffing (primary acceptance)
For each golden capture, with the same bars and inputs, dump the clone's objects with the same capture tooling and diff against the reference dump: names/types exact; times bar-exact; prices within 1 tick; colors/fonts/styles exact; texts exact (license and countdown values masked). Tolerances are recorded per feature in its plan **before** implementation.
- **Acceptance:** fixture-diff report in CI.
- **Source:** skill evidence-first-parity.md; §18
- **Status:** proven process rule

### **FR-TST-002** Pure-logic unit tests
Cover sizing, partial-volume rounding (floor to step, sub-minimum skip), RR label and quick-RR/lock controls, DD percentages (formula proven) and session-time conversion and countdown (R-23). Tests encode *derived* rules with derivation notes — never the implementer's guess presented as reference truth.
- **Acceptance:** Pure-logic unit tests exist for each named money path once OPENs close
- **Source:** §18; skill testing-and-quality-gates
- **Status:** proven process rule

### **FR-TST-003** Live smoke tests
Open market, owner present, 0.01–0.04 lots, cleanup verified; cover fills, broker-side SL/TP, partial deals, screenshot file creation. The Strategy Tester is not a reference oracle (verified in R-09: the reference runs there with `LICENSE INACTIVE` and disabled controls).
- **Acceptance:** Live smoke test evidence recorded with cleanup counts; tester limitation verified (R-09)
- **Source:** §18; capture-protocol §6; runtime evidence R-09
- **Status:** proven process rule / verified tester limitation

### **FR-TST-004** Per-feature Definition of Done
Fixture diff green (or listed deviations), scoped gates green, state/traceability updated, risks/limitations recorded. Self-tests alone never close a parity feature.

- **Acceptance:** Feature DoD checklist includes fixture diff, gates, state/traceability, risks
- **Source:** §18; §21
- **Status:** proven process rule

## Acceptance scenarios
1. Given any merge candidate, when CI runs, then constitution mirror, traceability, state consistency, redaction and fixture-parity steps run (fixture step activates as soon as harness exists).
2. Given an ambiguous order condition, when entry code evaluates it, then no order is sent and an Alert/journal template is emitted.
3. Given money-path math, when pure tests run without MT5, then sizing/partial rounding/RR/DD/time conversion cases are exercised with derivation notes.

## Success criteria
- Gates are scripted, runnable locally and in CI, and honest about not-yet-existing product tests (no fake passes).
- Every release candidate can satisfy OPS-001/002 and FR-TST-001..004 with recorded evidence.

## Out of scope
- Building every feature's fixtures now (each feature adds its own fixtures in later specs).
- Running live smoke tests in Phase 0 (requires owner present, open market and tiny sizes).

## Assumptions, residuals and verification notes
- D-09 module layout and D-11 performance budgets are ASSUMED pending owner ratification (see `docs/open-questions.md` Q-001/Q-002); safe defaults applied in all plans.
- Fixture parity is the primary acceptance; Strategy Tester is not a reference oracle (R-09).
- GUI/live smoke needs a Windows MetaTrader 5 host; CI compile step may remain a local/self-hosted release gate until such runner exists (record limitation).
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
