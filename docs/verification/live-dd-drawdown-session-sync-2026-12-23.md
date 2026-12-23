# Live Daily/Total DD sync and session countdown - 2026-12-23

- **Status:** implemented and live-verified (owner request Q-016/ADR-0005; T-008-08, T-017-05; FR-029, FR-051).
- **Scope:** clone-only DD overlay live refresh + initial-balance read-only fallback and session countdown seconds/hide behavior; reference terminal/expert untouched.
- **Privacy:** only sanitized object names, match results, countdown text and counts are recorded; raw screenshots/UI dumps remain local-only. No account number, balance, initial-balance value, ticket, license text/countdown, credential or machine path is recorded.
- **Owner report:** fix the part writing Daily DD and Total DD and make it synced/live like the main expert; fix the session `closes in ...` part so like the main expert it shows in the last 5 minutes, keeps counting down live from 5 minutes to 0 minutes/seconds, and hides until the next session end.

## Implementation (Q-016 / ADR-0005)

- **DD live refresh:** `RtRefreshDdState()` recomputes `DAYKEY/DAYBAL` rollover and `TotalDD%/DailyDD%` and both `RtRuntimeTick` and the 1-second `RtRuntimeTimer` call it plus `RtTradeUiSync()`; server clock uses `RtServerNow()` (`TimeTradeServer()` fallback `TimeCurrent()`). `PPUI_EDIT_INITBAL` is refreshed only when the initial-balance seed/adoption changes.
- **Total DD baseline sync:** clone magic `990012` key had been auto-seeded to the attach/day balance, so clone Total DD equaled Daily DD while reference retained its historical initial balance. When `InpMagic != 990011` and clone initbal key is missing or still equals the day balance (auto-seeded), the clone seeds/adopts documented `ABF_ACC_<account>_990011_initbal` read-only; once adopted the clone's own key stores it. Explicit owner override/different value, `InpMagic=990011`, or absent reference key is preserved. Reference key/objects/orders/positions are never written or touched.
- **Session countdown:** `SessionRemainingSeconds` uses full server seconds (`closeMinutes*60 - nowSeconds`, +86400 wrap); `SessionCountdownVisible` requires enabled, `remainingSeconds > 0` and `<= InpSessionCountdownMin*60`; timer updates `DDH_SESS` every second and deletes it when no session is visible so it stays hidden until the next session's final window. Text format `<Session> closes in  MM:SS` (two spaces) unchanged; `InpSessionCountdownMin` default remains 5.

## Live verification

- Rebuilt `ABFExpert.ex5` (compile 0 errors / 0 warnings), deployed and reloaded clone on XAUUSD_l M5; reference untouched.
- **Final state after reload:** clone 689 objects / `PPUI` 129 (spread/sound absent; stale `DDH_SESS` removed); reference 694 / `PPUI` 134 with `PPUI_SPREAD`/`PPUI_BTN_SOUND` present; both charts M5 light theme, tools off; `0 positions / 0 orders`; no dialogs; raw captures local-only.
- **DD sync:** clone `DDH_DAILY` text and `DDH_TOTAL` text exactly match reference after the load-time read-only initial-balance adoption; clone `PPUI_EDIT_INITBAL` text also matches reference (value not recorded). Clone previously had Total DD equal to Daily DD (e.g. total `+8.84%`) while reference showed long-history Total DD; now both match (Sanitized sample: Daily DD `+8.84%`, Total DD `-98.08%` on both charts at capture time; these percentages were already visible in the prior live panel record).
- **Default countdown hide:** before the fix the stale label remained `Tokyo closes in  00:00`; after reload/1-second timer both clone and reference have no `DDH_SESS` outside the 5-minute window.
- **Live per-second countdown probe:** because current server time was outside the default final-5-minute window, the clone was temporarily rebuilt with `InpSessionCountdownMin=200` (reference untouched) to observe the live countdown; two dumps 24.05 s apart showed `London closes in  146:50` -> `London closes in  146:29` (21 s text decrement, per-second update). Source default was restored to `5`, rebuilt/deployed/reloaded, and final dump confirms `DDH_SESS` absent again. Pure tests cover the 05:00 -> 00:01 window, 0/after-close hide and next-day reappearance.
- **Bounded notes:** default-build final-window boundary was not observed at real close time (probe used temporary threshold only, restored); DD values are flat while account has 0 positions/orders (equity=balance), so live DD match is shown at current values while timer/tick refresh is proven by load-time migration and stale countdown deletion; no live trade was opened.

## Evidence

- `docs/adr/0005-live-dd-overlay-and-session-countdown-sync.md`, `docs/open-questions.md` Q-016; R-07/R-23 historical evidence retained.
- Pure tests: `tests/pure/test_dd_live_sync.py`, `tests/pure/test_session_countdown.py`, existing `test_sessions.py`, `test_dd_math.py`, `test_dd_overlay_text.py`, `test_runtime_integration.py`.
