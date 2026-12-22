# Independent verification - Key Levels live H1 patch (PRs #155-#156) - 2026-12-22

- **Verdict:** **PASS / QUALIFIED FOR PATCH RELEASE CLOSURE** on `main` HEAD `2d7efad`, with declared bounded residuals and pending post-audit `1.0.4` closure metadata sync.
- **Audited revision:** `2d7efad` (merge of PR #156 over PR #155 merge `656341c`, over prior main `5471421` and `v1.0.3` release commit `ec74843`). Working tree clean at audit start.
- **Scope:** T-016-04 live H1 Key Levels refinement (`KeyLevelsData.mqh`, `ToolEngineOverlay.mqh`), H4/D1 preservation, `R-19`/spec/plan/tasks/traceability/bounded-residuals/live-sweep documentation, test integrity, PR/CI history, and release gates.
- **Verifier role / read-only statement:** Independent non-implementer read-only audit. No source, test, spec, state, `VERSION`, `CHANGELOG`, `BOARD`, `README`, tag or branch was modified; no live MT5 action was performed. The only file created is this sanitized report. No MCP/Codebase Memory calls were made per instruction; graph evidence was not relied upon.

## Gates reproduced (on `2d7efad`)

| Gate | Result |
|---|---|
| `./scripts/compile_mql5.ps1 -Source src/ABFExpert.mq5` | **0 errors, 0 warnings** |
| `python -m unittest discover -s tests/pure -p "test_*.py"` | **167 tests, OK** |
| `python -m unittest discover -s tests/process -p "test_*.py"` | **23 tests, OK** |
| `python tests/parity/run_fixture_diff.py --self-test` | **OK** |
| `python tests/parity/run_fixture_diff.py --all` | **14 pair(s), 0 diff(s)** |
| `python scripts/check_source_policy.py` | **OK (92 MQL5 files scanned)** |
| `python scripts/check_traceability.py --check` | **OK** |
| `python scripts/check_state.py` | **OK** |
| `python scripts/sync_constitution.py --check` | **OK** |
| `python scripts/check_redaction.py --tree` | **clean (410 files including this report)** |
| `git diff --check 5471421..HEAD` / `ec74843..HEAD` | **clean** |

## T-016-04 implementation verification

- **Size limits:** `src/tools/KeyLevelsData.mqh` = 226 lines; `src/engine/ToolEngineOverlay.mqh` = 184 lines (both `<300`; spec 016 artifacts `<150` lines).
- **H1 entries:** `KeyLevelsCollectH1` builds PDH + last completed NY/Asia/London session highs + London low only when below current bid (`SymbolInfoDouble(SYMBOL_BID)`, fallback last close); exact M15 extreme times via `KeyLevelsSessionExtremeTime`; entries sorted by price descending; dynamic 4/5 count drives both line and label loops with contiguous `ABFKL_L_0..n-1` / `ABFKL_T_0..n-1`.
- **Styling/tooltips:** Label-dependent color/style (`PDH` solid `31671`; others dashed `8222311`), tooltips `Previous day high  <price>`, `Last New York session high  <price>`, `Last Asia session high  <price>`, `Last London session high  <price>`, `Last London session low  <price>` (two spaces, 2-decimal price), labels Segoe UI 8 anchor 4 tooltip newline, line width 1 ray-right off.
- **Right-edge `t2`:** `floor(CHART_WIDTH_IN_BARS * CHART_SHIFT_SIZE / 100) - 1` chart-TF bars beyond current chart bar `iTime(PERIOD_CURRENT, 0)`; the four live samples (20/9/35/35) match, with a bounded min-1-bar guard for unobserved tiny shifts.
- **H4/D1 preservation:** Diff refactors only the H1 branch and shared helpers; H4/D1 line/label counts (8/6 and 8/5), prices, merged labels, Arial 9 labels, colors/styles, and time formulas are unchanged. Live H4/D1 was not re-exercised and is not claimed as newly live-verified.

## Documentation, residuals and tests

- `spec.md`, `plan.md`, `tasks.md` (T-016-04), `specs/traceability.md` (FR-050 -> T-016-04), `R-19-keylevels-h4.tsv` (`LIVE-20261222B` superseding earlier 4-high row), and `docs/verification/live-parity-sweep-2026-12-22.md` (Finding 13 + clone live-after-fix, theme/hotkey/OBJECTS/residual notes) agree with the implementation and bounded claims.
- `tests/parity/bounded_residuals.json` records H1 live override and cross-day/high-side/hidden-level limits, EMA warmup, IFVG proxy analysis (2 reference zones missed, 4 extras if filters removed, no overfit change), OBJECTS reference probe, and SHIFTMARK tooltip probe as bounded/non-parity. FVG/IFVG D/C/S/DASH/display-filter and OB score/grade/selection remain honestly bounded, not parity-claimed.
- **No test/source weakening:** Only `tests/pure/test_key_levels.py` changed in PR #155, updating H1 max count from 4 to 5 and adding live-rule/token/formula-sample assertions; no test files removed, no assertions relaxed to hide failures. Bounded-residual wording was expanded, not narrowed.
- **Sensitive data:** Redaction tree scan is clean; no account numbers, balances, tickets, license text, credentials or machine paths found in audited diffs or evidence.

## Merge history and CI

- PR #155 (`T-016-04-keylevels-h1-london-low-t2`, head `f30ffb5`) merged via `656341c`; PR workflow run `51147828138` **success**; post-merge main run `51148041111` **success**.
- PR #156 (`T-000-97-live-parity-notes`, head `4ee0199`) merged via `2d7efad`; PR workflow run `51148982241` **success**; post-merge main run `51149082578` **success**.
- First-parent history from `5471421` to `2d7efad` contains only merge commits for PR #155 and PR #156; no direct feature commits to `main`. Branch heads match PR heads.

## Bounded residual notes (non-blocking)

- The live H1 selection/sort/right-edge rule is black-box derived from the `2026-12-22` samples (18:40 four highs; 20:57/21:00 five entries with London low below bid). Cross-day/weekend gaps, prior-trading-day fallback, exact equal-price tie order, unusual chart-shift values, and hidden-level persistence are unobserved and remain bounded as disclosed.
- The pre-London-close 4-entry observation is a single sample; code retains the conditional last-completed-London-day low below bid rule and does not claim a hardcoded count beyond captured behavior.
- H4/D1 live behavior was not re-exercised; FVG/IFVG/OB internals, OBJECTS visibility probe, SHIFTMARK tooltip transient, EMA warmup depth and five-line live trendline fit remain bounded/non-parity.
- `1.0.4` closure metadata is pending as expected and non-blocking: current `VERSION`, `CHANGELOG`, `README`, `BOARD`, `specs/state.json` and tags still record released `1.0.3`.
