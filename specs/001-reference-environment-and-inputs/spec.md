# Spec 001 — Reference environment and 88 expert inputs

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `a90ca609c2af6baf401bc50bab66dae367b298b9d9a5f0e0d1b1df6acac7377d`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §1.2, §3.3–§3.4, Appendix A, Appendix C
- **Requirements (2):** FR-ENV-001, FR-ENV-002
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Fixes the observed reference environment and the exact 88-input public contract (names, defaults, declaration order) that every preset and feature depends on.

## Scope
- Reference environment metadata (MT5 build 6380, LiteFinance-MT5-Live, XAUUSD_l, M1) with no private account/license/balance data in tracked files.
- Exactly 88 EA inputs in saved-preset declaration order with identical names/defaults (Appendix A) for `.set` compatibility; input semantics register (Appendix C).

## Requirements
### **FR-ENV-001** Reference environment
The reference environment is MT5 build 6380, broker LiteFinance, server `LiteFinance-MT5-Live`, symbol `XAUUSD_l`, M1 for primary captures. Account, license and balance data MUST NOT appear in any tracked file.
- **Acceptance:** chartinfo/manifest records the build, server and symbol; tracked-file scan finds no secret data.
- **Source:** capture manifests, chartinfo `terminal_build=6380`. **Status:** proven.

### **FR-ENV-002** Expert inputs
The expert MUST expose exactly **88 inputs**, in the declaration order of the saved preset (`presets/CAP-20261210-asfound.set`, SHA-256 in its manifest), with identical names and defaults (Appendix A). Order MUST be preserved for preset compatibility.
- **Acceptance:** preset check — 88 inputs; names/defaults/order identical.
- **Source:** preset file, count- and order-verified. **Status:** proven. All inputs now have captured behavior or a bounded observation (Appendix C); no inert-default ASM-027 inputs remain.

## Acceptance scenarios
1. Given the archived preset metadata/evidence, when the input table is compared, then it lists 88 `Inp*` names in identical order with identical defaults and no extra/missing item.
2. Given any tracked artifact, when redaction scan runs, then no account number, balance, ticket, license data or machine path is present.

## Success criteria
- Input contract test fails on any reorder, rename, default change, addition or deletion.
- Environment/redaction evidence references manifests/chartinfo and passes tree scan.

## Out of scope
- Changing any input name/default/order (preset compatibility is a hard contract).
- Using real account credentials or private presets in tests.

## Assumptions, residuals and verification notes
- Sanitized test fixture stores only names/defaults/order derived from SRS Appendix A; private `.set` files stay ignored (`*.set`) per .gitignore.
- All 88 inputs now have captured behavior or a bounded observation per SRS Appendix C; no inert-default ASM-027 inputs remain.
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
