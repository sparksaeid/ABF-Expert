# Spec 000 — Process and owner toolchain

- **Source:** `docs/source/SRS.md` (SRS v3.13, SHA-256 `35c28ac57f75eea98d02e2cad7187ac371a39bda4f15df0cd4d14277020ab78c`; archived verbatim from `docs/product/SRS.md`)
- **SRS sections:** §1.4, §15.1–§15.6, §16.2
- **Requirements (20):** FR-PRC-001, FR-PRC-002, FR-PRC-003, FR-PRC-004, FR-PRC-005, FR-PRC-006, FR-PRC-007, FR-PRC-008, FR-PRC-009, FR-PRC-010, FR-PRC-011, FR-PRC-012, FR-PRC-013, FR-PRC-014, FR-PRC-015, FR-PRC-016, FR-PRC-017, FR-PRC-018, FR-PRC-019, FR-PRC-020
- **Tier:** T3 (FR-PRC-001) · **Status:** planned
- **Feature split:** `docs/adr/0001-phase0-feature-split.md`

## Why
Binds every implementing, reviewing or verifying agent/model to the owner-mandated toolchain: professional-engineering tiering, graph-first Codebase Memory with STOP RULE, REA limits, anti-fabrication, Spec Kit lifecycle, traceability, Git/GitHub gates, separation of duties, automation safety and redaction.

## Scope
- Tiering (default T3), Phase 0 before product code, small tasks/files, Spec Kit lifecycle and mechanical traceability.
- Codebase Memory mandatory graph-first discovery with stop rule and documented MQL5 parser limitation; REA support/limitation recording; OPEN vs proven anti-fabrication.
- Git/GitHub branch/PR/CI/state discipline, independent verification, live financial safety and redaction gates.

## Requirements
- **FR-PRC-001** Work is **Tier 3** (greenfield parity clone, money/order paths, multi-session). Phase 0 artifacts come first (constitution, this SRS archived verbatim with SHA-256 in `specs/state.json`, small feature specs/plans/tasks, traceability, CI), then one task at a time. Small fixes scale down, but never skip inspection, tests or evidence on order/risk/money paths.
  - **Acceptance:** tier stated in task/PR.
  - **Source:** skill v2.0.0 §1–2; delivery-workflow.md
  - **Status:** proven (process)

- **FR-PRC-002** Classify every change T0–T3 in one line before acting; escalate on any risk signal (money, security, irreversible operations, poorly understood behavior).
  - **Acceptance:** Change classified T0–T3; escalation recorded when risk signal present
  - **Source:** skill v2.0.0 §1
  - **Status:** proven (process)

- **FR-PRC-003** Ponytail `full`: smallest *complete* change, reuse existing mechanisms, no speculative abstraction. Minimalism never justifies guessing semantics or skipping evidence.
  - **Acceptance:** Task/PR records smallest complete change, reused mechanism, no speculative abstraction
  - **Source:** ponytail skill (full) via skill v2.0.0 §5
  - **Status:** proven (process)

- **FR-PRC-004** Structural discovery is graph-first (`search_graph`, `trace_path`, `get_code_snippet`, `query_graph`, `get_architecture`), after confirming the project/generation (`list_projects`/`index_status`) and coverage (`check_index_coverage`) of every cited path. Grep/source is the fallback for literals, configs and flagged gaps only.
  - **Acceptance:** Graph queries + project/freshness/coverage recorded before structural edit
  - **Source:** skill v2.0.0 §2/§4; codebase-memory skill; project abf-expert index_status ready 2026-12-14
  - **Status:** proven (process)

- **FR-PRC-005** (STOP RULE) If Codebase Memory is unavailable, disconnected or its index cannot be verified fresh: **stop development and report the blocker.** Rebuilding the index is allowed; proceeding grep-only is not; never claim graph coverage you lack. *(Owner rule, 2026-12-14)*
  - **Acceptance:** Missing/blocked graph toolchain stops development and is reported, not bypassed
  - **Source:** owner rule D-07; skill v2.0.0 ?2/?4
  - **Status:** proven (process)

