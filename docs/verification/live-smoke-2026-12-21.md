# Live smoke session 2026-12-21 - partial, paused by reference-expert alerts

- Status: **partial (superseded for clean live-smoke evidence by `docs/verification/live-smoke-2026-12-21-clean.md`); kept as sanitized history; no `v1.0.0` tag**
- Note: Later same-day isolated sessions with the rebuilt DIR-fixed EA completed the clean sequence; see the clean record. The historical text below is left unchanged as the record of the earlier temporary-checkbox attempt.
- Authorization: owner blanket authorization 2026-12-19 (`docs/verification/owner-authorization-2026-12-19.md`) plus owner explicit chat approval on 2026-12-21 to temporarily uncheck `Allow Algo Trading` on the licensed reference expert for this retry, then restore it. Only that one setting was changed; no reference-expert objects, positions or magic-0 data were modified.
- Earlier same-day preflight record (no order placed): `docs/verification/live-smoke-retry-2026-12-21.md`.
- Recorded: 2026-12-21 ~09:20-09:36 local (+03:30), market open. Sanitized: no account, balance, ticket, raw file name or machine-path data.

## Preconditions verified

- Terminal connected, trade allowed; account flat **0 positions / 0 orders** (Trade tab empty; synchronization log `0 positions, 0 orders`); live `XAUUSD_l` M1 ticks advancing.
- Clone panel baseline: LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT off, setup empty, DIR displayed `SELL`, footer Magic `990011`.
- Reference expert `Allow Algo Trading` temporarily unchecked and read-back verified; clone/global Algo Trading remained enabled. Journal PNG count before: 48 (51 files including local csv/txt).

## Actions and observations

1. **Clone preparation:** set LOT `0.04`, kept SL `100`, TP `1000`, toggled SCREENSHOT on; capture objects verified `LOT 0.04`, `SHOT` active, setup empty, DIR text `SELL`.
2. **Direction defect (fixed after this session):** because DIR already displayed `SELL`, no DIR click was made. Clicking MARKET armed `MARKET BUY` (`PP_TXT_ENTRY_H`), not SELL. This exposed a clone runtime defect: panel/fixture default text is `SELL` (FR-014) while runtime direction state initialized BUY. Fix: initialize runtime direction to SELL with a regression guard in `tests/pure/test_line_setup.py`; compile 0 errors/0 warnings. Reloading the rebuilt EA and retry are still required.
3. **Market entry (observed BUY, not planned SELL):** MARKET then SET (SET clicks over setup grid lines were swallowed until clicking a clear point inside the button) sent `market buy 0.04 XAUUSD_l sl: 3657.78 tp: 3668.78`; broker accepted and filled `buy 0.04 at 3659.85`. Trade tab verified volume `0.04`, type BUY, SL/TP accepted and **Magic `990011`**, own comment pattern `ABF-Market#<last4 redacted>`. Clone logged an `ENTRY_BUY` screenshot.
4. **External activity (stop condition):** while the position was open, the licensed reference expert (with `Allow Algo Trading` unchecked) repeatedly attempted `market sell 0.04 XAUUSD_l`; every attempt was blocked by the client (`auto trading disabled by client`). It still emitted daily-profit-limit lock logs and three Alert popups (0.53%-1.17% thresholds) as floating profit crossed its 0.50% limit, and saved its own duplicate entry/exit screenshots for the account deals. Per retry plan stop conditions and FR-PRC-019, automation paused and reported; no distinct external order/position executed.
5. **Not executed:** 25% partial, 75% partial, below-minimum 25% skip, final 100% partial sequence and full screenshot review were not completed.

## Cleanup and restoration

- CLOSE100 closed the BUY position fully: terminal log `market sell 0.04 XAUUSD_l, close ...` filled at `3659.80`; clone log `ABF Expert: closed 100% on 1 position(s).`; clone created an `EXIT_LOSS` screenshot (duplicate saved by reference expert).
- Alert popup dismissed; reference expert `Allow Algo Trading` restored to **checked** and read-back verified.
- Clone panel restored: LOT `0.01`, SL `100`, TP `1000`, SCREENSHOT off, setup empty.
- Final Trade tab empty and account flat **0 positions / 0 orders**. New journal files counted: **4** (2 entry + 2 exit PNGs including reference duplicates) and removed; restored **48 PNG / 51 total files**. No foreign/magic-0 objects or positions were touched.

## Findings and next gates

- **Fix applied after session:** initial runtime DIR state now matches panel default `SELL` (FR-014); regression guard added and clone recompiled cleanly. Loading the rebuilt EA and a clean retry still require full reference-expert isolation (checkbox alone still produced Alerts/attempts).
- **Clean retry precondition strengthened:** merely unchecking reference `Allow Algo Trading` blocks its orders but it still attempts trades and raises Alerts; owner must fully disable/remove/isolate the reference expert or provide an isolated account/terminal so no external alert/action appears during smoke.
- FR-TST-003 remains partial; independent/final release sign-off and release-commit CI remain pending; no `v1.0.0` tag.
