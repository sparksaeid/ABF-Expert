# Prompt to Claude — write the ABF Expert SRS from the attached dataset

Copy everything below the line verbatim into the Claude chat, with the
handoff zip attached (`abf-srs-handoff-FULL.zip`, or the SLIM zip if the
upload is too large).

---

You are writing the product SRS for a clean-room MQL5 clone of the ABF
Expert manual trading assistant (MetaTrader 5). The attached package is
the complete evidence dataset captured from the licensed reference
expert. Write the SRS **only** from this evidence.

## What is in the package

- `dataset/CAP-20261210-001/` and `CAP-20261210-002/` — capture sessions.
  Per capture: `*_objects.csv` (every chart object: name, type, anchors,
  times/prices, colors, fonts, text, tooltip, state), `*_bars_<TF>.csv`
  (5000 bars per timeframe at capture time), `*_chartinfo.txt`
  (build, visible range, positions/orders counts, chart colors),
  `journal-*.txt` where present, and a `manifest.json` per session
  (capture actions + SHA-256 per file).
- `INDEX.md` — inventory of all 166 captures (001: C001–C024 panel,
  002: C025–C166 tools/trading/themes/news).
- `docs/dataset-handoff.md` — what is proven, quirks, exceptions, OPENs.
- `skill/` — the professional-engineering workflow (v2.0.0) this SRS must
  comply with, incl. `evidence-first-parity.md` and the SRS skeleton
  template. Read them first.

## Hard rules (non-negotiable)

1. Every requirement cites capture IDs (e.g. `CAP-20261210-002-C135`).
   No citation, no requirement.
2. Never invent thresholds, grades, or algorithms. If the evidence does
   not determine a rule, write it as `OPEN-xxx` with what evidence would
   close it. A generic textbook implementation presented as observed
   behavior is fabrication and fails this task.
3. Tooltip texts in the dumps (`tooltip` column) are behavioral
   contracts — quote/paraphrase them faithfully, including shortcuts
   and failure behavior. Failure modes (broker rejections, market
   closed code 10018, WebRequest 4014 retry every ~5 min) are spec
   material, not footnotes.
4. Owner decisions already made: the license row is removed entirely
   (title/OBJECTS/HIDE PANEL remain); robot sound is not cloned
   (unrecoverable); this is a clean-room clone from observed behavior —
   no decompiled source exists or may be claimed.
5. Do not spec the evidence formats (CSV dumps/bars) as product
   features. Do not write code. Do not write Spec Kit specs yet.

## Output — modular SRS in Markdown, chapters:

1. Purpose, scope, non-goals
2. Reference environment and the 88 expert inputs (names/defaults from
   the preset in session 001)
3. Panel and order entry (sizing modes, P.BUY/P.SELL/MARKET/SET/CANCEL,
   line setup, drag/edit semantics, SCALP DRAG)
4. Trade exit management (partials, CLOSE PROFIT/LOSS selectivity,
   RISK FREE, TRAIL STOP, PROFIT TRAIL, AUTO CLOSE ladder)
5. Drawdown and risk protection (daily/total DD, PROFIT LIMIT latch,
   RISK GUARD, AUTO-CLOSE DD, entry blocking)
6. Chart tools — one subsection per tool: Trendlines, EMA, Fibonacci,
   POC, Candles, FVG, IFVG, BOS, CHOCH, Order Block, RSI 3-Push
   Divergence, Supply/Demand, Candle Timer, Key Levels, Sessions,
   Ichimoku. For each: activation, inputs, observed object families
   (names/types/geometry), labels, redraw/cleanup behavior, evidence.
7. Themes (TV Dark/Light exact colors in chartinfo), FF News (endpoint
   `https://nfs.faireconomy.media/ff_calendar_thisweek.json`, fetch
   failure/retry behavior, plotted objects), Screenshot journal
   (saved at every ENTRY/EXIT toggle-on, file naming), OBJECTS toggle
8. Diagnostics, persistence, hotkeys, alerts (incl. High-Risk Warning
   dialog semantics)
9. Non-functional requirements (only where captures prove values;
   otherwise OPEN)
10. Acceptance and verification (fixture-diff method vs golden captures)
11. Open questions — consolidated OPEN list

Every requirement: ID (`FR-001`…), statement, **Source** (capture IDs),
**Acceptance** (observable scenario), **Status** (proven / OPEN).

End with: (a) coverage table feature × evidence, (b) consolidated OPEN
list, (c) proposed Spec Kit feature split (small features, one spec
each) for the implementation phase.

If the full SRS is too long for one reply, write it chapter by chapter
and wait for "continue" between chapters. Language: English.

Start by confirming in 5 lines what you received and which chapters are
fully proven vs partly OPEN, then write Chapter 1.
