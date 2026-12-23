# ADR 0003 - Owner removal of spread label and robot sound controls

- **Status:** accepted by owner direction 2026-12-23 (clone-only UI/input removal; not reference parity).
- **Decision:** remove `PPUI_SPREAD` ("42 pts") and `PPUI_BTN_SOUND` from the clone panel, and remove the robot sound subsystem/input (`InpSoundOnSessions`, sound state/persistence/button handler, `src/diag/Sound.mqh`). The owner does not want sound or its on/off button in the clone.
- **Layout:** clone base table = R-36 post-license 139-row layout minus these two objects = **137 rows**. All remaining coordinates, sizes, colors, tooltips, sections and panel geometry are unchanged; no object shifts are introduced. `PPUI_BTN_KEYS` remains index 36 for the icon/text fallback.
- **Historical evidence:** `docs/verification/evidence/R-36-panel-post-license-layout.tsv`, its adapter note, `tests/fixtures/panel/R-36-layout.tsv`, R-37 and SRS Appendix B remain archived reference/owner-layout history (139 rows including `PPUI_SPREAD`/`PPUI_BTN_SOUND`); they are not rewritten by this owner removal.
- **Inputs:** archived SRS/reference fixture keeps 88 inputs; the clone declares 87 after removing `InpSoundOnSessions`. Order/defaults of the remaining 87 inputs are unchanged (with the existing owner `InpMagic=990012` clone default).
- **Verification:** pure layout/input/sound tests derive the 137-row clone table from R-36 minus the two owner-excluded rows and assert absence of sound controls/input/module; live clone reload/dump confirms neither object renders on panel and the remaining panel controls still work.
