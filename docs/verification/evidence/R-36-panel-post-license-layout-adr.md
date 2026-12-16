# R-36 — ASM-034 post-license-row panel layout ADR and fixture

Status: **owner-layout decision + derived fixture (not reference-observed post-removal behavior)**.

## Source and decision

- Owner decision D-03 (SRS §4): the license row is removed entirely in the clone; `PPUI_TITLE`, `ABF_OBJ_BTN` (OBJECTS), `ABF_TOGGLE_BTN` (HIDE PANEL) remain; the panel shortens by that row.
- Owner-ratified safe default D-13 for ASM-034: remove `PPUI_LIC`, `PPUI_LIC_BIG`, `PPUI_LIC_DIM`; shift all panel objects below y=42 up by 15 px; shorten `PPUI_BG` from height 800 to 785.
- The licensed reference cannot show the post-removal layout directly; this ADR therefore records the owner layout rule and derives a golden fixture from the redacted reference C001 panel inventory. It is **not** labelled reference-proven. The release-gate visual contact sheet remains the final check once clone UI exists.

## Exact transform used for the fixture

Input: sanitized/redacted fixture `CAP-20261210-001-C001` static panel + DD objects (142 objects). Transient `PP_*` setup objects and `autotrade*` history objects are excluded.

1. Drop `PPUI_LIC`, `PPUI_LIC_BIG`, `PPUI_LIC_DIM` (3 objects).
2. `PPUI_BG` y=8, height 800 -> height 785 (bottom remains y=793).
3. For every remaining object whose name starts with `PPUI_` and whose `ydistance > 42`: `ydistance -= 15`.
4. `PPUI_SPREAD` at (206,42,31,15) remains at y=42 (row boundary; not below y=42). `DDH_*` overlay objects and header controls (`ABF_OBJ_BTN`, `ABF_TOGGLE_BTN`, `ABF_SHIFTMARK`) are unchanged; `ABF_TELEGRAM_TAG` y=22 unchanged.
5. Expected surviving-object count: 139 (142 - 3 license objects). Fixture file: `docs/verification/evidence/R-36-panel-post-license-layout.tsv`.

Derived examples: `PPUI_BG` (-1,8,312,785); `PPUI_SPREAD` (206,42,31,15); `PPUI_SEP0` (10,45,286,1); `PPUI_SECB_0` (10,49,286,21); `PPUI_FOOT` (10,766,136,13); `DDH_BOX` unchanged (1442,819,170,62).

## Acceptance for clone fixture

- Clone at zoom 1.0 contains no `PPUI_LIC`, `PPUI_LIC_BIG`, `PPUI_LIC_DIM`;
- all 139 surviving static panel/DD objects match `R-36-panel-post-license-layout.tsv` in coordinates/sizes and captured text/tooltip/colors;
- visual contact sheet (license data absent) is reviewed at release gate.
