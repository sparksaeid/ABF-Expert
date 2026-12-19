# Contact-sheet review worksheet - not signed

- Status: **implementer-prepared worksheet; owner/independent visual review pending; not signed**
- Release context: `1.0.0` remains `unreleased`; no `v1.0.0` tag.
- Image integrity: `docs/verification/evidence/contact-sheet-manifest.tsv` pins SHA-256,
  bytes and pixel dimensions for both committed sheets (guarded by
  `tests/process/test_contact_sheet_manifest.py`).
- Required by: SRS 16.3 visual contact-sheet gate, FR-TST-001/FR-PRC-016, SEC-001.

## Images to review

1. `docs/verification/evidence/contact-sheet-1.0.0-core.png` - core tools/panel/chart sheet.
2. `docs/verification/evidence/contact-sheet-1.0.0-price-action.png` - price-action/overlay sheet.

Both are sanitized, committed contact sheets; raw captures and private screenshots remain
outside Git. Do not substitute raw screenshots or add account/license/ticket data to tracked files.

## Reviewer checklist

- [ ] Confirm the file hashes/bytes/dimensions match `contact-sheet-manifest.tsv`.
- [ ] Inspect every reference panel/chart area: no account number, balance, ticket id, license
      text/countdown, credentials or machine path is visible; masked areas are opaque and cover
      the reference license/account-like rows.
- [ ] Confirm clone/reference chart tool shapes, object names/labels, colors and panel layout
      are visually consistent within the recorded caveats:
  - reference panel license rows are masked; clone removes them per D-03/R-36 owner-layout ADR;
  - reference and clone chart visible ranges/zoom differ in captures, so absolute chart-scale
    label positions/prices are not expected pixel-identical;
  - bounded residuals in `tests/parity/bounded_residuals.json` (FVG/IFVG score/filter/DASH,
    order-block score/grade/selection, trendline tolerance, RSI label scale/recency) are
    disclosed deviations, not exact parity.
- [ ] Record any visual defect; if it invalidates masking or acceptance, reject the sheet and
      keep release blocked.
- [ ] Sign below only after independent/owner review (implementer cannot self-certify).

## Sign-off block (to be completed by owner or non-implementer verifier)

- Reviewer name/role:
- Review date:
- Decision (pass with disclosed caveats / reject):
- Notes / defects:
- Current state: **pending - unsigned**
