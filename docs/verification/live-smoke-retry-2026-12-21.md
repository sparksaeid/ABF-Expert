# Live smoke retry attempt - 2026-12-21 - blocked at preflight

- Status: **blocked at preflight; no order placed; FR-TST-003 remains partial; not release evidence**
- Authorization: owner blanket authorization 2026-12-19 (`docs/verification/owner-authorization-2026-12-19.md`); sequence and safety rules in `docs/verification/live-smoke-retry-plan.md`.
- Recorded: 2026-12-21 ~09:00-09:10 local (+03:30), Monday market open. Sanitized: no account, balance, ticket or machine-path data.

## Preflight (read-only checks)

- Terminal process running and responding; foreground window verified before each UI inspection.
- Terminal connected to the broker and synchronized: **0 positions, 0 orders**; Trade tab empty; hedging trading enabled; live `XAUUSD_l` M1 ticks/bars advancing.
- Clone panel baseline observed: `LOT` 0.01, `SL` 100, `TP` 1000, `SCREENSHOT` off, empty setup, own magic footer `990011`.
- Expert list: licensed reference expert attached to `XAUUSD_l` M1; clone `ABFExpert` on the other `XAUUSD_l` M1 chart; `ABFParityCaptureEA` on `XAUUSD_l` H1.
- Reference expert properties inspected read-only and closed with Cancel: Common tab has **Allow Algo Trading checked**; Inputs tab has Magic Number `990011`. Global Algo Trading is enabled.
- Journal PNG count before the attempt: 51 existing files; no new files were created.

## Blocker and safety action

- Retry precondition not met: the licensed reference expert is not disabled/isolated or guaranteed not to trade/close positions. It shares the account and magic `990011`, and on 2026-12-18 it closed the remaining 0.03 via its daily-profit rule.
- Per the retry plan stop conditions and FR-PRC-019, **no trade was opened**. No trading control was clicked; no external/reference-expert setting or object was modified; only read-only UI inspection was performed.
- No order/screenshot/cleanup sequence was attempted; 25%/75%/below-minimum skip/100% partial-close and full screenshot-review scenarios remain pending.

## State after attempt

- Account flat **0 positions, 0 orders**; own/foreign positions and orders untouched; no new `ABF_Journal` files (count remained 51).
- UI restored: properties/expert-list/toolbox dialogs closed; Navigator and Toolbox closed; clone tab active; terminal left running at the connected flat baseline as found.
- **Next action:** owner/operator must disable or isolate the licensed reference expert (or provide an isolated account/terminal) before attempting the smoke again. Do not modify reference-expert properties/objects from automation.

## Non-claims

- This is a blocked-attempt record, not live-smoke completion or parity evidence; FR-TST-003 stays partial; no `v1.0.0` release/tag.

## Later same-day authorized retry (2026-12-21)

Owner explicitly authorized temporarily unchecking `Allow Algo Trading` on the reference expert
for a retry and restoring it afterward. A partial session followed; see
`docs/verification/live-smoke-2026-12-21.md`. It opened/closed a 0.04 BUY (DIR boot-state defect
to fix), reference-expert Alerts paused automation per FR-PRC-019, cleanup restored flat 0/0
and the reference setting. The morning blocked-preflight record above remains valid for its own
pre-authorization check; full retry still requires DIR fix and full reference isolation.
