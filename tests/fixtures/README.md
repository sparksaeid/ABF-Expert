# Fixtures (`tests/fixtures/`)

- `inputs/asfound-inputs.json` — sanitized 88-input contract derived from SRS Appendix A (names/defaults/order/types only; no `.set` or account data).
- `parity/<NNN>/<case>.expected.json` and `<case>.actual.json` — fixture-parity object dumps for `tests/parity/run_fixture_diff.py --feature NNN` / `--all` (FR-TST-001, FR-TST-004).
- JSON object dump shape: a list of objects (or `{"objects": [...]}`) with fields such as `name`, `type`, `time1`, `time2`, `price1`, `price2`, `color`, `font`, `style`, `width`, `text`, plus any feature-specific fields compared exactly. Optional `<case>.tolerances.json` overrides defaults from `tests/parity/tolerances.py`.
- All committed fixtures must be sanitized per SEC-001 (no account numbers, balances, tickets, license data, private screenshots or machine paths); raw vault dumps stay outside Git and pass `tools/capture/Redact-Dataset.ps1`/`scripts/check_redaction.py`.
- Tolerances are recorded per feature plan before implementation (FR-TST-001); bounded residual deviations are reported, never hidden.
