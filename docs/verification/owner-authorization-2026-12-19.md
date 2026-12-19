# Owner authorization - 2026-12-19

- Source: owner chat instruction on 2026-12-19: owner grants all remaining permissions
  through the end of the `1.0.0` project.
- Recorded by: agent, 2026-12-19; sanitized (no account/ticket/machine data).
- Effect: removes the need to pause for separate owner authorization on remaining retry
  sessions and release-closure steps, subject to the repository's hard safety/privacy rules.

## Scope recorded

1. **Live smoke retry(s):** authorized through release for open-market clean retry sessions
   under the existing allowlist: `XAUUSD_l` M1, max lot `0.04`, own magic `990011` only,
   0.01–0.04 lot partial sequence, one own position at a time, own-magic cleanup, never touch
   foreign/magic-0 positions, objects or orders. Stop/pause if external/reference-expert
   activity appears or market is closed. Current weekend status 2026-12-19: terminal synced
   flat (`0 positions, 0 orders`), market closed; retry is scheduled for the next open session
   (automation `aut_28c864ad6001jagmnCoOiJiVAz`, 2026-12-21 01:40 local) using
   `docs/verification/live-smoke-retry-plan.md`.
2. **Verification/contact-sheet review:** owner authorizes independent/non-implementer
   verification of the candidate evidence and review of the two committed contact sheets.
   The implementer still does not fabricate self-certification; verifier findings must be
   evidence-based and any failure/limit recorded honestly (FR-PRC-016).
3. **Release closure:** authorized to update release docs/state and tag only when FR-TST-003
   and all other SRS 16.3 gates are genuinely satisfied and green CI passes on the release
   commit. No force-push or history rewrite; Q-005 accepted history deviation remains disclosed.

## Non-waivable repository constraints

- No account numbers, balances, tickets, license data, credentials or machine paths in tracked
  files, shared evidence or chat reports; raw captures stay outside Git and redaction tree
  scans must stay clean.
- Never touch magic-0 or foreign positions/orders/objects; live smoke pauses on external
  activity (FR-PRC-019).
- Do not weaken checks, fabricate parity, claim unobserved behavior, or tag `v1.0.0` before
  qualification evidence exists.
- Bounded residuals remain bounded non-parity disclosures unless new evidence closes them.
