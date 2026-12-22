# Tasks 016 — Candle Timer and Key Levels overlays

**Spec:** `specs/016-chart-tools-candle-timer-key-levels/spec.md` · **Plan:** `plan.md` · **Status:** done (all tasks closed 2026-12-16; runtime MT5 parity capture pending as noted in verification)

### T-016-01 - Implement Candle Timer overlay toggle and MM:SS updates
- **Status**: done 2026-12-16
- **Goal**: Create/remove `DDH_CTIMER` above DD overlay with `Candle MM:SS` text at captured position, updating per second.
- **Files**: `src/tools/CandleTimer.mqh`, `tests/pure/test_candle_timer.py`
- **Acceptance**: C090 present with exact text/position, C091 absent; toggle state immediate; per-second refresh implemented.
- **Test**: `python -m unittest tests.pure.test_candle_timer` + fixture trace C089–C091
- **Requirements**: FR-049
- **Depends**: none
- **Parallel**: no

### T-016-02 - Implement timeframe-gated Key Levels lines and merged labels
- **Status**: done 2026-12-16
- **Goal**: Build previous day/week/month and session levels with M1 none, H1 five-level, H4/D1 eight-level sets, exact colors/styles/merged labels and ABFKL prefix cleanup.
- **Files**: `src/tools/KeyLevels.mqh`, `src/tools/KeyLevelsData.mqh`, `tests/pure/test_key_levels.py`
- **Acceptance**: R-19 rows match; C130 H1 ten objects; C017/C018 H4/D1 eight lines and 6/5 labels; no ABFKL on M1; no ABFKA.
- **Test**: `python -m unittest tests.pure.test_key_levels` + fixture diff C130/C131/C017/C018/C092/C099 + R-19 TSV
- **Requirements**: FR-050
- **Depends**: none
- **Parallel**: no

### T-016-03 - Match live H1 Key Levels names, highs, times and labels
- **Status**: done 2026-12-22
- **Goal**: H1 Key Levels draw 4 high lines +4 labels with live names `ABFKL_L_i/T_i`, M15 high times, t2 current chart bar+20 chart-TF bars, exact tooltip/font/anchor/label text/colors.
- **Files**: `src/tools/KeyLevelsData.mqh`, `src/tools/KeyLevels.mqh`, `src/engine/ToolEngineOverlay.mqh`, `tests/pure/test_key_levels.py`, `specs/016-chart-tools-candle-timer-key-levels/{spec,plan,tasks}.md`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 clone KEY LEVELS produces 8 objects matching reference names/prices/times/t2/tooltips/labels/styles/colors; compile 0/0, tests/gates green.
- **Test**: `python -m unittest tests.pure.test_key_levels tests.pure.test_tool_engine`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-050
- **Depends**: T-016-02
- **Parallel**: no

### T-016-04 - Match live H1 Key Levels London low, price sorting and chart right-edge t2
- **Status**: done 2026-12-22
- **Goal**: Refine live H1 Key Levels to PDH + last completed NY/Asia/London highs + London low when below current price, sorted by price descending, with t2 derived from chart right margin (width bars * shift percent) and exact tooltip/label/style/color mapping; keep H4/D1 behavior unchanged.
- **Files**: `src/tools/KeyLevelsData.mqh`, `src/engine/ToolEngineOverlay.mqh`, `tests/pure/test_key_levels.py`, `specs/016-chart-tools-candle-timer-key-levels/{spec,plan,tasks}.md`, `docs/verification/evidence/R-19-keylevels-h4.tsv`, `tests/parity/bounded_residuals.json`, `docs/verification/live-parity-sweep-2026-12-22.md`
- **Acceptance**: Live H1 reference 5 entries at 20:57/21:00 (PDH/NY H/Asia H/Lon H/Lon L sorted desc; t2 right-edge formula) reproduced by clone; 4-entry pre-London-close case covered; compile 0/0, tests/gates green; H4/D1 unchanged.
- **Test**: `python -m unittest tests.pure.test_key_levels tests.pure.test_tool_engine`
- **Evidence**: `docs/verification/live-parity-sweep-2026-12-22.md`
- **Requirements**: FR-050
- **Depends**: T-016-03
- **Parallel**: no
