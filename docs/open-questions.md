# Open questions and assumptions

**Active `OPEN-nnn` / `ASM-nnn` blockers: none.** SRS v3.13 ?17 records 0 of 34 former open/assumed items active. Q-007 and Q-008 were resolved by owner disposition on 2026-12-18 (live build6410 behavior is authoritative for `1.0.0`; archived discrepancies remain historical and SRS archive stays untouched). Clean isolated live-smoke evidence and contact-sheet review are recorded; remaining release gates are final independent verifier sign-off, remediation of final audit findings (historical redaction deviations owner-accepted without rewrite; additional runtime verification required before release), and release-commit CI; there are no `[NEEDS CLARIFICATION]` items blocking implementation.

| ID | Question / assumption | Safe default applied | Blocks | Owner | Status |
|---|---|---|---|---|---|
| Q-001 | D-09 module layout was `ASSUMED` in SRS §4: mirror observed object families, files <300 lines, pure math separated; NFR-002 is SHOULD until ratified | Applied in `docs/adr/0002-module-layout.md`; target `src/<module>/...` files <300 lines and pure math modules | none for Phase 0/Phase 1 execution; owner ratification required before `1.0.0` parity claim / ADR change | owner | accepted 2026-12-16 |
| Q-002 | D-11 performance budgets were `ASSUMED`: tool toggle <200 ms warm, heavy redraw <1 s | Applied in `docs/adr/0002-module-layout.md`; measure during implementation and tighten by ADR; NFR-001 | none for Phase 0; owner ratification/thresholds before release | owner | accepted 2026-12-16 |
| Q-003 | FR-038 immediate toggling is `ASSUMED` (synthetic-click lag in 002 captures is a harness artifact; not proven reference behavior) | Clone toggles immediately; record lag artifact in plan/verification | none for Phase 0; verify on implementation | owner | assumed |
| Q-004 | Pre-existing `docs/dataset-handoff.md` referenced local vault paths (tree sanitized in Phase 0 commit); earlier git history still contains path strings in old commits `422e94e`, `61a665f`, `52a8625` (no secrets/credentials found) | Current tree sanitized (drive paths removed from AGENTS/phase0/docs; scanner covers backslash/forward-slash drive and UNC paths and scans history); owner explicitly accepted the historical path exposure as a documented deviation for `1.0.0` on 2026-12-21 without history rewrite/force-push | none | owner | accepted for 1.0.0 (2026-12-21) |
| Q-005 | SEC-003 history scan found one old commit (`1b1c4e5`) whose `docs/product/SRS.md` contained a license-row countdown text (license text value omitted per SEC-001); current SRS/tree uses `<redacted>` and scans clean | Owner authorized recording the deviation and proceeding with branch/PR without history rewrite on 2026-12-16; no new private data added; owner accepted this historical deviation as an accepted deviation for `1.0.0` on 2026-12-16 (public history retains old commit, no rewrite) | none | owner | accepted for 1.0.0 |
| Q-009 | Historical blobs of `R-09-tester-panel.png` and `R-10-panel-restored.png` in old commit `fd2759d` showed unmasked `LICENSE INACTIVE` banner / license countdown and initial-balance value; current tree masks those regions and pins all tracked images in `redaction-image-manifest.tsv` | Current tree redacted and image manifest/metadata checks added to `check_redaction.py`; owner explicitly accepted the historical blob exposure as a documented deviation for `1.0.0` on 2026-12-21 without history rewrite/force-push | none | owner | accepted for 1.0.0 (2026-12-21) |
| Q-010 | FR-TST-003 requires `owner present` during live smoke; the clean isolated 2026-12-21 sequence was operator-run under explicit owner chat authorization/coordination while owner was not physically at the terminal | Owner explicitly waived physical presence for the 2026-12-21 clean isolated smoke on 2026-12-21, confirming explicit chat authorization and coordination were sufficient; recorded in `specs/state.json` and `docs/verification/live-smoke-2026-12-21-clean.md` | none | owner | waived for 2026-12-21 clean smoke |

## Bounded residuals carried from SRS v3.13 (not parity-proven; must stay bounded)

These are **not** active OPEN blockers; they are known limitations copied into the relevant feature specs and plans. Any parity/deviation decision at release needs owner acceptance in `specs/state.json` (SRS §16.3).