- **FR-PRC-006** Known limitation: the index may not expose MQL5 symbols (`.mq5/.mqh`). Verify per project; where the graph cannot expose MQL5 structure use source reads and say so in evidence. The stop rule covers toolchain unavailability, not this parser limitation. State at writing: project `abf-expert` exists, tools reachable, reindexed 2026-12-14 (2 nodes — no product source yet; `tools/` and `docs/` excluded).
  - **Acceptance:** MQL5 parser limitation recorded; source fallback disclosed in evidence
  - **Source:** FR-PRC-004 state check 2026-12-14; MQL5 parser coverage evidence (to be recorded)
  - **Status:** proven (process)

- **FR-PRC-007** Use REA for artifact/runtime/behavioral evidence whenever it can answer. The reference `.ex5` is recorded **unsupported** by REA — document that, never waive it silently, never claim recovered source.
  - **Acceptance:** REA target support checked and limitation recorded; no fabricated REA claims
  - **Source:** skill evidence-first-parity.md; REA skill; target-support record (EX5 unsupported recorded)
  - **Status:** proven (process)

- **FR-PRC-008** Where REA cannot parse the reference, evidence comes from runtime observation under a frozen environment: isolated before/after captures (one variable at a time), object dumps, screenshots, journal excerpts, failure-mode captures. An assumption is not evidence.
  - **Acceptance:** Evidence cites frozen capture manifests/dumps; assumptions labelled
  - **Source:** skill evidence-first-parity.md; capture manifests
  - **Status:** proven (process)

- **FR-PRC-009** (Anti-fabrication) If evidence does not determine a rule, record it as `OPEN-nnn`; an owner-ratified safe default is `ASM-nnn` (§17) and MUST be labelled non-parity until its verification passes. Presenting a generic/textbook version of an unobserved feature as proven parity is still fabrication, even if self-written tests pass.
  - **Acceptance:** Undetermined rule is OPEN and blocks feature/release claim
  - **Source:** skill evidence-first-parity.md; ?17 OPEN list
  - **Status:** proven (process)

- **FR-PRC-010** Before product code: archive this file verbatim to `docs/source/` with SHA-256 in `specs/state.json`; write `.specify/memory/constitution.md` from §15–§16 and §4; then one small feature folder per capability `specs/NNN-name/{spec,plan,tasks}.md` (<150 lines each) copying requirement IDs from this SRS.
  - **Acceptance:** SRS archived with hash; constitution + feature specs/tasks created before product code
  - **Source:** skill delivery-workflow.md Phase 0; §20
  - **Status:** proven (process)

- **FR-PRC-011** Per-feature lifecycle: `specify → clarify → plan → tasks → analyze → implement` (+ `checklist`/`converge` when warranted). Unclear items become `[NEEDS CLARIFICATION]` plus rows in `docs/open-questions.md`, never invented facts.
  - **Acceptance:** Feature lifecycle stages recorded; unclear items become [NEEDS CLARIFICATION] + open-questions rows
  - **Source:** skill delivery-workflow.md; Spec Kit lifecycle
  - **Status:** proven (process)

- **FR-PRC-012** Traceability is mechanical: `scripts/check_traceability.py --write` generates `specs/traceability.md`; `--check` gates CI/pre-commit. Every `FR-*` reaches a task and a test; `scripts/check_state.py` gates state/schema/release consistency. A checked task without evidence is not done.
  - **Acceptance:** check_traceability.py --check and check_state.py pass in CI/pre-commit
  - **Source:** skill delivery-workflow.md; scripts/check_traceability.py/check_state.py (to be built)
  - **Status:** proven (process)

- **FR-PRC-013** One canonical checkout at the repo root for every harness/model (no per-harness worktrees/clones). `main` is the integration branch: short-lived task branches, private PRs by default, green CI, merge, delete branch, update `specs/state.json` (merge commit, CI run, exact next action). No force-push; no direct feature commits to `main` during implementation (evidence/documentation commits by the capture process are the recorded exception).
  - **Acceptance:** One canonical checkout; short-lived branch + PR + green CI + state updated; no force-push
  - **Source:** skill delivery-workflow.md / owner defaults
  - **Status:** proven (process)

- **FR-PRC-014** One Conventional Commit per task, with requirement IDs. Commit, merge, release tag, deployment and publication are separate gates (§16.3). Repository visibility is owner-set; the Phase 0 remote is **private**, and public visibility needs explicit owner authorization in `specs/state.json` (an earlier "currently public" claim had no decision entry and is withdrawn). Secrets, credentials, license data and licensed binaries MUST never be committed (scan tree and history before publication).
  - **Acceptance:** Tasks have Conventional Commit with requirement IDs; gates separated; no secrets in history
  - **Source:** skill delivery-workflow.md; owner defaults
  - **Status:** proven (process)

- **FR-PRC-015** CI runs the same commands as local, including traceability/state checks and the fixture-parity suite. A local pass is not CI evidence; CI green is not release qualification.
  - **Acceptance:** Same commands run locally and in CI; CI link recorded as evidence
  - **Source:** skill testing-and-quality-gates.md
  - **Status:** proven (process)

- **FR-PRC-016** The implementer does not solely certify parity, release or done status. Reference-behavior acceptance is a machine diff against frozen golden captures, verified independently. Self-authored tests prove internal consistency only.
  - **Acceptance:** Parity acceptance is machine fixture diff or non-implementer verifier; self-tests not sole proof
  - **Source:** skill evidence-first-parity.md; §21
  - **Status:** proven (process)

- **FR-PRC-017** Release-status consistency is a hard gate: `specs/state.json`, board, README, CHANGELOG and git tag must agree; contradiction blocks tagging.
  - **Acceptance:** State/board/README/CHANGELOG/tag consistency check blocks tagging on contradiction
  - **Source:** skill delivery-workflow.md release-status consistency
  - **Status:** proven (process)

- **FR-PRC-018** UI automation: verify the foreground window/process before every action batch; verify each action's effect by independent observation (dump diff, screenshot, journal) before continuing; retry with longer holds/waits rather than assuming. Prefer clipboard paste over synthetic typing (non-Latin layouts corrupt typed text); read values back after editing.
  - **Acceptance:** UI automation verifies foreground/process and independent effect per action batch; clipboard paste used for non-Latin layouts
  - **Source:** skill §7; capture-log (Persian keyboard hazard, long-hold clicks)
  - **Status:** proven (process)

- **FR-PRC-019** Live/financial controls: explicit allowlist, owner authorization per session, smallest sizes (0.01–0.04 lot), cleanup after each test, before/after counts (positions/orders/files). External activity on shared accounts pauses automation. Never touch other owners' objects (e.g. magic 0) to make a test pass.
  - **Acceptance:** Live tests have allowlist, owner authorization, 0.01–0.04 lots, cleanup, before/after counts
  - **Source:** skill evidence-first-parity.md; capture-protocol.md §6; manifest safety notes
  - **Status:** proven (process)

- **FR-PRC-020** Evidence leaving this machine MUST be redacted first (account/ticket/license-adjacent data stripped, private screenshots excluded) and grep-verified clean (pattern: `tools/capture/Redact-Dataset.ps1`).
  - **Acceptance:** Shared evidence passes redaction scan; no license/account/ticket data in repo/chat
  - **Source:** skill evidence-first-parity.md; capture-protocol.md §11; Redact-Dataset.ps1
  - **Status:** proven (process)

## Acceptance scenarios
1. Given any feature task, when started, then its tier is stated in one line and the required spec/plan/tasks exist before product code.
2. Given structural code discovery, when the graph project/index/coverage is unavailable or unverifiable, then development stops and the blocker is reported instead of falling back to grep-only.
3. Given a commit/PR, when the task touches a risky path, then the required test, independent verification, safety/redaction gates and state updates are recorded before merge.

## Success criteria
- Every spec/task/PR records tier, requirement IDs, commands, results and limitations honestly.
- Traceability, state, constitution-mirror and redaction checks pass; no self-certification or unverified release claim.

## Out of scope
- Product behavior itself (covered by specs 001–020).
- Solving reference behavior not proven by evidence; unresolved internals stay bounded/OPEN as stated in SRS.

## Assumptions, residuals and verification notes
- All FR-PRC-* are process/policy rules (SRS §15); they do not replace product evidence.
- Reference `.ex5` remains REA-unsupported (FR-PRC-007); no source recovery is claimed.
- Codebase Memory project `abf-expert` index is ready (2 nodes/1 edge, indexed 2026-12-14) with docs/tools excluded; MQL5 symbols require source fallback (FR-PRC-006).
- Full authoritative text and citations remain in `docs/source/SRS.md`; bounded residuals remain bounded and are not parity-proven.