| Area | Requirement | Bounded residual (SRS reference) |
|---|---|---|
| Trendlines | FR-039 | ATR tolerance factor intervals and C003 closed-bar race (R-25) |
| RSI 3-push | FR-048 | Exact recency/lookback constant partially bounded; latest qualifying triplet observed (R-22) |
| FVG / IFVG | FR-044 | D/C/S component formulas, residual FVG display filter, DASH snapshot numeric value not exact; source/detection/bounds/grade/V/state/IFVG core proven (R-27/R-27b/R-28) |
| Order Block | FR-046 | Exact score formula, dynamic grade thresholds and selection filter bounded; geometry/bounds/state/member invariants/combined aggregation proven (R-29/R-35) |
| Supply/Demand | FR-047 | Active lookback bounded in (2334, 2489] bars; all 142 instances and 90/90 touch checks proven (R-30) |
| Key Levels | FR-050 | M1/H1/H4/D1 captured; MN1 and future D1 transitions not captured (R-19) |
| Line soft color / font scale | FR-057 | `InpLineSoftPct` sampled curve/saturation; `InpFontScalePct` showed no host effect at tested values (R-31) |
| Hotkey modifier | FR-057 | Tested `InpHotkeyMod` values 0,1,2,3,4,5,6,7,8,16,17,31 proven; values outside tested set unclaimed (R-31) |
| Panel layout | FR-001 | R-36 139-object post-license layout is an owner-layout ADR derived fixture, explicitly not reference-observed post-removal; visual contact-sheet release gate remains (R-36) |

## Evidence discrepancies found during implementation

| ID | Finding | Handling | Status |
|---|---|---|---|
| Q-006 | FR-039 text says R-25 50/50 anchor pairs and 48/48 labels; actual `R-25-trendlines-fit.tsv` has 49/50 exact anchors (LIVE-C003 race explained) and 50/50 non-empty `expected_row_label` values | Test asserts actual TSV: 49/50 + C003 race; labels 50; trendline implementation stays bounded per R-25/SRS; owner accepted actual TSV as authoritative evidence on 2026-12-16; SRS archive untouched | resolved (owner accepted TSV) |
| Q-007 | FR-041 archived build6380 fixtures C045/C111 show `ABFFIB_<slot>_ZONE` upper corner at 0.786 level; live build6410 captures (C003/C004/C022/C023, capture004, R6, R12 16/16 exact, S3) show price2 at `leg_end + (leg_start-leg_end)*InpFibExtendBars` (25x default) with filled rectangle while all seven levels/legs match | Clone renderer follows live reference zone geometry/fill; golden-zone math helpers retain .618/.786 contract values; **owner disposition 2026-12-18: live build6410 zone geometry/fill is authoritative for 1.0.0**, archived 0.786 discrepancy remains historical; SRS archive untouched | none (resolved) | owner | resolved 2026-12-18 (owner selected live) |
| Q-008 | FR-044 R-27 archived state model uses penetration fill cutoffs (Tested<=0.8616, PartiallyFilled above); live R6/R10/R12 show location-aware state (Fresh fill<=0, PartiallyFilled while current bid is inside zone, Tested after prior touch, removed at fill>=1; R12 common states 12/12) | Clone uses live-price state model (matches 145/147 live+archive rows plus R12 common states 12/12; remaining old C004/C007 and R195 are capture-tick/stale-forming races); old fill-cutoff helper removed; **owner disposition 2026-12-18: live-price state model is authoritative for 1.0.0**, archived cutoff discrepancy remains historical; SRS archive untouched | none (resolved) | owner | resolved 2026-12-18 (owner selected live) |
| Q-011 | Live 2026-12-21 coexistence found reference global `ABF_PANELSCALE=90.0000` encodes its zoom scale (`0` renders the reference panel at minimum 170x436), while clone previously stored zoom index `0..5` in the same shared key, corrupting reference zoom | Clone persists its zoom index under account-scoped `ABF_<symbol>_<account>_panelzoom` (`FR-006` isolation note); reference `ABF_PANELSCALE` restored to `90.0000`; no history or SRS archive change; live recheck recorded in live-completion evidence | resolved (clone key scoped) |

## Provenance limitations to retain

- Reference `.ex5` is recorded **unsupported** by REA; no source/decompilation exists or may be claimed (FR-PRC-007).
- Codebase Memory index project `abf-expert` is ready (indexed 2026-12-14, 2 nodes/1 edge) but excludes `docs/` and `tools/`; MQL5 symbols are not exposed by the parser — source reads are the documented fallback (FR-PRC-006).
- Strategy Tester is not a valid oracle for the reference (R-09, ASM-025 closed); live smoke/fixture parity are the acceptance paths (FR-TST-003).
